#!/bin/bash
# The microdrive of rtl/mdv_sdram.v against the one of QL_MiSTer
cd "$(dirname "$0")/.."; B=sim/build; mkdir -p $B
verilator --cc --exe --build -O3 -MAKEFLAGS "OPT_FAST=-O3" --x-initial fast --noassert -Wno-fatal -Wno-lint -Wno-style -Wno-MULTIDRIVEN --top-module tb_mdv --Mdir $B/mdvt sim/tb_mdv.sv rtl/mdv_sdram.v QL_MiSTer/rtl/mdv.v "$PWD/sim/tb_mdv.cpp" > $B/mdv.log 2>&1 || { grep -m5 -E "%Error|error:" $B/mdv.log; exit 1; }
$B/mdvt/Vtb_mdv
