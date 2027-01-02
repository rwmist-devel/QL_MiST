# Timing constraints for the Sinclair QL on the MiST family (MiST, SiDi, SiDi128,
# Poseidon). One file for every board: the board clock is CLOCK_27 or CLOCK_50.

set pll_base pll|altpll_component|auto_generated|pll1

if {[llength [get_ports -nowarn {CLOCK_27}]]} {
	create_clock -name {CLOCK_27} -period 37.037 [get_ports {CLOCK_27}]
}
if {[llength [get_ports -nowarn {CLOCK_50}]]} {
	create_clock -name {CLOCK_50} -period 20.000 [get_ports {CLOCK_50}]
}
create_clock -name {SPI_SCK} -period 41.666 -waveform { 20.8 41.666 } [get_ports {SPI_SCK}]

derive_pll_clocks

set clk84 ${pll_base}|clk[0]
set clk_cap ${pll_base}|clk[1]
set clk42 ${pll_base}|clk[2]

# SDRAM_CLK = clk84 inverted by the DDIO register of the pin
create_generated_clock -name sdram_clk -source [get_pins $clk84] -invert [get_ports {SDRAM_CLK}]

derive_clock_uncertainty

set_clock_groups -asynchronous \
	-group [get_clocks {SPI_SCK}] \
	-group [get_clocks [list $clk84 $clk_cap $clk42 sdram_clk]]

# SPI of the io controller
set_input_delay -add_delay -clock_fall -clock [get_clocks {SPI_SCK}] 1.000 [get_ports {SPI_DI CONF_DATA0 SPI_SS2 SPI_SS3}]
set_output_delay -add_delay -clock_fall -clock [get_clocks {SPI_SCK}] 1.000 [get_ports {SPI_DO}]

# SDRAM reads: the chip launches DQ on a rising edge of SDRAM_CLK (tAC 6 ns at CL 2, tOH
# 2.5 ns); rtl/sdram_ql.sv takes it with clk_cap (clk84 + 7.5 ns), on its first rising
# edge one period after the edge of the chip, and passes it to clk84 on the next edge
set_input_delay -clock sdram_clk -max 6.0 [get_ports {SDRAM_DQ[*]}]
set_input_delay -clock sdram_clk -min 2.5 [get_ports {SDRAM_DQ[*]}]
set_multicycle_path -setup -end 2 -from [get_clocks sdram_clk] -to [get_clocks $clk_cap]
# Writes, address and commands: launched on clk84, taken by the chip half a period later
# (tIS 1.5 ns, tIH 0.8 ns)
set_output_delay -clock sdram_clk -max  1.5 [get_ports {SDRAM_DQ[*] SDRAM_A[*] SDRAM_BA[*] SDRAM_DQM* SDRAM_n* SDRAM_CKE}]
set_output_delay -clock sdram_clk -min -0.8 [get_ports {SDRAM_DQ[*] SDRAM_A[*] SDRAM_BA[*] SDRAM_DQM* SDRAM_n* SDRAM_CKE}]

# The 68000 changes only with its enables, that are two clocks apart or more (ql_core.sv).
# Its address and data are taken after the control lines, which go through act_* and
# cpu_dtack: only the paths to those registers have one clock.
set cpu  [get_registers {ql_core:ql_core|fx68k:fx68k|*}]
set once [get_registers {ql_core:ql_core|act_* ql_core:ql_core|cpu_dtack}]
set rest [remove_from_collection [get_registers {*}] $once]
set_multicycle_path -from $cpu -to $rest -setup -end 2
set_multicycle_path -from $cpu -to $rest -hold -end 1

# The 8049 of the IPC has an enable each 7 clocks
set ipc [get_registers {*|t8049_notri:t8049|*}]
set_multicycle_path -from $ipc -to $ipc -setup -end 2
set_multicycle_path -from $ipc -to $ipc -hold -end 1

# The date to seconds works at a step each 4 clocks
set rtc [get_registers {*|rtc_ql:rtc_ql|acc[*] *|rtc_ql:rtc_ql|y[*] *|rtc_ql:rtc_ql|mo[*] *|rtc_ql:rtc_ql|d[*] *|rtc_ql:rtc_ql|h[*] *|rtc_ql:rtc_ql|mi[*] *|rtc_ql:rtc_ql|s[*] *|rtc_ql:rtc_ql|last[*]}]
set rtc_to [get_registers {*|rtc_ql:rtc_ql|acc[*] *|rtc_ql:rtc_ql|y[*] *|rtc_ql:rtc_ql|mo[*] *|rtc_ql:rtc_ql|d[*] *|rtc_ql:rtc_ql|h[*] *|rtc_ql:rtc_ql|mi[*] *|rtc_ql:rtc_ql|s[*]}]
set_multicycle_path -from $rtc -to $rtc_to -setup -end 3
set_multicycle_path -from $rtc -to $rtc_to -hold -end 2

# The options of the OSD only change by hand
set_false_path -from [get_registers {user_io_sd:user_io|status[*]}]

# What they choose, memory and cards, is taken only while the computer is in reset
set setup [get_registers {ql_core:ql_core|ram_128 ql_core:ql_core|ram_512 ql_core:ql_core|ram_768 ql_core:ql_core|ram_4m ql_core:ql_core|gc_en ql_core:ql_core|tc_en ql_core:ql_core|os_en ql_core:ql_core|note_en ql_core:ql_core|qs_en}]
set_multicycle_path -from $setup -to [get_registers {*}] -setup -end 2
set_multicycle_path -from $setup -to [get_registers {*}] -hold -end 1

# Pins where timing does not matter
set_false_path -to [get_ports {VGA_* LED}]
set_false_path -to [get_ports -nowarn {I2S_* AUDIO_L AUDIO_R}]

# HDMI (SiDi128, rtl/hdmi_sidi128.sv), at clk42. HDMI_PCLK is clk42 inverted by the DDIO
# register of the pin: the data leaves on the rising edge of clk42 and the IT6613 takes it
# on the rising edge of HDMI_PCLK, half a cycle later.
set clk_hdmi $clk42
if {[get_collection_size [get_ports -nowarn {HDMI_PCLK}]] > 0} {
	create_generated_clock -name hdmi_pclk -source [get_pins $clk_hdmi] -invert [get_ports {HDMI_PCLK}]
	set_clock_groups -asynchronous -group [get_clocks {SPI_SCK}] -group [get_clocks [list $clk_hdmi hdmi_pclk]]
	set_output_delay -clock hdmi_pclk -max  1.5 [get_ports {HDMI_R[*] HDMI_G[*] HDMI_B[*] HDMI_HS HDMI_VS HDMI_DE}]
	set_output_delay -clock hdmi_pclk -min -1.5 [get_ports {HDMI_R[*] HDMI_G[*] HDMI_B[*] HDMI_HS HDMI_VS HDMI_DE}]
	set_false_path -to [get_ports {HDMI_RST HDMI_SDA HDMI_SCL HDMI_MCLK HDMI_BCK HDMI_LRCK HDMI_SDATA}]
	set_false_path -from [get_ports {HDMI_SDA HDMI_SCL}]
}
