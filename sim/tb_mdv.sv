// rtl/mdv_sdram.v against the mdv.v of QL_MiSTer with the same image: gap, rx_ready and dout have to be equal
module tb_mdv(input clk, output int err, output int n, output int gaps);
reg [3:0] d = 0; reg [16:0] a = 0; reg dl = 1, wr = 0; reg [15:0] w = 0; reg [15:0] img[0:87464]; int c = 0;
initial begin err = 0; n = 0; gaps = 0; for (int i = 0; i < 87465; i++) img[i] = 16'($urandom); end
wire ce = (d == 10); always @(posedge clk) begin d <= ce ? 0 : d + 1; c <= c + 1; wr <= 0;
	if (dl) begin if (c[2:0] == 0 && c > 8) begin wr <= 1; w <= img[a]; end if (c[2:0] == 4 && c > 8) begin if (a == 87464) dl <= 0; else a <= a + 1; end end end
wire g1, t1, r1, g2, t2, r2; wire [7:0] o1, o2; wire [16:0] ma; wire mr; reg [15:0] mq; reg mrd = 0; reg [6:0] lat = 0;
mdv ref_(.clk(clk), .ce(ce), .reset(1'b0), .reverse(1'b1), .sel(1'b1), .gap(g1), .tx_empty(t1), .rx_ready(r1), .dout(o1), .download(dl), .dl_addr(a), .dl_data(w), .dl_wr(wr));
mdv_sdram dut(.clk(clk), .ce(ce), .reset(1'b0), .reverse(1'b1), .sel(1'b1), .gap(g2), .tx_empty(t2), .rx_ready(r2), .dout(o2), .download(dl), .dl_addr(a), .dl_wr(wr), .mem_addr(ma), .mem_req(mr), .mem_q(mq));
always @(posedge clk) begin mrd <= mr; if (mr != mrd) lat <= 100; else if (lat != 0) begin lat <= lat - 1; if (lat == 1) mq <= img[ma]; end end
reg g = 0; always @(posedge clk) if (!dl && c > 87465*8 + 20000) begin n <= n + 1; g <= g1; if (g1 && !g) gaps <= gaps + 1; if (g1 != g2 || r1 != r2 || (r1 && o1 != o2)) err <= err + 1; end
endmodule
module dpram #(parameter ADDRWIDTH=0, NUMWORDS=1<<ADDRWIDTH)(input wrclock, input [ADDRWIDTH-1:0] wraddress, input wren, input [1:0] byteena_a, input [15:0] data, input rdclock, input [ADDRWIDTH-1:0] rdaddress, output reg [15:0] q);
reg [15:0] m[0:NUMWORDS-1]; always @(posedge wrclock) begin if (wren) m[wraddress] <= data; q <= m[rdaddress]; end endmodule
