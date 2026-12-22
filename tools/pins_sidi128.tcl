set_location_assignment PIN_AB9 -to LED
set_location_assignment PIN_G22 -to CLOCK_50
set_location_assignment PIN_J2 -to VGA_VS
set_location_assignment PIN_J1 -to VGA_HS
set_location_assignment PIN_AA7 -to SPI_DO
set_location_assignment PIN_AB6 -to SPI_DI
set_location_assignment PIN_T1 -to SPI_SCK
set_location_assignment PIN_AB7 -to SPI_SS2
set_location_assignment PIN_AA13 -to SPI_SS3
set_location_assignment PIN_K1 -to CONF_DATA0
set_location_assignment PIN_E12 -to SDRAM_A[0]
set_location_assignment PIN_F13 -to SDRAM_A[1]
set_location_assignment PIN_G18 -to SDRAM_A[2]
set_location_assignment PIN_J18 -to SDRAM_A[3]
set_location_assignment PIN_J22 -to SDRAM_A[4]
set_location_assignment PIN_J21 -to SDRAM_A[5]
set_location_assignment PIN_H21 -to SDRAM_A[6]
set_location_assignment PIN_H20 -to SDRAM_A[7]
set_location_assignment PIN_H22 -to SDRAM_A[8]
set_location_assignment PIN_H19 -to SDRAM_A[9]
set_location_assignment PIN_E11 -to SDRAM_A[10]
set_location_assignment PIN_F21 -to SDRAM_A[11]
set_location_assignment PIN_E21 -to SDRAM_A[12]
set_location_assignment PIN_B15 -to SDRAM_DQ[0]
set_location_assignment PIN_B16 -to SDRAM_DQ[1]
set_location_assignment PIN_B17 -to SDRAM_DQ[2]
set_location_assignment PIN_B18 -to SDRAM_DQ[3]
set_location_assignment PIN_A19 -to SDRAM_DQ[4]
set_location_assignment PIN_A20 -to SDRAM_DQ[5]
set_location_assignment PIN_C19 -to SDRAM_DQ[6]
set_location_assignment PIN_C17 -to SDRAM_DQ[7]
set_location_assignment PIN_D21 -to SDRAM_DQ[8]
set_location_assignment PIN_D19 -to SDRAM_DQ[9]
set_location_assignment PIN_B19 -to SDRAM_DQ[10]
set_location_assignment PIN_C21 -to SDRAM_DQ[11]
set_location_assignment PIN_C22 -to SDRAM_DQ[12]
set_location_assignment PIN_C20 -to SDRAM_DQ[13]
set_location_assignment PIN_B22 -to SDRAM_DQ[14]
set_location_assignment PIN_B21 -to SDRAM_DQ[15]
set_location_assignment PIN_E14 -to SDRAM_BA[0]
set_location_assignment PIN_F11 -to SDRAM_BA[1]
set_location_assignment PIN_D22 -to SDRAM_DQMH
set_location_assignment PIN_B13 -to SDRAM_DQML
set_location_assignment PIN_D15 -to SDRAM_nRAS
set_location_assignment PIN_C13 -to SDRAM_nCAS
set_location_assignment PIN_D18 -to SDRAM_nWE
set_location_assignment PIN_D13 -to SDRAM_nCS
set_location_assignment PIN_E22 -to SDRAM_CKE
set_location_assignment PIN_B20 -to SDRAM_CLK
set_location_assignment PIN_A15 -to I2S_LRCK
set_location_assignment PIN_A14 -to I2S_BCK
set_location_assignment PIN_A13 -to I2S_DATA
set_location_assignment PIN_R1 -to VGA_R[7]
set_location_assignment PIN_R2 -to VGA_R[6]
set_location_assignment PIN_R3 -to VGA_R[5]
set_location_assignment PIN_P1 -to VGA_R[4]
set_location_assignment PIN_P2 -to VGA_R[3]
set_location_assignment PIN_N1 -to VGA_R[2]
set_location_assignment PIN_N2 -to VGA_R[1]
set_location_assignment PIN_M1 -to VGA_R[0]
set_location_assignment PIN_W2 -to VGA_B[7]
set_location_assignment PIN_V3 -to VGA_B[6]
set_location_assignment PIN_W1 -to VGA_B[5]
set_location_assignment PIN_V2 -to VGA_B[4]
set_location_assignment PIN_V1 -to VGA_B[3]
set_location_assignment PIN_U2 -to VGA_B[2]
set_location_assignment PIN_U1 -to VGA_B[1]
set_location_assignment PIN_T3 -to VGA_B[0]
set_location_assignment PIN_AB4 -to VGA_G[7]
set_location_assignment PIN_AB3 -to VGA_G[6]
set_location_assignment PIN_Y6 -to VGA_G[5]
set_location_assignment PIN_AA4 -to VGA_G[4]
set_location_assignment PIN_Y4 -to VGA_G[3]
set_location_assignment PIN_Y3 -to VGA_G[2]
set_location_assignment PIN_Y2 -to VGA_G[1]
set_location_assignment PIN_Y1 -to VGA_G[0]
set_instance_assignment -name CURRENT_STRENGTH_NEW "MAXIMUM CURRENT" -to VGA_*
set_instance_assignment -name CURRENT_STRENGTH_NEW 4MA -to SPI_DO
set_instance_assignment -name FAST_INPUT_REGISTER ON -to SDRAM_DQ[*]
set_instance_assignment -name FAST_OUTPUT_REGISTER ON -to SDRAM_*
set_instance_assignment -name FAST_OUTPUT_ENABLE_REGISTER ON -to SDRAM_DQ[*]
set_instance_assignment -name CURRENT_STRENGTH_NEW "MAXIMUM CURRENT" -to SDRAM_*
# HDMI (ITE IT6613, configured by the ARM over I2C) and its I2S audio
set_location_assignment PIN_A4 -to HDMI_R[7]
set_location_assignment PIN_A3 -to HDMI_R[6]
set_location_assignment PIN_B4 -to HDMI_R[5]
set_location_assignment PIN_B3 -to HDMI_R[4]
set_location_assignment PIN_B2 -to HDMI_R[3]
set_location_assignment PIN_B1 -to HDMI_R[2]
set_location_assignment PIN_C4 -to HDMI_R[1]
set_location_assignment PIN_C3 -to HDMI_R[0]
set_location_assignment PIN_H3 -to HDMI_B[7]
set_location_assignment PIN_H2 -to HDMI_B[6]
set_location_assignment PIN_H1 -to HDMI_B[5]
set_location_assignment PIN_G3 -to HDMI_B[4]
set_location_assignment PIN_F2 -to HDMI_B[3]
set_location_assignment PIN_F1 -to HDMI_B[2]
set_location_assignment PIN_E1 -to HDMI_B[1]
set_location_assignment PIN_E2 -to HDMI_B[0]
set_location_assignment PIN_D2 -to HDMI_G[7]
set_location_assignment PIN_D1 -to HDMI_G[6]
set_location_assignment PIN_E6 -to HDMI_G[5]
set_location_assignment PIN_E4 -to HDMI_G[4]
set_location_assignment PIN_E3 -to HDMI_G[3]
set_location_assignment PIN_J4 -to HDMI_G[2]
set_location_assignment PIN_J6 -to HDMI_G[1]
set_location_assignment PIN_H4 -to HDMI_G[0]
set_location_assignment PIN_B6 -to HDMI_VS
set_location_assignment PIN_A6 -to HDMI_HS
set_location_assignment PIN_A5 -to HDMI_DE
set_location_assignment PIN_E5 -to HDMI_PCLK
set_location_assignment PIN_B9 -to HDMI_SDA
set_location_assignment PIN_B10 -to HDMI_SCL
set_location_assignment PIN_A10 -to HDMI_RST
set_location_assignment PIN_A9 -to HDMI_MCLK
set_location_assignment PIN_B7 -to HDMI_BCK
set_location_assignment PIN_A7 -to HDMI_LRCK
set_location_assignment PIN_C6 -to HDMI_SDATA
set_instance_assignment -name FAST_OUTPUT_REGISTER ON -to HDMI_R[*]
set_instance_assignment -name FAST_OUTPUT_REGISTER ON -to HDMI_G[*]
set_instance_assignment -name FAST_OUTPUT_REGISTER ON -to HDMI_B[*]
set_instance_assignment -name FAST_OUTPUT_REGISTER ON -to HDMI_HS
set_instance_assignment -name FAST_OUTPUT_REGISTER ON -to HDMI_VS
set_instance_assignment -name FAST_OUTPUT_REGISTER ON -to HDMI_DE
set_instance_assignment -name CURRENT_STRENGTH_NEW "MAXIMUM CURRENT" -to HDMI_R[*]
set_instance_assignment -name CURRENT_STRENGTH_NEW "MAXIMUM CURRENT" -to HDMI_G[*]
set_instance_assignment -name CURRENT_STRENGTH_NEW "MAXIMUM CURRENT" -to HDMI_B[*]
set_instance_assignment -name CURRENT_STRENGTH_NEW "MAXIMUM CURRENT" -to HDMI_PCLK
set_instance_assignment -name CURRENT_STRENGTH_NEW "MAXIMUM CURRENT" -to HDMI_DE
set_instance_assignment -name CURRENT_STRENGTH_NEW "MAXIMUM CURRENT" -to HDMI_HS
set_instance_assignment -name CURRENT_STRENGTH_NEW "MAXIMUM CURRENT" -to HDMI_VS
set_instance_assignment -name CURRENT_STRENGTH_NEW "MAXIMUM CURRENT" -to HDMI_SDA
set_instance_assignment -name CURRENT_STRENGTH_NEW "MAXIMUM CURRENT" -to HDMI_SCL
set_instance_assignment -name CURRENT_STRENGTH_NEW "MAXIMUM CURRENT" -to HDMI_RST
set_global_assignment -name VERILOG_MACRO "I2S_AUDIO_HDMI=1"
set_global_assignment -name VERILOG_MACRO "USE_HDMI=1"
set_instance_assignment -name CURRENT_STRENGTH_NEW 4MA -to HDMI_BCK
set_instance_assignment -name CURRENT_STRENGTH_NEW 4MA -to HDMI_LRCK
set_instance_assignment -name CURRENT_STRENGTH_NEW 4MA -to HDMI_SDATA
set_instance_assignment -name CURRENT_STRENGTH_NEW 4MA -to HDMI_MCLK
