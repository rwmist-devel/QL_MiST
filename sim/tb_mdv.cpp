#include "Vtb_mdv.h"
#include "verilated.h"
#include <cstdio>
int main() { Vtb_mdv t; for (long i = 0; i < 700000000L; i++) { t.clk = 1; t.eval(); t.clk = 0; t.eval(); } printf("microdrive: %d differences in %d clocks, %d gaps\n", t.err, t.n, t.gaps); }
