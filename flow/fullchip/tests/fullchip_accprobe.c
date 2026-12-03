// Full-chip Gemmini probe (2026-11-16): which accumulator-read form stalls the chip. fullchip_accread.c stalled
// (reservation station "pipeline stall") on the stock two-clock chip and on the patch 0032 chip alike. Each step is
// fenced and printed, so the last line printed names the last step that completed.
#include <stdint.h>
#include <stddef.h>
#include <stdio.h>
#include "include/gemmini_testutils.h"
#include "fullchip_matmul_data.h"

#define FP16_ONE 0x3C00

static uint16_t out[DIM][DIM] __attribute__((aligned(64)));

static uint32_t hash(void) {
  uint32_t h = 2166136261u;
  for (int i = 0; i < DIM; i++) for (int j = 0; j < DIM; j++) h = (h ^ out[i][j]) * 16777619u;
  return h;
}

int main() {
  const uint32_t A_sp = 0, B_sp = DIM, B2_sp = 2 * DIM;
  const uint32_t ACC = 1u << 31, FULL = 1u << 29;
  printf("ACCPROBE START\n");
  gemmini_flush(0);
  gemmini_extended_config_ld(DIM * sizeof(int8_t), FP16_ONE);
  gemmini_config_ex(OUTPUT_STATIONARY, NO_ACTIVATION, 0);
  gemmini_config_st(DIM * sizeof(uint16_t));
  gemmini_mvin(A_in, A_sp);
  gemmini_mvin(B_in, B_sp);
  gemmini_mvin(B2_in, B2_sp);
  gemmini_fence();
  printf("STEP 0 move-in done\n");

  gemmini_preload_zeros(ACC | 0);                 // scratchpad operands only
  gemmini_compute_preloaded(A_sp, B_sp);
  gemmini_fence();
  printf("STEP 1 compute from scratchpad done\n");

  gemmini_mvout(out, ACC | FULL | 0);
  gemmini_fence();
  printf("STEP 2 move-out of the accumulator done, hash %08x\n", hash());

  gemmini_preload_zeros(ACC | DIM);               // D garbage, C to region 1; A from the accumulator
  gemmini_compute_preloaded(ACC | 0, B2_sp);
  gemmini_fence();
  printf("STEP 3 compute with A from the accumulator done\n");

  gemmini_preload(ACC | 0, ACC | 2 * DIM);        // D from the accumulator
  gemmini_compute_preloaded(A_sp, B_sp);
  gemmini_fence();
  printf("STEP 4 compute with D from the accumulator done\n");

  gemmini_preload_zeros(ACC | 3 * DIM);           // B from the accumulator
  gemmini_compute_preloaded(A_sp, ACC | 0);
  gemmini_fence();
  printf("STEP 5 compute with B from the accumulator done\n");

  for (int k = 1; k < 4; k++) {
    gemmini_mvout(out, ACC | FULL | (k * DIM));
    gemmini_fence();
    printf("REGION %d hash %08x\n", k, hash());
  }
  printf("ACCPROBE DONE\n");
  return 0;
}
