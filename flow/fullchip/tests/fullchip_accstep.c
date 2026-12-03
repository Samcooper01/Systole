// Full-chip Gemmini test (2026-11-17): localize the "pipeline stall" that fullchip_accmode hits in its step 2 on the
// chip WITHOUT the accumulator write mode as well as with it. One scenario per program (compile with -DV=<n>), so a
// stall in one scenario cannot hide the others:
//   V=1  accumulating move-in alone: FP16 matrix into the accumulator, then a second one added on top of it
//   V=2  bank move-in to other rows, waited for, then one array result into the accumulator
//   V=3  two array results into the same accumulator region, the second accumulating
//   V=4  one accmode round with NO accumulating move-in (the second move-in overwrites)
//   V=5  one accmode round exactly as fullchip_accmode runs it
//   V=6  an accumulator-destined move-in and an array result to another region, nothing waited for
// Each prints region hashes; the words must match between the two chip configurations.
#include <stdint.h>
#include <stddef.h>
#include <stdio.h>
#include "include/gemmini_testutils.h"
#include "fullchip_matmul_data.h"

#define FP16_ONE 0x3C00
#ifndef V
#error "compile with -DV=<scenario>"
#endif

static uint16_t out[3][DIM][DIM] __attribute__((aligned(64)));

static uint32_t hash(uint16_t m[DIM][DIM]) {
  uint32_t h = 2166136261u;
  for (int i = 0; i < DIM; i++) for (int j = 0; j < DIM; j++) h = (h ^ m[i][j]) * 16777619u;
  return h;
}
static int differ(uint16_t m[DIM][DIM], const uint16_t g[DIM][DIM]) {
  int d = 0;
  for (int i = 0; i < DIM; i++) for (int j = 0; j < DIM; j++) d += m[i][j] != g[i][j];
  return d;
}

int main() {
  const uint32_t BANK = BANK_ROWS;
  const uint32_t A_sp = 0, B_sp = BANK, B2_sp = 2 * BANK;
  const uint32_t ACC = 1u << 31, ACCUMULATE = 1u << 30, FULL = 1u << 29;
  printf("ACCSTEP V=%d START\n", V);
  gemmini_flush(0);
  gemmini_extended3_config_ld(DIM * sizeof(int8_t), FP16_ONE, false, 0);
  gemmini_extended3_config_ld(DIM * sizeof(uint16_t), FP16_ONE, false, 1);
  gemmini_config_ex(OUTPUT_STATIONARY, NO_ACTIVATION, 0);
  gemmini_config_st(DIM * sizeof(uint16_t));
  gemmini_mvin(A_in, A_sp);
  gemmini_mvin(B_in, B_sp);
  gemmini_mvin(B2_in, B2_sp);
  gemmini_fence();
  printf("ACCSTEP setup done\n");
#if V == 1
  gemmini_extended_mvin2(C1_gold, ACC | (2 * DIM), DIM, DIM);
  gemmini_extended_mvin2(C2_gold, ACC | ACCUMULATE | (2 * DIM), DIM, DIM);
  gemmini_fence();
  printf("ACCSTEP accumulating move-in done\n");
#elif V == 2
  gemmini_mvin(B2_in, A_sp + 512);
  gemmini_fence();
  printf("ACCSTEP bank move-in to other rows done\n");
  gemmini_preload_zeros(ACC | 0);
  gemmini_compute_preloaded(A_sp, B_sp);
  gemmini_fence();
  printf("ACCSTEP array result done\n");
#elif V == 3
  gemmini_preload_zeros(ACC | 0);
  gemmini_compute_preloaded(A_sp, B_sp);
  gemmini_preload_zeros(ACC | ACCUMULATE | 0);
  gemmini_compute_preloaded(A_sp, B_sp);
  gemmini_fence();
  printf("ACCSTEP accumulating array result done\n");
#elif V == 4 || V == 5
  gemmini_extended_mvin2(C1_gold, ACC | (2 * DIM), DIM, DIM);
  gemmini_mvin(B2_in, A_sp + 512);
  gemmini_preload_zeros(ACC | 0);
  gemmini_compute_preloaded(A_sp, B_sp);
  gemmini_extended_mvin2(C2_gold, ACC | (V == 5 ? ACCUMULATE : 0) | (2 * DIM), DIM, DIM);
  gemmini_mvin(A_in, B_sp + 512);
  gemmini_preload_zeros(ACC | DIM);
  gemmini_compute_preloaded(A_sp, B2_sp);
  gemmini_fence();
  printf("ACCSTEP round done\n");
#elif V == 6
  gemmini_extended_mvin2(C2_gold, ACC | (2 * DIM), DIM, DIM);
  gemmini_preload_zeros(ACC | 0);
  gemmini_compute_preloaded(A_sp, B_sp);
  gemmini_fence();
  printf("ACCSTEP move-in beside an array result done\n");
#endif
  for (int r = 0; r < 3; r++) gemmini_mvout(out[r], ACC | FULL | (r * DIM));
  gemmini_fence();
  printf("ACCSTEP V=%d M0 hash %08x (%d differ from A.B)  M1 hash %08x (%d differ from A.B2)  M2 hash %08x (%d from C1, %d from C2)\n", V,
         hash(out[0]), differ(out[0], C1_gold), hash(out[1]), differ(out[1], C2_gold), hash(out[2]), differ(out[2], C1_gold), differ(out[2], C2_gold));
  printf("ACCSTEP V=%d DONE\n", V);
  return 0;
}
