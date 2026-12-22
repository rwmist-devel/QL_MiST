#!/bin/bash
# The SDRAM controller against a model of the chip that checks its times, with several delays of its clock
cd "$(dirname "$0")/.."; B=sim/build; mkdir -p $B
for d in ${*:-0 1000 2000 3000 4000 5000}; do
verilator --binary --timing -O3 -Wno-fatal -Wno-lint -Wno-style -Wno-MULTIDRIVEN -Wno-BLKANDNBLK -Wno-INITIALDLY --top-module tb_sdram --Mdir $B/sdr$d -GDCK=$d sim/tb_sdram.sv sim/sdram_model.sv rtl/sdram_ql.sv > $B/sdr.log 2>&1 || { grep -m5 %Error $B/sdr.log; exit 1; }
$B/sdr$d/Vtb_sdram | grep -v finish
done
