| Test ROM of the floppy interface: it copies itself to $40000 (expansion RAM) and runs there
	.text
	.org 0
	.long 0x3f000, boot
	.rept 254
	.long bad
	.endr
boot:	move.w	#0x2700,%sr
	lea	_code_rom,%a0
	lea	0x40000,%a1
	move.w	#(0x4000/4-1),%d0
1:	move.l	(%a0)+,(%a1)+
	dbra	%d0,1b
	jmp	0x40000
bad:	move.w	#0xdead,0x3fff0
2:	bra	2b
	.org 0x1000
_code_rom:
	.incbin "sim/build/test_code.bin"
	.org 0xbffe
	.word 0
