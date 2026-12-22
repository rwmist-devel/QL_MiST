// simulation model of the ROM of the IPC (rtl/ipc8049-hermes.hex, Intel hex)
module rom_t49(input [10:0] address, input clock, output reg [7:0] q);
reg [7:0] mem[0:2047];
initial $readmemh("ipc.mem", mem);
always @(posedge clock) q <= mem[address];
endmodule
