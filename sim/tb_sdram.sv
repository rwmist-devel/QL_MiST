// Random accesses of the CPU, the video and the files at the same time, compared with a copy.
// DCK: delay of the clock of the chip after the inverted edge of clk (board and pins)
`timescale 1ps/1ps
module tb_sdram;
	parameter MS = 5, DCK = 2000, ROWS = 13, COLS = 9;
	localparam AW = ROWS + COLS + 2;
	localparam T = 11905;
	reg clk = 0, ck = 0, cap = 0;
	initial begin #100000; forever begin clk = 1; #(T/2) clk = 0; #(T - T/2); end end
	initial begin #(100000 + T/2 + DCK); forever begin ck = 1; #(T/2) ck = 0; #(T - T/2); end end
	initial begin #(100000 + 7500); forever begin cap = 1; #(T/2) cap = 0; #(T - T/2); end end
	reg init = 1; initial #200000 init = 0;
	wire [15:0] dq; wire [12:0] a; wire [1:0] ba; wire ml, mh, cs, we, ras, cas, ready; int err_chip;
	wire #1000 cs_ = cs, ras_ = ras, cas_ = cas, we_ = we; wire [12:0] #1000 a_ = a; wire [1:0] #1000 ba_ = ba, dm_ = {mh, ml};
	reg [AW-1:0] ca = 0; reg [15:0] cd = 0; reg crd = 0, cwr = 0; reg [1:0] cds = 0; wire [15:0] cq; wire cack;
	reg [AW-1:0] va = 'h010000; reg vr = 0; wire [15:0] vq;
	reg [AW-1:0] xa = 0; reg [15:0] xd = 0; reg xwe = 0, xr = 0; wire xack; wire [15:0] xq;
	reg [9:0] rc = 0; always @(posedge clk) rc <= rc == 639 ? 0 : rc + 1;
	sdram_ql #(.ROWS(ROWS), .COLS(COLS)) dut(.SDRAM_DQ(dq), .SDRAM_A(a), .SDRAM_DQMH(mh), .SDRAM_DQML(ml), .SDRAM_BA(ba), .SDRAM_nCS(cs), .SDRAM_nWE(we), .SDRAM_nRAS(ras), .SDRAM_nCAS(cas),
		.init(init), .clk(clk), .clk_cap(cap), .refresh(rc == 0), .ready(ready), .cpu_a(ca), .cpu_d(cd), .cpu_rd(crd), .cpu_wr(cwr), .cpu_ds(cds), .cpu_q(cq), .cpu_dtack(cack),
		.vid_a(va), .vid_req(vr), .vid_q(vq), .aux_a(xa), .aux_d(xd), .aux_we(xwe), .aux_req(xr), .aux_ack(xack), .aux_q(xq));
	sdram_model #(.ROWS(ROWS), .COLS(COLS)) chip(.clk(ck), .cke(1'b1), .ncs(cs_), .nras(ras_), .ncas(cas_), .nwe(we_), .ba(ba_), .a(a_), .dqm(dm_), .dq(dq), .dq_driven(dut.dq_oe), .errors(err_chip));
	// 4096 words in several rows and banks, all known
	function [AW-1:0] adr(input [11:0] i); adr = {i[11] ? 2'b01 : 2'b00, (AW-2)'({1'b1, i[10:0]})}; endfunction
	reg [15:0] sh[0:4095]; int err = 0, nr = 0, nw = 0, nv = 0, nx = 0, worst = 0;
	initial for (int i = 0; i < 4096; i++) begin sh[i] = $urandom; chip.mem[adr(i)] = sh[i]; end
	task fail(string s, logic [15:0] g, logic [15:0] r); begin err++; if (err < 10) $display("%0t %s: %h, right %h", $time, s, g, r); end endtask
	reg [11:0] ci = 0;
	initial begin wait(ready); forever begin int w; reg [1:0] ds; reg [15:0] d;
		@(posedge clk); w = $urandom % 8; ci <= ($urandom % 3) ? ci + 1 : $urandom; ds = ($urandom % 3) ? 2'b11 : 2'd1 << ($urandom % 2); d = $urandom;
		repeat (w + 2) @(posedge clk); ca <= adr(ci);
		if ($urandom % 2) begin crd <= 1; w = 0; do begin @(posedge clk); w++; end while (!cack); if (w > worst) worst = w; if (cq !== sh[ci]) fail("CPU", cq, sh[ci]); nr++; repeat ($urandom % 3) @(posedge clk); crd <= 0; end
		else begin cwr <= 1; repeat (2 + $urandom % 3) @(posedge clk); cd <= d; cds <= ds; do @(posedge clk); while (!cack); repeat (2 + $urandom % 3) @(posedge clk);
			if (ds[1]) sh[ci][15:8] = d[15:8]; if (ds[0]) sh[ci][7:0] = d[7:0]; nw++; cwr <= 0; cds <= 0; @(posedge clk); cd <= 16'hxxxx; end
	end end
	// the video: a word each 64 clocks, from a part that the CPU does not write
	reg [11:0] vi = 0; initial begin for (int i = 0; i < 256; i++) chip.mem['h010000 + i] = i * 16'h0305; wait(ready); forever begin @(posedge clk); vi <= vi + 1; va <= 'h010000 + vi[7:0]; vr <= ~vr; repeat (62) @(posedge clk); if (vq !== va[7:0] * 16'h0305) fail("video", vq, va[7:0] * 16'h0305); nv++; end end
	// the files: write and read back
	initial begin wait(ready); forever begin @(posedge clk); xa <= {2'b10, (AW-2)'(12'($urandom))}; xd <= $urandom; xwe <= 1; xr <= ~xr; repeat (2) @(posedge clk); while (xr != xack) @(posedge clk); xwe <= 0; xr <= ~xr; repeat (2) @(posedge clk); while (xr != xack) @(posedge clk); if (xq !== xd) fail("aux", xq, xd); nx++; repeat ($urandom % 200) @(posedge clk); end end
	initial begin #(longint'(MS) * 1000000000); $display("DCK %0d ps: errors %0d, of the chip %0d | CPU %0d reads (longest %0d clocks) %0d writes, video %0d, files %0d, longest time without refresh %0d ns", DCK, err, err_chip, nr, worst, nw, nv, nx, chip.max_ref / 1000); $finish; end
endmodule
