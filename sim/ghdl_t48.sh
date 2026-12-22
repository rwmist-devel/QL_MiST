#!/bin/bash
# T48 (VHDL) to Verilog for Verilator. The program ROM is a black box, given by sim/rom_t49.v
cd "$(dirname "$0")/.."; B=sim/build; mkdir -p $B/g; T=QL_MiSTer/rtl/T48
cat > $B/rom_t49_bb.vhd <<'V'
library ieee; use ieee.std_logic_1164.all;
entity rom_t49 is port(address: in std_logic_vector(10 downto 0); clock: in std_logic; q: out std_logic_vector(7 downto 0)); end rom_t49;
architecture bb of rom_t49 is begin q <= (others => '0'); end bb;
V
F="$(sed -n 's/.*qip_path) \(.*vhd\).*/\1/p' $T/T8049.qip)"
L="$T/t48_tb_pack-p.vhd"; for f in $F; do L="$L $T/$f"; done
ghdl -i --std=93c -fsynopsys -frelaxed --workdir=$B/g $B/rom_t49_bb.vhd $L
ghdl -m --std=93c -fsynopsys -frelaxed --workdir=$B/g t8049_notri 2>&1 | grep -i error
ghdl --synth --std=93c -fsynopsys -frelaxed --workdir=$B/g --out=verilog -ggate_port_input_g=0 t8049_notri > $B/t48.v
python3 - $B/t48.v <<'P'
import re, sys
s = open(sys.argv[1]).read()
open(sys.argv[1], 'w').write(re.sub(r'module rom_t49\b.*?endmodule', '', s, flags=re.S).replace('module t8049_notri', 'module t8049_notri #(parameter gate_port_input_g = 0)'))
P
grep -c . $B/t48.v
