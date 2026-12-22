// Simulation of the QL core: files, SD images, keyboard and pictures.
// tb OS.rom [-t trump.rom] [-1 mdv1] [-g gold card.rom] [-f0 qlsd.win] [-f1 img] [-f2 img] [-f3 img] [-s speed] [-r ram] [-o] (OS card)
//    [-ms n] [-pic every_ms prefix] [-type ms text] [-poke ms file addr] [-dump file addr len] [-stop addr value]
#include "Vtb_core.h"
#include "Vtb_core___024root.h"
#include "verilated.h"
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>
#include <algorithm>
typedef std::vector<uint8_t> buf;
static Vtb_core* t; static uint64_t cyc = 0;
static buf load(const char* f) { buf b; FILE* p = fopen(f, "rb"); if (!p) { perror(f); exit(1); } int c; while ((c = fgetc(p)) != EOF) b.push_back(c); fclose(p); return b; }
#define MEM t->rootp->tb_core__DOT__chip__DOT__mem
static uint8_t rd8(uint32_t a) { uint16_t w = MEM[a >> 1]; return a & 1 ? w : w >> 8; }
static void wr8(uint32_t a, uint8_t v) { uint16_t w = MEM[a >> 1]; MEM[a >> 1] = a & 1 ? (w & 0xff00) | v : (w & 0xff) | (v << 8); }
static buf img[4]; static std::string iname[4]; static bool dirty[4]; static int nrd, nwr;
static int sd_lat = 84 * 800;   // clocks until the io controller answers
static void sd_step() {
	static int st = 0, w = 0, n = 0, sl = 0; static uint32_t lba; static bool rd;
	t->sd_buff_wr = 0;
	switch (st) {
	case 0: if (t->sd_rd | t->sd_wr) { st = 1; w = sd_lat; rd = t->sd_rd != 0; uint8_t m = t->sd_rd | t->sd_wr; sl = m & 1 ? 0 : m & 2 ? 1 : m & 4 ? 2 : 3; lba = t->sd_lba; } break;
	case 1: if (--w == 0) { t->sd_ack = 1; n = 0; w = 0; st = 2; (rd ? nrd : nwr)++; if ((uint64_t)lba * 512 + 512 > img[sl].size()) printf("SD: slot %d lba %u out of the image\n", sl, lba); } break;
	case 2: { size_t p = (size_t)lba * 512 + n; if (w == 0) { t->sd_buff_addr = n; if (rd) { t->sd_buff_dout = p < img[sl].size() ? img[sl][p] : 0; } }
		if (w == 10 && rd) t->sd_buff_wr = 1;
		if (w == 20 && !rd && p < img[sl].size()) { img[sl][p] = t->sd_buff_din; dirty[sl] = true; }
		if (++w == 28) { w = 0; if (++n == 512) st = 3; } } break;
	case 3: t->sd_ack = 0; st = 4; w = 50; break;
	case 4: if (--w == 0) st = 0; break;
	}
}
static uint8_t fb[256][512]; static int px, py; static uint64_t bad;
static bool acc[1]; static uint32_t ring[128], rp = 0; static uint16_t ringd[128]; static int trace = 0, ntest = 0;
struct Chg { uint32_t a; };
static std::string wavn; static std::vector<int16_t> wav; static int ayw;
static void tick() {
	t->clk = 1; t->eval();
	t->clk = 0; t->eval();
	cyc++;
	sd_step();
	if (!wavn.empty() && cyc % 2625 == 0) wav.push_back((t->ay_a + t->ay_b + t->ay_c) * 40);   // 32 kHz
	if (t->dbg_stb && !t->dbg_rw && ((t->dbg_a & 0xf6000) == 0xc2000)) if (ayw++ < 24) printf("%9.2f ms  qs w %06x %04x\n", cyc / 84000.0, t->dbg_a, t->dbg_dout);
	if ((trace & 8) && t->dbg_stb && ((t->dbg_a >> 14) == 0x32 || ((t->dbg_a >> 15) == 2 && cyc > 84000ull * 2400))) { static int n; if (n++ < 60) printf("%9.3f ms %c %06x\n", cyc / 84000.0, t->dbg_rw ? 'r' : 'w', t->dbg_a); }
	if (!(cyc & 7)) { static int ohb, ovb; if (!t->vb && !t->hb && py < 256 && px < 512) fb[py][px++] = t->r << 2 | t->g << 1 | t->b;
		if (t->hb && !ohb) { if (!t->vb) py++; px = 0; } if (t->vb) py = 0; ohb = t->hb; ovb = t->vb; }
	if (t->dbg_stb && !t->dbg_rw && t->dbg_a == 0x3fff0) printf("%9.2f ms  test %d: %04x\n", cyc / 84000.0, ++ntest, t->dbg_dout);
	if (t->dbg_stb && !t->dbg_reset) { ring[rp++ & 127] = t->dbg_a | (t->dbg_rw ? 0 : 1u << 31) | t->dbg_fc << 24; ringd[(rp - 1) & 127] = t->dbg_dout; }
	if (trace & 4) { static int oi; if (oi && !t->dbg_ipc) printf("%9.3f ipc\n", cyc / 84000.0); oi = t->dbg_ipc; if (t->dbg_stb && !t->dbg_rw && (t->dbg_a >> 1) == 0x18002 / 2) printf("%9.3f w %x\n", cyc / 84000.0, t->dbg_dout & 0xff); }
	if ((trace & 3) && t->dbg_stb && !t->dbg_reset) { static uint32_t la; if ((t->dbg_a & 0xfc000) == 0x1c000 || (trace & 2)) printf("%llu %c %06x\n", (unsigned long long)cyc, t->dbg_rw ? 'r' : 'w', t->dbg_a); }
}
static void ppm(const std::string& n) { FILE* f = fopen(n.c_str(), "wb"); fprintf(f, "P6\n512 256\n255\n"); for (auto& r : fb) for (uint8_t p : r) { fputc(p & 4 ? 255 : 0, f); fputc(p & 2 ? 255 : 0, f); fputc(p & 1 ? 255 : 0, f); } fclose(f); }
static void download(const char* f, int idx) { buf b = load(f); if (b.size() & 1) b.push_back(0); t->ioctl_index = idx; t->ioctl_download = 1; for (int i = 0; i < 100; i++) tick();
	for (size_t i = 0; i < b.size(); i += 2) { t->ioctl_addr = i; t->ioctl_dout = b[i] | b[i + 1] << 8; t->ioctl_wr = 1; tick(); t->ioctl_wr = 0; for (int k = 0; k < 55; k++) tick(); }
	for (int i = 0; i < 100; i++) tick(); t->ioctl_download = 0; for (int i = 0; i < 100; i++) tick(); }
static void mount(int k) { t->img_size = img[k].size(); tick(); t->img_mounted = 1 << k; for (int i = 0; i < 200; i++) tick(); t->img_mounted = 0; for (int i = 0; i < 2000; i++) tick(); }
// PS/2 set 2
static int sc(char c, bool& sh) { sh = false; if (c >= 'A' && c <= 'Z') { c += 32; } static const char* k = "abcdefghijklmnopqrstuvwxyz0123456789 \n,./;'[]\\-=";
	static const uint8_t v[] = {0x1c,0x32,0x21,0x23,0x24,0x2b,0x34,0x33,0x43,0x3b,0x42,0x4b,0x3a,0x31,0x44,0x4d,0x15,0x2d,0x1b,0x2c,0x3c,0x2a,0x1d,0x22,0x35,0x1a,0x45,0x16,0x1e,0x26,0x25,0x2e,0x36,0x3d,0x3e,0x46,0x29,0x5a,0x41,0x49,0x4a,0x4c,0x52,0x54,0x5b,0x5d,0x4e,0x55};
	static const char* s = "<>?:\"{}|_+)!@#$%^&*("; static const char* u = ",./;'[]\\-=0123456789";
	const char* q = strchr(s, c); if (q && c) { sh = true; c = u[q - s]; }
	const char* p = strchr(k, c); return p ? v[p - k] : 0; }
static void key(int code, bool dn, bool ext = false) { t->ps2_key = ((t->ps2_key ^ 0x400) & 0x400) | (dn ? 0x200 : 0) | (ext ? 0x100 : 0) | code; }
int main(int argc, char** argv) {
	setvbuf(stdout, 0, _IOLBF, 0);
	t = new Vtb_core; std::vector<std::string> A(argv + 1, argv + argc); std::string trump, qrom, mdv1, gc, prefix; int ms = 100, pic = 0, spd = 0, ram = 0; bool osc = false, wp = false, notc = false;
	struct Ev { int ms; int kind; std::string s; uint32_t a; }; std::vector<Ev> ev; struct D { std::string f; uint32_t a, l; }; std::vector<D> dumps; int tail = 0; uint32_t stopa = 0, stopv = 0;
	for (size_t i = 1; i < A.size(); i++) { auto n = [&] { return A.at(++i); }; std::string o = A[i];
		if (o == "-t") trump = n(); else if (o == "-q") qrom = n(); else if (o == "-wav") wavn = n(); else if (o == "-g") gc = n(); else if (o == "-1") mdv1 = n(); else if (o == "-f0" || o == "-f1" || o == "-f2" || o == "-f3") { int k = o[2] - '0'; iname[k] = n(); img[k] = load(iname[k].c_str()); }
		else if (o == "-s") spd = atoi(n().c_str()); else if (o == "-r") ram = atoi(n().c_str()); else if (o == "-o") osc = true; else if (o == "-wp") wp = true; else if (o == "-notc") notc = true;
		else if (o == "-ms") ms = atoi(n().c_str()); else if (o == "-pic") { pic = atoi(n().c_str()); prefix = n(); }
		else if (o == "-type") { int m = atoi(n().c_str()); std::string s = n(), r; for (size_t j = 0; j < s.size(); j++) if (s[j] == '\\' && s[j + 1] == 'n') { r += '\n'; j++; } else r += s[j]; ev.push_back({m, 0, r, 0}); }
		else if (o == "-poke") { int m = atoi(n().c_str()); std::string f = n(); ev.push_back({m, 1, f, (uint32_t)strtoul(n().c_str(), 0, 16)}); }
		else if (o == "-key") { int m = atoi(n().c_str()); ev.push_back({m, 2, "", (uint32_t)strtoul(n().c_str(), 0, 16)}); }
		else if (o == "-dump") { D d; d.f = n(); d.a = strtoul(n().c_str(), 0, 16); d.l = strtoul(n().c_str(), 0, 0); dumps.push_back(d); }
		else if (o == "-stop") { stopa = strtoul(n().c_str(), 0, 16); stopv = strtoul(n().c_str(), 0, 16); } else if (o == "-lat") sd_lat = 84 * atoi(n().c_str());
		else if (o == "-tail") tail = atoi(n().c_str()); else if (o == "-trace") trace = atoi(n().c_str()); else { printf("? %s\n", o.c_str()); return 1; } }
	t->opt_speed = spd; t->opt_ram = ram; t->opt_oscard = osc; t->opt_wprot = wp; t->opt_trump_off = notc; t->reset_in = 0; t->rtc = 0x4002261222114500ull;
	for (int i = 0; i < 20; i++) tick(); t->locked = 1; for (int i = 0; i < 25000; i++) tick();
	download(A[0].c_str(), 0); if (!trump.empty()) download(trump.c_str(), 1); if (!gc.empty()) download(gc.c_str(), 2); if (!qrom.empty()) download(qrom.c_str(), 6); if (!mdv1.empty()) download(mdv1.c_str(), 3);
	for (int k = 0; k < 4; k++) if (!img[k].empty()) mount(k);
	uint64_t c0 = cyc; std::string q; size_t qp = 0; uint64_t qt = 0; int qs = 0; bool sh = false; size_t e = 0; std::stable_sort(ev.begin(), ev.end(), [](const Ev& a, const Ev& b) { return a.ms < b.ms; });
	for (int m = 0; m < ms; m++) {
		while (e < ev.size() && ev[e].ms <= m) { auto& v = ev[e++]; if (v.kind == 0) { q += v.s; } else if (v.kind == 2) { key(v.a & 0xff, true, v.a & 0x100); for (int i = 0; i < 84000 * 40; i++) tick(); m += 40; key(v.a & 0xff, false, v.a & 0x100); }
			else { buf b = load(v.s.c_str()); for (size_t i = 0; i < b.size(); i++) wr8(v.a + i, b[i]); printf("poked %zu bytes at %x\n", b.size(), v.a); } }
		if (qp < q.size() && (uint64_t)m >= qt) { static int code; switch (qs) { case 0: code = sc(q[qp], sh); if (sh) { key(0x12, true); qt = m + 25; qs = 1; } else { key(code, true); qt = m + 45; qs = 2; } break;
			case 1: key(code, true); qt = m + 45; qs = 2; break; case 2: key(code, false); qt = m + 25; qs = sh ? 3 : 0; if (!sh) qp++; break; case 3: key(0x12, false); qt = m + 30; qs = 0; qp++; break; } }
		for (int i = 0; i < 84000; i++) tick();
		if (pic && m % pic == pic - 1) { char n[64]; snprintf(n, 64, "_%05d.ppm", m + 1); ppm(prefix + n); }
		if (stopa && ((rd8(stopa) << 8 | rd8(stopa + 1)) == stopv)) { printf("stop at %d ms\n", m); break; }
	}
	if (tail) for (int i = tail; i > 0; i--) { uint32_t v = ring[(rp - i) & 127]; printf("%c%d %06x%s", v >> 31 ? 'w' : 'r', v >> 24 & 7, v & 0xffffff, v >> 31 ? "" : i % 10 == 1 ? "\n" : "  "); if (v >> 31) printf("=%04x%s", ringd[(rp - i) & 127], i % 10 == 1 ? "\n" : "  "); }
	for (auto& d : dumps) { FILE* f = fopen(d.f.c_str(), "wb"); for (uint32_t i = 0; i < d.l; i++) fputc(rd8(d.a + i), f); fclose(f); }
	for (int k = 0; k < 4; k++) if (dirty[k]) { FILE* f = fopen((iname[k] + ".out").c_str(), "wb"); fwrite(img[k].data(), 1, img[k].size(), f); fclose(f); }
	if (!wavn.empty()) { FILE* f = fopen(wavn.c_str(), "wb"); fwrite(wav.data(), 2, wav.size(), f); fclose(f); } printf("QSound writes %d\n", ayw);
	printf("%llu clocks, SDRAM errors %d, refresh max %d clk, SD reads %d writes %d\n", (unsigned long long)(cyc - c0), t->rootp->tb_core__DOT__chip__DOT__errors, t->rootp->tb_core__DOT__chip__DOT__max_ref, nrd, nwr);
	return 0;
}
