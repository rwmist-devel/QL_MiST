#!/bin/bash
# Builds the simulation of the core: sim/build/obj/Vtb_core. Needs verilator, ghdl and python3
# SDRAM8=1 sim/build.sh builds it with an SDRAM of 8 MB (12 rows, 8 columns), in sim/build/obj8
cd "$(dirname "$0")/.."; B=sim/build; O=$B/obj; mkdir -p $B
[ -n "$SDRAM8" ] && { O=$B/obj8; VFLAGS="$VFLAGS -GROWS=12 -GCOLS=8 -GBANK_ROM=2 -GBANK_MDV=3"; }
[ -s $B/t48.v ] || bash sim/ghdl_t48.sh
M=QL_MiSTer/rtl
python3 - $M/ipc8049-hermes.hex > $B/ipc.mem <<'P'
import sys
m=[0]*2048
for l in open(sys.argv[1]):
    b=bytes.fromhex(l.strip()[1:])
    if b[3]==0:
        for i in range(b[0]): m[b[1]*256+b[2]+i]=b[4+i]
print('\n'.join('%02x'%x for x in m))
P
cp $M/fx68k/*.mem $B/
# packed structs, so that Verilator can break the false loops (sim/fx68k.vlt)
mkdir -p $B/fx; for f in fx68k fx68kAlu uaddrPla; do sed "s/typedef struct {/typedef struct packed {/" $M/fx68k/$f.sv > $B/fx/$f.sv; done
verilator --cc --exe --build -j 2 -O3 -MAKEFLAGS "OPT_FAST='-O3 -march=native' OPT_SLOW='-O1'" --x-assign fast --x-initial fast --noassert -Wno-fatal -Wno-lint -Wno-style \
  -Wno-MULTIDRIVEN -Wno-BLKANDNBLK -Wno-LATCH -Wno-UNOPTFLAT --top-module tb_core --Mdir $O $VFLAGS sim/fx68k.vlt \
  sim/tb_core.sv sim/sdram_chip.sv sim/rom_t49.v $B/t48.v rtl/{ql_core,sdram_ql,trump_fdc,rtc_ql,qsound}.sv rtl/jt49/*.v rtl/{zx8302_2mdv,mdv_sdram}.v \
  $M/{ipc,keyboard,qimi,qlromext,zx8301}.v $M/ql_timing.sv $B/fx/{fx68k,fx68kAlu,uaddrPla}.sv mist-modules/sd_card.v "$PWD/sim/tb_core.cpp" > $B/build.log 2>&1 || { grep -m12 -E "%Error|error:" $B/build.log; exit 1; }
echo ok
