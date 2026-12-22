// HDMI output for the SiDi128 (ITE IT6613 transmitter, 24-bit RGB input).
//
// The IT6613 is configured by the ARM over I2C, through the user_io bridge
// (command 0x30), when the core sets bit 14 of user_io FEATURES. This block
// only provides the I2C master and a video pipeline of its own for the HDMI
// pins, so that the receiver keeps its lock:
//   - The pipeline always outputs 31 kHz: the core's video is scandoubled here
//     (or passed through if the core already makes 31 kHz), whatever the VGA
//     15/31 kHz option is. Changing that option never touches the HDMI timing.
//   - VSync/VBlank are aligned to the HSync/HBlank edges (VIDEO_CLEANER).
//   - The pixel clock is clk_vid, a fixed PLL output that is never
//     reconfigured. Each core picks it so that all its video modes give the
//     same line length, and so that the line stays in the usual HDMI range.
//   - HDMI_PCLK is clk_vid inverted, from the DDIO register of the pin: the
//     data leaves on the rising edge of clk_vid and the IT6613 takes it on
//     the rising edge of HDMI_PCLK, half a cycle later.
//   - HDMI_RST is held high. The ARM configures the chip once, 1-2 s after
//     the core is loaded; resetting it from the FPGA would undo that.
//   - The audio goes over HDMI too: the I2S lines (48 kHz, 16 bits, as the
//     ARM programs the IT6613) are copied to the HDMI audio pins.
//
// Shaeon (Carlos Palmero) for rwmist-devel, from the HDMI support of the
// mist-devel cores for the SiDi128 (gyurco).

module hdmi_sidi128 #(
	parameter COLOR_DEPTH   = 4,
	parameter SD_HCNT_WIDTH = 10,
	parameter USE_BLANKS    = 1'b1,
	parameter SYNC_AND      = 1'b0,
	parameter OSD_COLOR     = 3'b001,
	parameter BIG_OSD       = 1'b0,
	parameter IO_CLK_FREQ   = 50_000_000   // frequency of clk_io, for the I2C timing
)(
	// I2C bridge from user_io, in the clk_io domain
	input        clk_io,
	input        i2c_start,
	input        i2c_read,
	input  [6:0] i2c_addr,
	input  [7:0] i2c_subaddr,
	input  [7:0] i2c_dout,
	output [7:0] i2c_din,
	output       i2c_ack,
	output       i2c_end,

	// video from the core, sampled with clk_vid
	input        clk_vid,
	input        SPI_SCK,
	input        SPI_SS3,
	input        SPI_DI,
	input  [1:0] scanlines,
	input  [2:0] ce_divider,
	input        scandoubler_disable,   // 1 if the core already makes 31 kHz
	input  [COLOR_DEPTH-1:0] R,
	input  [COLOR_DEPTH-1:0] G,
	input  [COLOR_DEPTH-1:0] B,
	input        HBlank,
	input        VBlank,
	input        HSync,
	input        VSync,

	// audio, already as I2S
	input        i2s_bck,
	input        i2s_lrck,
	input        i2s_data,

	output       HDMI_RST,
	output [7:0] HDMI_R,
	output [7:0] HDMI_G,
	output [7:0] HDMI_B,
	output       HDMI_HS,
	output       HDMI_VS,
	output       HDMI_DE,
	output       HDMI_PCLK,
	inout        HDMI_SDA,
	inout        HDMI_SCL,
	output       HDMI_MCLK,
	output       HDMI_BCK,
	output       HDMI_LRCK,
	output       HDMI_SDATA
);

assign HDMI_RST = 1'b1;

i2c_master #(IO_CLK_FREQ) i2c_master(
	.CLK         ( clk_io      ),
	.I2C_START   ( i2c_start   ),
	.I2C_READ    ( i2c_read    ),
	.I2C_ADDR    ( i2c_addr    ),
	.I2C_SUBADDR ( i2c_subaddr ),
	.I2C_WDATA   ( i2c_dout    ),
	.I2C_RDATA   ( i2c_din     ),
	.I2C_END     ( i2c_end     ),
	.I2C_ACK     ( i2c_ack     ),
	.I2C_SCL     ( HDMI_SCL    ),
	.I2C_SDA     ( HDMI_SDA    )
);

// The video of the core is taken first in a register of clk_vid: when it
// comes from another clock of the PLL, only a register-to-register path
// crosses over
reg [COLOR_DEPTH-1:0] r_in, g_in, b_in;
reg hb_in, vb_in, hs_in, vs_in;
always @(posedge clk_vid) begin
	{r_in, g_in, b_in} <= {R, G, B};
	{hb_in, vb_in, hs_in, vs_in} <= {HBlank, VBlank, HSync, VSync};
end

mist_video #(
	.COLOR_DEPTH     ( COLOR_DEPTH   ),
	.SD_HCNT_WIDTH   ( SD_HCNT_WIDTH ),
	.USE_BLANKS      ( USE_BLANKS    ),
	.SYNC_AND        ( SYNC_AND      ),
	.OSD_COLOR       ( OSD_COLOR     ),
	.OUT_COLOR_DEPTH ( 8             ),
	.BIG_OSD         ( BIG_OSD       ),
	.VIDEO_CLEANER   ( 1'b1          ))
hdmi_video(
	.clk_sys             ( clk_vid ),
	.SPI_SCK             ( SPI_SCK ),
	.SPI_SS3             ( SPI_SS3 ),
	.SPI_DI              ( SPI_DI  ),
	.scanlines           ( scandoubler_disable ? 2'b00 : scanlines ),
	.ce_divider          ( ce_divider ),
	.scandoubler_disable ( scandoubler_disable ),
	.no_csync            ( 1'b1    ),
	.ypbpr               ( 1'b0    ),
	.rotate              ( 2'b00   ),
	.blend               ( 1'b0    ),
	.R                   ( r_in    ),
	.G                   ( g_in    ),
	.B                   ( b_in    ),
	.HBlank              ( hb_in   ),
	.VBlank              ( vb_in   ),
	.HSync               ( hs_in   ),
	.VSync               ( vs_in   ),
	.osd_enable          (         ),
	.VGA_R               ( HDMI_R  ),
	.VGA_G               ( HDMI_G  ),
	.VGA_B               ( HDMI_B  ),
	.VGA_VS              ( HDMI_VS ),
	.VGA_HS              ( HDMI_HS ),
	.VGA_HB              (         ),
	.VGA_VB              (         ),
	.VGA_DE              ( HDMI_DE )
);

altddio_out #(
	.extend_oe_disable ( "OFF"         ),
	.invert_output     ( "OFF"         ),
	.lpm_hint          ( "UNUSED"      ),
	.lpm_type          ( "altddio_out" ),
	.oe_reg            ( "UNREGISTERED"),
	.power_up_high     ( "OFF"         ),
	.width             ( 1             ))
hdmi_pclk_ddr(
	.datain_h   ( 1'b0      ),
	.datain_l   ( 1'b1      ),
	.outclock   ( clk_vid   ),
	.dataout    ( HDMI_PCLK ),
	.aclr       ( 1'b0      ),
	.aset       ( 1'b0      ),
	.oe         ( 1'b1      ),
	.outclocken ( 1'b1      ),
	.sclr       ( 1'b0      ),
	.sset       ( 1'b0      )
);

assign HDMI_MCLK  = 1'b0;
assign HDMI_BCK   = i2s_bck;
assign HDMI_LRCK  = i2s_lrck;
assign HDMI_SDATA = i2s_data;

endmodule

// The ARM configures the IT6613 1-2 s after loading the core, and the receiver
// needs about one more second to lock. hdmi_wait keeps the core in reset that
// long once, after the PLL locks at power-on (not after the OSD reset, when
// HDMI is already running), so that the first screen of the core can be seen.
// The video timing of the core has to keep running while it waits.
module hdmi_wait #(
	parameter CYCLES = 32'd125_000_000   // 2.5 s at 50 MHz
)(
	input      clk,
	input      locked,
	output reg busy = 1'b1
);

reg [31:0] cnt = 32'd0;

always @(posedge clk)
	if (~locked) begin
		cnt  <= 32'd0;
		busy <= 1'b1;
	end else if (busy) begin
		cnt  <= cnt + 32'd1;
		busy <= cnt != CYCLES;
	end

endmodule
