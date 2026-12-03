// Full-chip Gemmini test (2026-11-16, patch 0032 revision 2): provoke refused execute reads. The frozen Scratchpad
// refuses an execute read of a bank while a write to that bank is in flight (rd_block), and move-in writes are such
// writes. Here eight computes read A (bank 0) and B (bank 1) while move-ins write OTHER rows of the same two banks
// (no address overlap, so the reservation station lets them run together). The patched chip's replay port prints
// "LateReadyReadPort rewind" for each refused read it resends. The program prints a hash of the results; it must
// print the same words on the stock two-clock simulator and on the patched one.
#include <stdint.h>
#include <stddef.h>
#include <stdio.h>
#include "include/gemmini_testutils.h"
#include "fullchip_matmul_data.h"

#define FP16_ONE 0x3C00
#define ROUNDS 8

static uint16_t out[2][DIM][DIM] __attribute__((aligned(64)));

static uint32_t hash(uint16_t m[DIM][DIM]) {
  uint32_t h = 2166136261u;
  for (int i = 0; i < DIM; i++) for (int j = 0; j < DIM; j++) h = (h ^ m[i][j]) * 16777619u;
  return h;
}

int main() {
  const uint32_t BANK = BANK_ROWS;                 // rows per scratchpad bank
  const uint32_t A_sp = 0, B_sp = BANK, B2_sp = 2 * BANK;
  const uint32_t ACC = 1u << 31, ACCUMULATE = 1u << 30, FULL = 1u << 29;
  printf("FULLCHIP REPLAY START (bank rows %d)\n", BANK_ROWS);
  gemmini_flush(0);
  gemmini_extended_config_ld(DIM * sizeof(int8_t), FP16_ONE);
  gemmini_config_ex(OUTPUT_STATIONARY, NO_ACTIVATION, 0);
  gemmini_config_st(DIM * sizeof(uint16_t));
  gemmini_mvin(A_in, A_sp);
  gemmini_mvin(B_in, B_sp);
  gemmini_mvin(B2_in, B2_sp);
  gemmini_fence();

  for (int k = 0; k < ROUNDS; k++) {
    // move-ins into other rows of banks 0 and 1, concurrent with the computes that read those banks
    gemmini_mvin(B2_in, A_sp + 512 + 128 * (k % 8));
    gemmini_mvin(A_in, B_sp + 512 + 128 * (k % 8));
    gemmini_preload_zeros(ACC | (k ? ACCUMULATE : 0) | 0);   // region 0 accumulates A.B eight times
    gemmini_compute_preloaded(A_sp, B_sp);
    gemmini_preload_zeros(ACC | (k ? ACCUMULATE : 0) | DIM); // region 1 accumulates A.B2 eight times
    gemmini_compute_preloaded(A_sp, B2_sp);
  }
  gemmini_mvout(out[0], ACC | FULL | 0);
  gemmini_mvout(out[1], ACC | FULL | DIM);
  gemmini_fence();
  printf("R0 hash %08x  R1 hash %08x  R0[0][0] %04x R1[127][127] %04x\n", hash(out[0]), hash(out[1]), out[0][0][0], out[1][127][127]);
  printf("FULLCHIP REPLAY DONE\n");
  return 0;
}
