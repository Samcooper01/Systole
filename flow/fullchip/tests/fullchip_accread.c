// Full-chip Gemmini test (2026-11-16, patch 0032): the execute controller reads the ACCUMULATOR into the array, the
// path the other full-chip tests never take (they read operands from the scratchpad banks only). Patch 0032 puts
// register queues on the accumulator's read request and response; this program drives them, interleaved with
// scratchpad bank reads, move-outs of the accumulator (the DMA read side of the same accumulator read port) and
// read-after-write dependences on accumulator rows just written by the array.
// There is no host reference: the program prints a hash of every result and must print the SAME words on the stock
// two-clock simulator (SystoleFP8SaturnMesh1L0TwoClockConfig) and on the patched one (...SpadRdConfig).
#include <stdint.h>
#include <stddef.h>
#include <stdio.h>
#include "include/gemmini_testutils.h"
#include "fullchip_matmul_data.h"

#define FP16_ONE 0x3C00   // FP16 bit pattern of 1.0 (scale_t is uint16_t; see fullchip_matmul.c rule 3)
#define NOUT 5

static uint16_t out[NOUT][DIM][DIM] __attribute__((aligned(64)));

static uint32_t fnv(const uint16_t m[DIM][DIM], int row) {
  uint32_t h = 2166136261u;
  for (int j = 0; j < DIM; j++) { h = (h ^ (m[row][j] & 0xff)) * 16777619u; h = (h ^ (m[row][j] >> 8)) * 16777619u; }
  return h;
}

int main() {
  const uint32_t A_sp = 0, B_sp = DIM, B2_sp = 2 * DIM;
  const uint32_t ACC = 1u << 31, ACCUMULATE = 1u << 30, FULL = 1u << 29;
  printf("FULLCHIP ACCREAD START\n");
  gemmini_flush(0);
  gemmini_extended_config_ld(DIM * sizeof(int8_t), FP16_ONE);
  gemmini_config_ex(OUTPUT_STATIONARY, NO_ACTIVATION, 0);
  gemmini_config_st(DIM * sizeof(uint16_t));

  gemmini_mvin(A_in, A_sp);
  gemmini_mvin(B_in, B_sp);
  gemmini_mvin(B2_in, B2_sp);

  // The accumulator has ACC_ROWS = 512 rows: four 128-row regions (0, 128, 256, 384). A first version used rows
  // 512 and 640 (out of range) and stalled on the stock chip too.
  // R0 = A.B (region 0), operands from the scratchpad
  gemmini_preload_zeros(ACC | 0);
  gemmini_compute_preloaded(A_sp, B_sp);
  // R1 = R0.B2 (region 1): A operand read from the accumulator rows the array has just written (read after write)
  gemmini_preload_zeros(ACC | DIM);
  gemmini_compute_preloaded(ACC | 0, B2_sp);
  // R2 = A.B with D preloaded from the accumulator (R1), into region 2
  gemmini_preload(ACC | DIM, ACC | 2 * DIM);
  gemmini_compute_preloaded(A_sp, B_sp);
  // move R0 out while the array keeps reading the accumulator (the port's DMA and execute reads compete)
  gemmini_mvout(out[0], ACC | FULL | 0);
  // R3 = R2.B, then accumulate R1.B2 into it (region 3): back-to-back accumulator reads, one into an accumulating write
  gemmini_preload_zeros(ACC | 3 * DIM);
  gemmini_compute_preloaded(ACC | 2 * DIM, B_sp);
  gemmini_preload_zeros(ACC | ACCUMULATE | 3 * DIM);
  gemmini_compute_preloaded(ACC | DIM, B2_sp);
  for (int k = 1; k < 4; k++) gemmini_mvout(out[k], ACC | FULL | (k * DIM));
  gemmini_fence();
  // R4 = R3.R2 + D from R1, into region 0: A, B and D all read from the accumulator
  gemmini_preload(ACC | DIM, ACC | 0);
  gemmini_compute_preloaded(ACC | 3 * DIM, ACC | 2 * DIM);
  gemmini_mvout(out[4], ACC | FULL | 0);
  gemmini_fence();

  for (int k = 0; k < NOUT; k++) {
    uint32_t all = 0;
    for (int i = 0; i < DIM; i++) all = all * 31u + fnv(out[k], i);
    printf("R%d hash %08x row0 %04x %04x %04x %04x row127 %04x %04x\n", k, all,
           out[k][0][0], out[k][0][1], out[k][0][2], out[k][0][127], out[k][127][0], out[k][127][127]);
  }
  printf("FULLCHIP ACCREAD DONE\n");
  return 0;
}
