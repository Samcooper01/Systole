// Full-chip Gemmini test (2026-11-17, patch 0033): the accumulator write port's owner. In the patched chip the port's
// valid is a mode ("execute owns the port"): results from the array are written while execute owns it, loads into the
// accumulator while it does not, and the Controller moves the mode only while both sides are idle. This program mixes
// the two kinds of accumulator writers so the mode has to move back and forth with work waiting on both sides:
//   region 0 (rows 0..127)    accumulates A.B   (array results)
//   region 1 (rows 128..255)  accumulates A.B2  (array results)
//   region 2 (rows 256..383)  loaded with, then accumulates, FP16 matrices straight from memory (move-ins)
// plus move-ins into the scratchpad banks, which may run under either owner. Different regions do not overlap, so the
// reservation station lets a load and an execute run together. The program prints hashes of the three regions; it
// must print the same words on the simulator without the mode (the SpadRd configuration) and on the patched one.
// The last accumulator row (511) is never touched: the patched chip reserves it (ACC_ROWS is 511 there).
#include <stdint.h>
#include <stddef.h>
#include <stdio.h>
#include "include/gemmini_testutils.h"
#include "fullchip_matmul_data.h"

#define FP16_ONE 0x3C00
#define ROUNDS 4

static uint16_t out[3][DIM][DIM] __attribute__((aligned(64)));

static uint32_t hash(uint16_t m[DIM][DIM]) {
  uint32_t h = 2166136261u;
  for (int i = 0; i < DIM; i++) for (int j = 0; j < DIM; j++) h = (h ^ m[i][j]) * 16777619u;
  return h;
}

int main() {
  const uint32_t BANK = BANK_ROWS;                 // rows per scratchpad bank
  const uint32_t A_sp = 0, B_sp = BANK, B2_sp = 2 * BANK;
  const uint32_t ACC = 1u << 31, ACCUMULATE = 1u << 30, FULL = 1u << 29;
  printf("FULLCHIP ACCMODE START\n");
  gemmini_flush(0);
  gemmini_extended3_config_ld(DIM * sizeof(int8_t), FP16_ONE, false, 0);    // load state 0: byte matrices (banks)
  gemmini_extended3_config_ld(DIM * sizeof(uint16_t), FP16_ONE, false, 1);  // load state 1: FP16 matrices (accumulator)
  gemmini_config_ex(OUTPUT_STATIONARY, NO_ACTIVATION, 0);
  gemmini_config_st(DIM * sizeof(uint16_t));
  gemmini_mvin(A_in, A_sp);
  gemmini_mvin(B_in, B_sp);
  gemmini_mvin(B2_in, B2_sp);
  gemmini_fence();

  // Step 1, one thing at a time: an FP16 matrix into the accumulator and back out
  gemmini_extended_mvin2(C1_gold, ACC | (2 * DIM), DIM, DIM);
  gemmini_mvout(out[2], ACC | FULL | (2 * DIM));
  gemmini_fence();
  int d = 0;
  for (int i = 0; i < DIM; i++) for (int j = 0; j < DIM; j++) d += out[2][i][j] != C1_gold[i][j];
  printf("STEP 1 load into the accumulator and back: %d of %d differ, hash %08x\n", d, DIM * DIM, hash(out[2]));

  // Step 2: array results and accumulator-destined loads interleaved, nothing waited for
  for (int k = 0; k < ROUNDS; k++) {
    gemmini_extended_mvin2(k % 2 ? C2_gold : C1_gold, ACC | (k ? ACCUMULATE : 0) | (2 * DIM), DIM, DIM);
    gemmini_mvin(B2_in, A_sp + 512 + 128 * k);                   // bank move-in, other rows of bank 0
    gemmini_preload_zeros(ACC | (k ? ACCUMULATE : 0) | 0);
    gemmini_compute_preloaded(A_sp, B_sp);
    gemmini_extended_mvin2(C2_gold, ACC | ACCUMULATE | (2 * DIM), DIM, DIM);
    gemmini_mvin(A_in, B_sp + 512 + 128 * k);                    // bank move-in, other rows of bank 1
    gemmini_preload_zeros(ACC | (k ? ACCUMULATE : 0) | DIM);
    gemmini_compute_preloaded(A_sp, B2_sp);
  }
  for (int r = 0; r < 3; r++) gemmini_mvout(out[r], ACC | FULL | (r * DIM));
  gemmini_fence();
  printf("M0 hash %08x  M1 hash %08x  M2 hash %08x  M0[0][0] %04x M2[127][127] %04x\n",
         hash(out[0]), hash(out[1]), hash(out[2]), out[0][0][0], out[2][127][127]);
  printf("FULLCHIP ACCMODE DONE\n");
  return 0;
}
