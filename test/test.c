/* Test of the Trump Card floppies and of the OS card, with the loops of real software: fd_xfer and fd_wtrack
 * are those of the BIOS of CP/M-68K for the QL (Alvaro Alea). Results: a word per test at $3FFF0, 0 = good */
typedef unsigned char u8; typedef unsigned short u16; typedef unsigned long u32;
#define FDC ((volatile u8 *)0x1C000)
#define CTL (*(volatile u8 *)0x1E000)
#define MARK (*(volatile u16 *)0x3FFF0)
void main(void);
__asm__(".section .init\n.globl _start\n_start: lea 0x3f000,%sp\n jsr main\n1: bra 1b\n.text\n");
static u8 buf[7168] __attribute__((aligned(2)));
static u8 ref[16];
static void wait_us(u32 n) { while (n--) __asm__ volatile("nop"); }
static u8 fwait(void) { u32 n = 0x80000; wait_us(16); while (n--) { u8 s = FDC[0]; if (!(s & 1)) return s; } FDC[0] = 0xD0; wait_us(20); return 0xff; }
static u16 xfer(u8 cmd, u8 *p, int wr, u16 len) {
	register u8 *a1 __asm__("a1") = p; register volatile u8 *a2 __asm__("a2") = FDC;
	register u16 d5 __asm__("d5") = len - 1; register u16 d7 __asm__("d7") = wr; register u32 d6 __asm__("d6") = 0x60000;
	register u16 d0 __asm__("d0") = cmd;
	__asm__ volatile(
	"move.b %%d0,(%%a2)\n tst.w %%d7\n bne 4f\n"
	"1: move.b (%%a2),%%d0\n btst #1,%%d0\n bne 2f\n subq.l #1,%%d6\n beq 9f\n btst #0,%%d0\n bne 1b\n bra 9f\n"
	"2: move.b 3(%%a2),(%%a1)+\n dbra %%d5,1b\n bra 9f\n"
	"4: move.b (%%a2),%%d0\n btst #1,%%d0\n bne 5f\n subq.l #1,%%d6\n beq 9f\n btst #0,%%d0\n bne 4b\n bra 9f\n"
	"5: move.b (%%a1)+,3(%%a2)\n dbra %%d5,4b\n"
	"9:\n" : "+a"(a1), "+d"(d5), "+d"(d6), "+d"(d0) : "a"(a2), "d"(d7) : "memory", "cc");
	return d5 + 1;           /* bytes that are left */
}
static u16 seek(u8 c) { u8 s; if (c == 0) { FDC[0] = 0x08; s = fwait(); return !(s & 4); } FDC[3] = c; FDC[0] = 0x1a; s = fwait(); return s & 0x10 || FDC[1] != c; }
static u16 rd(u8 s, u8 *p) { FDC[2] = s; if (xfer(0x88, p, 0, 512)) { return 0x100 | (fwait() & 0x7f); } return fwait() & 0x7f; }
static u16 wr(u8 s, u8 *p) { FDC[2] = s; if (xfer(0xAA, p, 1, 512)) { return 0x100 | (fwait() & 0x7f); } return fwait() & 0x7f; }
/* sector contents made by the test bench: LBA (2 bytes), then byte i = i ^ lba */
static u16 chk(u8 *p, u16 lba, u8 x) { u16 i; if (p[0] != (u8)(lba >> 8) || p[1] != (u8)lba) return 1; for (i = 2; i < 512; i++) if (p[i] != (u8)(i ^ lba ^ x)) return 2; return 0; }
static void mk(u8 *p, u16 lba, u8 x) { u16 i; p[0] = lba >> 8; p[1] = lba; for (i = 2; i < 512; i++) p[i] = i ^ lba ^ x; }
static u8 *fill(u8 *p, u8 v, u16 n) { while (n--) *p++ = v; return p; }
static u16 fmt(u8 c, u8 h, u8 v) {
	u8 *p = fill(buf, 0x4e, 60); u8 s; u16 left;
	for (s = 1; s <= 9; s++) { p = fill(p, 0, 12); p = fill(p, 0xf5, 3); *p++ = 0xfe; *p++ = c; *p++ = h; *p++ = s; *p++ = 2; *p++ = 0xf7; p = fill(p, 0x4e, 22); p = fill(p, 0, 12); p = fill(p, 0xf5, 3); *p++ = 0xfb; p = fill(p, v, 512); *p++ = 0xf7; p = fill(p, 0x4e, 84); }
	fill(p, 0x4e, 6656 - (p - buf));
	left = xfer(0xFA, buf, 1, 6656); s = fwait(); return (s & 0x44) | (left > 700 ? 0x200 : 0);
}
static volatile u16 trapped;
__asm__("trap_h: addq.w #1,trapped\n rte\n"); extern void trap_h(void);
void main(void) {
	u16 i, e; volatile u8 *low = (volatile u8 *)0;
	/* 1: memory */
	e = 0; for (i = 0; i < 2000; i++) ((volatile u16 *)0x60000)[i] = i * 257; ((volatile u8 *)0x60000)[7] = 0x5a; ((volatile u8 *)0x60000)[8] = 0xa5;
	for (i = 0; i < 2000; i++) { u16 v = i * 257; if (i == 3) v = (v & 0xff00) | 0x5a; if (i == 4) v = (v & 0xff) | 0xa500; if (((volatile u16 *)0x60000)[i] != v) e++; }
	*(volatile u32 *)0xFFFFC = 0x12345678; *(volatile u32 *)0x7FFFC = 0x9abcdef0; if (*(volatile u32 *)0xFFFFC != 0x12345678) e |= 0x8000; MARK = e;
	/* 2: OS card: the vectors of the ROM in the RAM, a TRAP #2 of ours */
	for (i = 0; i < 0x3fc; i += 2) *(volatile u16 *)(u32)i = *(volatile u16 *)(u32)i; *(volatile u32 *)0x88 = (u32)trap_h; e = *(volatile u32 *)0x88 == (u32)trap_h ? 1 : 0;
	low[0x3fe] = 0; if (*(volatile u32 *)0x88 != (u32)trap_h) e |= 2; if (!e) { trapped = 0; __asm__ volatile("trap #2"); if (trapped != 1) e |= 4; } if (*(volatile u32 *)0 != 0x3f000) e |= 8; low[0x3fe] = 0; if (*(volatile u32 *)0x88 == (u32)trap_h) e |= 16; MARK = e;
	/* 3: paging of the ROM of the card at $C0000 (its words are their addresses) */
	{ volatile u16 *w = (volatile u16 *)0xC0100, *r = (volatile u16 *)0x10100, *x = (volatile u16 *)0xC000; u16 t; w[0] = 0x1234; e = w[0] != 0x1234; t = x[0]; e |= (w[0] != 0x100) << 1; e |= (r[0] != 0x100) << 2; e |= (w[0] != 0x1234) << 3; t = x[0]; e |= (w[0] != 0x1234) << 4; (void)t; MARK = e; }
	/* 4: an empty selection: no TR00, and drive 1: Restore finds the track 0 */
	FDC[0] = 0xD0; wait_us(50); CTL = 0; e = (FDC[0] & 4) ? 1 : 0; CTL = 0x06; wait_us(50); if (seek(0)) e |= 2; MARK = e;
	/* 4: the 18 sectors of the cylinder 0 in one pass */
	e = 0; for (i = 0; i < 9; i++) { u16 r = rd(i + 1, buf); if (r) e = 0x1000 | r; else if (chk(buf, i, 0)) e = 0x2000 | i; } MARK = e;
	CTL = 0x0e; for (i = 0; i < 9; i++) { u16 r = rd(i + 1, buf); if (r) e = 0x1000 | r; else if (chk(buf, 9 + i, 0)) e = 0x2000 | i; } MARK = e;
	/* 6: far seek, then a multiple read of the track */
	e = seek(79); CTL = 0x06; for (i = 1; i < 10; i++) { u16 r = rd(i, buf); if (r) e = 0x1000 | r; else if (chk(buf, 79 * 18 + i - 1, 0)) e = 0x2000 | i; } MARK = e;
	e = seek(40); FDC[2] = 1; if (xfer(0x98, buf, 0, 9 * 512)) e = 0x100; else { for (i = 0; i < 9; i++) if (chk(buf + 512 * i, 720 + i, 0)) e = 0x2000 | i; } e |= !(fwait() & 0x10) ? 0x80 : 0; if (FDC[2] != 10) e |= 0x40; MARK = e;
	/* 8: writes, and read back at once; then another track and back */
	e = 0; for (i = 1; i < 10; i += 2) { u16 r; mk(buf, 720 + i - 1, 0x55); r = wr(i, buf); if (r) e = 0x1000 | r; } for (i = 1; i < 10; i++) { u16 r = rd(i, buf); if (r) e = 0x3000 | r; else if (chk(buf, 720 + i - 1, i & 1 ? 0x55 : 0)) e = 0x2000 | i; } MARK = e;
	e = seek(41); if (rd(3, buf) || chk(buf, 41 * 18 + 2, 0)) e |= 2; e |= seek(40); for (i = 1; i < 10; i++) { u16 r = rd(i, buf); if (r) e = 0x3000 | r; else if (chk(buf, 720 + i - 1, i & 1 ? 0x55 : 0)) e = 0x2000 | i; } MARK = e;
	/* 10: Read Address: cylinder, side, sector, length and CRC */
	e = 0; for (i = 0; i < 3; i++) { u16 c = 0xffff, k, j; static const u8 a[4] = {0xa1, 0xa1, 0xa1, 0xfe}; if (xfer(0xC8, ref, 0, 6)) e |= 1; fwait(); for (k = 0; k < 10; k++) { c ^= (k < 4 ? a[k] : ref[k - 4]) << 8; for (j = 0; j < 8; j++) c = c & 0x8000 ? (c << 1) ^ 0x1021 : c << 1; } if (c) e |= 2; if (ref[0] != 40 || ref[1] || ref[3] != 2 || FDC[2] != 40) e |= 4; } MARK = e;
	/* 11: format a track, read it */
	e = seek(50); CTL = 0x0e; wait_us(50); e |= fmt(50, 1, 0xe5); for (i = 1; i < 10; i++) { u16 r = rd(i, buf), k; if (r) e = 0x3000 | r; for (k = 0; k < 512; k++) if (buf[k] != 0xe5) e |= 0x4000; } MARK = e;
	/* 12: a sector that does not exist: record not found; wrong track */
	e = rd(10, buf) != 0x110; FDC[1] = 3; if (rd(1, buf) != 0x110) e |= 2; FDC[1] = 50; if (rd(1, buf)) e |= 4; MARK = e;
	/* 13: the second drive: its own head, a copy of a sector from one to the other */
	CTL = 0x05; wait_us(50); e = seek(0); if (seek(20)) e |= 2; if (rd(5, buf) || chk(buf, 20 * 18 + 4, 0xaa)) e |= 4; CTL = 0x06; FDC[1] = 50; if (rd(5, buf) || chk(buf, 50 * 18 + 4, 0)) e |= 8; if (seek(1)) e |= 16; if (wr(7, buf)) e |= 32; MARK = e;
	/* 14: the third one is empty: the read waits, Force Interrupt ends it */
	CTL = 0x14; wait_us(50); FDC[0] = 0x88; wait_us(20000); e = !(FDC[0] & 1); FDC[0] = 0xD0; wait_us(50); if (FDC[0] & 1) e |= 2; MARK = e;
	CTL = 0; wait_us(200000); MARK = 0x600D;
}
