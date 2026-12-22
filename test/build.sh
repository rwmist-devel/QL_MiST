#!/bin/bash
# The test ROM (sim/build/test.rom) and its disks. Needs gcc-m68k-linux-gnu
cd "$(dirname "$0")/.."; P=m68k-linux-gnu-; B=sim/build; mkdir -p $B
${P}gcc -m68000 -Os -ffreestanding -fno-builtin -fno-tree-loop-distribute-patterns -fomit-frame-pointer -fno-delete-null-pointer-checks -nostdlib -Wl,-Ttext-segment=0x40000 -Wl,--build-id=none -Wl,-T,test/test.ld -o $B/test.elf test/test.c -lgcc || exit 1
${P}objcopy -O binary $B/test.elf $B/test_code.bin
${P}as -m68000 -o $B/start.o test/start.s && ${P}ld -Ttext=0 -o $B/start.elf $B/start.o 2>/dev/null; ${P}objcopy -O binary -j .text $B/start.elf $B/test.rom
python3 - $B <<'P'
import sys
def disk(x):
    o=bytearray()
    for l in range(1440):
        s=bytes((i^l^x)&255 for i in range(512)); o+=bytes([l>>8,l&255])+s[2:]
    return o
open(sys.argv[1]+'/a.img','wb').write(disk(0)); open(sys.argv[1]+'/tc_test.rom','wb').write(b''.join(i.to_bytes(2,'big') for i in range(0,32768,2)))
open(sys.argv[1]+'/b.img','wb').write(disk(0xaa))
P
ls -l $B/test_code.bin $B/test.rom
