// Full-chip Gemmini test (2026-11-17, patch 0033): execute owns the accumulator write port for good.
// The frozen Scratchpad's load path into the accumulator was signed off with a constraint hole, so the chip never
// uses it: the accumulator write valid is the constant 1, and a load whose destination is the accumulator is taken
// off the reservation station and reported complete WITHOUT running. This program shows what the chip still does
// and what software uses instead of an accumulator load:
//   step 1  array results into regions 0 and 1 interleaved with scratchpad bank move-ins (the accmode interleaving
//           without its accumulator loads); the two hashes must equal the reference simulator's M0 and M1 hashes.
//   step 2  "load a matrix into the accumulator" through execute: preload D, compute with no A and no B gives
//           C = D. Checked against the FP16 value of every D entry.
//   step 3  bias: D first, then accumulate A.B, against A.B first, then accumulate D (one FP16 add, commutative,
//           so the two must agree bit for bit), and against C1_gold + D where that sum is exact in FP16.
//   step 4  three loads into the accumulator (plain, accumulating, zero fill) return without hanging and change
//           nothing (the simulator prints one "SYSTOLE ACCLOAD NOT RUN" line each); an execute afterwards is right.
// The last accumulator row (511) is never touched: the chip reserves it (the pad row).
#include <stdint.h>
#include <stddef.h>
#include <stdio.h>
#include "include/gemmini_testutils.h"
#include "fullchip_matmul_data.h"

#define FP16_ONE 0x3C00
#define ROUNDS 4
// STEPS (2026-11-17): bit mask of the steps to run (bit 0 = step 1 ... bit 3 = step 4), so the program can be split
// into shorter simulations that run side by side. Steps 3 and 4 need step 2 (it fills region 2). Default: all four.
#ifndef STEPS
#define STEPS 15
#endif

static uint16_t out[3][DIM][DIM] __attribute__((aligned(64)));
static uint16_t keep[DIM][DIM] __attribute__((aligned(64)));

static uint32_t hash(uint16_t m[DIM][DIM]) {
  uint32_t h = 2166136261u;
  for (int i = 0; i < DIM; i++) for (int j = 0; j < DIM; j++) h = (h ^ m[i][j]) * 16777619u;
  return h;
}

// FP16 bit pattern of an integer with |v| <= 2048 (exact), and the integer behind an FP16 pattern that holds one
static uint16_t fp16_of_int(int v) {
  if (v == 0) return 0;
  uint16_t s = v < 0 ? 0x8000 : 0; unsigned m = v < 0 ? -v : v; int e = 0;
  while ((m >> (e + 1)) != 0) e++;                       // m in [2^e, 2^(e+1))
  return s | ((e + 15) << 10) | (((m << 10) >> e) & 0x3ff);
}
static int int_of_fp16(uint16_t b, int *ok) {             // *ok = 0 unless an exact integer with |v| <= 2048
  int e = (b >> 10) & 0x1f, f = b & 0x3ff; *ok = 1;
  if (e == 0 && f == 0) return 0;
  if (e < 15 || e > 26) { *ok = 0; return 0; }
  unsigned m = (0x400 | f); int sh = e - 25;              // value = m * 2^(e - 15 - 10)
  if (sh < 0) { if (m & ((1u << -sh) - 1)) { *ok = 0; return 0; } m >>= -sh; } else m <<= sh;
  if (m > 2048) { *ok = 0; return 0; }
  return (b & 0x8000) ? -(int)m : (int)m;
}

int main() {
  const uint32_t BANK = BANK_ROWS;                 // rows per scratchpad bank
  const uint32_t A_sp = 0, B_sp = BANK, B2_sp = 2 * BANK;
  const uint32_t ACC = 1u << 31, ACCUMULATE = 1u << 30, FULL = 1u << 29;
  int d, n, dx = 0;
  printf("FULLCHIP ACCOWN START (steps mask %d)\n", STEPS);
  gemmini_flush(0);
  gemmini_extended3_config_ld(DIM * sizeof(int8_t), FP16_ONE, false, 0);    // load state 0: byte matrices (banks)
  gemmini_extended3_config_ld(DIM * sizeof(uint16_t), FP16_ONE, false, 1);  // load state 1: FP16 matrices (step 4)
  gemmini_config_ex(OUTPUT_STATIONARY, NO_ACTIVATION, 0);
  gemmini_config_st(DIM * sizeof(uint16_t));
  gemmini_mvin(A_in, A_sp);
  gemmini_mvin(B_in, B_sp);
  gemmini_mvin(B2_in, B2_sp);
  gemmini_fence();

  if (STEPS & 1) {
  // Step 1: array results interleaved with bank move-ins, nothing waited for
  for (int k = 0; k < ROUNDS; k++) {
    gemmini_mvin(B2_in, A_sp + 512 + 128 * k);                   // bank move-in, other rows of bank 0
    gemmini_preload_zeros(ACC | (k ? ACCUMULATE : 0) | 0);
    gemmini_compute_preloaded(A_sp, B_sp);
    gemmini_mvin(A_in, B_sp + 512 + 128 * k);                    // bank move-in, other rows of bank 1
    gemmini_preload_zeros(ACC | (k ? ACCUMULATE : 0) | DIM);
    gemmini_compute_preloaded(A_sp, B2_sp);
  }
  gemmini_mvout(out[0], ACC | FULL | 0);
  gemmini_mvout(out[1], ACC | FULL | DIM);
  gemmini_fence();
  printf("STEP 1 M0 hash %08x  M1 hash %08x  M0[0][0] %04x\n", hash(out[0]), hash(out[1]), out[0][0][0]);

  }
  if (STEPS & 2) {
  // Step 2: region 2 := D through execute (D = the B2 matrix, already in bank 2)
  gemmini_preload(B2_sp, ACC | (2 * DIM));
  gemmini_compute_preloaded(GARBAGE_ADDR, GARBAGE_ADDR);
  gemmini_mvout(out[2], ACC | FULL | (2 * DIM));
  gemmini_fence();
  d = 0;
  for (int i = 0; i < DIM; i++) for (int j = 0; j < DIM; j++) d += out[2][i][j] != fp16_of_int(B2_in[i][j]);
  printf("STEP 2 matrix into the accumulator through execute: %d of %d differ, hash %08x\n", d, DIM * DIM, hash(out[2]));

  }
  if (STEPS & 4) {
  // Step 3: bias. Region 2 holds D: accumulate A.B onto it. Region 0 := A.B, then accumulate D onto it.
  gemmini_preload_zeros(ACC | ACCUMULATE | (2 * DIM));
  gemmini_compute_preloaded(A_sp, B_sp);
  gemmini_preload_zeros(ACC | 0);
  gemmini_compute_preloaded(A_sp, B_sp);
  gemmini_preload(B2_sp, ACC | ACCUMULATE | 0);
  gemmini_compute_preloaded(GARBAGE_ADDR, GARBAGE_ADDR);
  gemmini_mvout(out[2], ACC | FULL | (2 * DIM));
  gemmini_mvout(out[0], ACC | FULL | 0);
  gemmini_fence();
  d = 0; n = 0; dx = 0;
  for (int i = 0; i < DIM; i++) for (int j = 0; j < DIM; j++) {
    d += out[2][i][j] != out[0][i][j];
    int ok, c = int_of_fp16(C1_gold[i][j], &ok), s = c + B2_in[i][j];
    if (ok && s >= -2048 && s <= 2048 && s != 0) { n++; dx += out[2][i][j] != fp16_of_int(s); }
  }
  printf("STEP 3 bias then product against product then bias: %d of %d differ; against the exact sum: %d of %d differ, hash %08x\n",
         d, DIM * DIM, dx, n, hash(out[2]));

  }
  if (STEPS & 8) {
  // Step 4: loads into the accumulator are completed without running (region 2 as the last move-out left it in out[2])
  for (int i = 0; i < DIM; i++) for (int j = 0; j < DIM; j++) keep[i][j] = out[2][i][j];
  gemmini_extended_mvin2(C1_gold, ACC | (2 * DIM), DIM, DIM);                 // plain
  gemmini_extended_mvin2(C2_gold, ACC | ACCUMULATE | (2 * DIM), DIM, DIM);    // accumulating
  gemmini_extended_mvin2(NULL, ACC | (2 * DIM), DIM, DIM);                    // zero fill
  gemmini_mvin(B2_in, A_sp + 1024);                                          // a bank move-in behind them still runs
  gemmini_preload_zeros(ACC | DIM);
  gemmini_compute_preloaded(A_sp, B_sp);
  gemmini_mvout(out[2], ACC | FULL | (2 * DIM));
  gemmini_mvout(out[1], ACC | FULL | DIM);
  gemmini_fence();
  d = 0; dx = 0;
  for (int i = 0; i < DIM; i++) for (int j = 0; j < DIM; j++) { d += out[2][i][j] != keep[i][j]; dx += out[1][i][j] != C1_gold[i][j]; }
  printf("STEP 4 after three accumulator loads: region changed in %d of %d; the next product differs from C1 in %d of %d\n",
         d, DIM * DIM, dx, DIM * DIM);
  }
  printf("FULLCHIP ACCOWN DONE\n");
  return 0;
}
