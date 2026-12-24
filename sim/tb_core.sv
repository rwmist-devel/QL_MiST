module tb_core #(parameter ROWS = 13, COLS = 9, BANK_ROM = 1, BANK_MDV = 2) (
	input clk,
	input locked, input reset_in,
	input [1:0] opt_speed, input [1:0] opt_ram, input opt_trump_off, input opt_oscard, input opt_wprot,
	input ioctl_download, input [7:0] ioctl_index, input ioctl_wr, input [24:0] ioctl_addr, input [15:0] ioctl_dout,
	input [3:0] img_mounted, input [63:0] img_size, output [31:0] sd_lba, output [3:0] sd_rd, output [3:0] sd_wr, input sd_ack,
	input [8:0] sd_buff_addr, input [7:0] sd_buff_dout, output [7:0] sd_buff_din, input sd_buff_wr,
	input [10:0] ps2_key, input [63:0] rtc,
	output r, output g, output b, output hs, output vs, output hb, output vb, output audio, output led, output [7:0] ay_a, output [7:0] ay_b, output [7:0] ay_c,
	output [23:0] dbg_a, output dbg_as, output dbg_rw, output dbg_stb, output [15:0] dbg_dout, output [15:0] dbg_din, output dbg_reset, output [2:0] dbg_fc, output dbg_ipc
);
wire [15:0] dq; wire [12:0] A; wire [1:0] BA; wire dqmh, dqml, ncs, nwe, nras, ncas;
wire [15:0] cq;
assign dq = core.sdram.dq_oe ? 16'hzzzz : cq;
sdram_chip #(.ROWS(ROWS), .COLS(COLS)) chip(.clk(~clk), .ncs(ncs), .nras(nras), .ncas(ncas), .nwe(nwe), .ba(BA), .a(A), .dqm({dqmh, dqml}), .d(core.sdram.dq_out), .q(cq));
ql_core #(.SDRAM_ROWS(ROWS), .SDRAM_COLS(COLS), .BANK_ROM(BANK_ROM), .BANK_MDV(BANK_MDV)) core(
	.clk(clk), .clk_cap(~clk), .pll_locked(locked), .reset_in(reset_in),
	.SDRAM_DQ(dq), .SDRAM_A(A), .SDRAM_DQMH(dqmh), .SDRAM_DQML(dqml), .SDRAM_BA(BA), .SDRAM_nCS(ncs), .SDRAM_nWE(nwe), .SDRAM_nRAS(nras), .SDRAM_nCAS(ncas),
	.opt_speed(opt_speed), .opt_ram(opt_ram), .opt_ntsc(1'b0), .opt_trump_off(opt_trump_off), .opt_oscard(opt_oscard), .opt_wprot(opt_wprot), .opt_qs_off(1'b0), .opt_qs_2mhz(1'b0), .ay_a(ay_a), .ay_b(ay_b), .ay_c(ay_c),
	.mdv_reverse(1'b0), .mdv_eject(1'b0),
	.ioctl_download(ioctl_download), .ioctl_index(ioctl_index), .ioctl_wr(ioctl_wr), .ioctl_addr(ioctl_addr), .ioctl_dout(ioctl_dout),
	.img_mounted(img_mounted), .img_size(img_size), .sd_lba(sd_lba), .sd_rd(sd_rd), .sd_wr(sd_wr), .sd_ack(sd_ack), .sd_ack_conf(1'b0), .sd_conf(), .sd_sdhc(),
	.sd_buff_addr(sd_buff_addr), .sd_buff_dout(sd_buff_dout), .sd_buff_din(sd_buff_din), .sd_buff_wr(sd_buff_wr),
	.ps2_key(ps2_key), .ps2_mouse(25'd0), .joy0(5'd0), .joy1(5'd0), .rtc(rtc),
	.video_r(r), .video_g(g), .video_b(b), .video_hs(hs), .video_vs(vs), .video_hb(hb), .video_vb(vb), .audio(audio), .led(led));
assign dbg_a = core.a; assign dbg_as = core.cpu_as; assign dbg_rw = core.cpu_rw; assign dbg_stb = core.stb; assign dbg_dout = core.cpu_dout; assign dbg_din = core.cpu_din;
assign dbg_reset = core.reset; assign dbg_fc = core.cpu_fc; assign dbg_ipc = core.zx8302.ipc_comctrl;
endmodule
