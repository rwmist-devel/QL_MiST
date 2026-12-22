#!/usr/bin/env python3
"""QL.R02, the boot ROM of the MiSTer Gold Card, from the .hex of the submodule QL_MiSTer.
Usage: mkgcrom.py [QL_MiSTer/rtl/mgc_rom/mgc_rom.hex] [QL.R02]"""
import sys
src = sys.argv[1] if len(sys.argv) > 1 else 'QL_MiSTer/rtl/mgc_rom/mgc_rom.hex'
dst = sys.argv[2] if len(sys.argv) > 2 else 'QL.R02'
m = bytearray(65536)
for l in open(src):
    b = bytes.fromhex(l.strip()[1:])
    if len(b) > 4 and b[3] == 0:             # a record per word, with its word address
        a = (b[1] << 8 | b[2]) * 2
        m[a:a + b[0]] = b[4:4 + b[0]]
open(dst, 'wb').write(m)
