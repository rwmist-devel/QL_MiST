// Functional model of the SDRAM (32 or 8 MB, CL 2) for the Verilator simulation. "clk" is
// SDRAM_CLK (clk inverted). The capture register of the controller, on the same edge here,
// takes the data that the chip gave after its previous edge
module sdram_chip #(parameter ROWS = 13, COLS = 9) (
	input clk, input ncs, nras, ncas, nwe, input [1:0] ba, input [12:0] a, input [1:0] dqm,
	input [15:0] d, output [15:0] q);
reg [15:0] mem[0:16777215] /* verilator public_flat_rd */;
reg [12:0] row[0:3];
reg  [3:0] open = 0;
reg [15:0] p1, p2; reg v1 = 0, v2 = 0;
int act_c[4], c = 0, last_ref = 0;
int errors /* verilator public_flat_rd */ = 0;
int max_ref /* verilator public_flat_rd */ = 0;
initial for (int i = 0; i < 4; i++) act_c[i] = -100;
reg ready = 0;
always @(posedge clk) begin
	c <= c + 1;
	p2 <= p1; v2 <= v1; v1 <= 0;
	if (!ncs) case ({nras, ncas, nwe})
	3'b011: begin
		if (open[ba] || c - act_c[ba] < 6) begin errors <= errors + 1; if (errors < 5) $display("SDRAM ACT error %0d", c); end
		if (ROWS < 13 && a[12]) errors <= errors + 1;
		open[ba] <= 1; row[ba] <= a; act_c[ba] <= c; end
	3'b101: begin
		if (!open[ba] || c - act_c[ba] < 2) begin errors <= errors + 1; if (errors < 5) $display("SDRAM READ error %0d", c); end
		if (|(a[9:0] >> COLS)) errors <= errors + 1;
		p1 <= mem[{ba, row[ba][ROWS-1:0], a[COLS-1:0]}]; v1 <= 1; if (a[10]) open[ba] <= 0; end
	3'b100: begin
		if (!open[ba]) begin errors <= errors + 1; $display("SDRAM WRITE error %0d", c); end
		if (|(a[9:0] >> COLS)) errors <= errors + 1;
		if (!dqm[0]) mem[{ba, row[ba][ROWS-1:0], a[COLS-1:0]}][7:0]  <= d[7:0];
		if (!dqm[1]) mem[{ba, row[ba][ROWS-1:0], a[COLS-1:0]}][15:8] <= d[15:8];
		if (a[10]) open[ba] <= 0; end
	3'b001: begin if (open != 0) $display("SDRAM REF with open bank");
		if (ready && c - last_ref > max_ref) max_ref <= c - last_ref; last_ref <= c; end
	3'b010: open <= 0;
	3'b000: ready <= 1;
	default: ;
	endcase
end
// p1 is the data that the chip gives after the edge that follows the READ
assign q = v2 ? p2 : 16'hDEAD;
endmodule
