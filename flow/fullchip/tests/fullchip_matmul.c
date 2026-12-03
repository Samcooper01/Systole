// Full-chip Gemmini test (2026-11-15): the hardened integer array behind the FP8/FP16 Gemmini.
// Software rules for this datapath (Sam approved 2026-11-15): input bytes avoid the 14 FP8 NaN codes (int8 121..127
// and -7..-1); preload zero. Data and expected FP16 results come from gen_matmul_ref.py (host reference model).
//   C1 = A.B            output-stationary, preload zero, overwrite accumulator rows 0..127
//   C2 = A.B + A.B2     the second product added by the accumulator's FP16 adder (rows 128..255)
// Both are read back at full accumulator width (FP16 bits) and compared bit for bit.
// Rule 3 (found 2026-11-15): this configuration's move-in scale type is FP16 carried as uint16_t (scale_t), and
// gemmini.h's MVIN_SCALE_IDENTITY (1.0) converts to the INTEGER 1, i.e. bit pattern 0x0001 = 2^-24: every input
// byte underflows (positive to +0, negative to -0 = 0x80 = int8 -128). Pass the FP16 bits of 1.0 instead.
#include <stdint.h>
#include <stddef.h>
#include <stdio.h>
#include "include/gemmini_testutils.h"
#include "fullchip_matmul_data.h"

#define FP16_ONE 0x3C00   // FP16 bit pattern of 1.0 (scale_t is uint16_t)

#if DIM != 128
#error "this test is written for the 128x128 array"
#endif

static uint16_t C1[DIM][DIM] __attribute__((aligned(64)));
static uint16_t C2[DIM][DIM] __attribute__((aligned(64)));

static int check(const char *name, uint16_t got[DIM][DIM], const uint16_t gold[DIM][DIM]) {
  int bad = 0;
  for (int i = 0; i < DIM; i++)
    for (int j = 0; j < DIM; j++)
      if (got[i][j] != gold[i][j]) {
        if (bad < 5) printf("%s[%d][%d] = 0x%04x, expected 0x%04x\n", name, i, j, got[i][j], gold[i][j]);
        bad++;
      }
  printf("%s: %d of %d FP16 results differ\n", name, bad, DIM * DIM);
  return bad;
}

int main() {
  const uint32_t A_sp = 0, B_sp = DIM, B2_sp = 2 * DIM;
  const uint32_t ACC = 1u << 31, ACCUMULATE = 1u << 30, FULL = 1u << 29;
  printf("FULLCHIP MATMUL START (acc_t is %d bytes)\n", (int)sizeof(acc_t));
  gemmini_flush(0);
  gemmini_extended_config_ld(DIM * sizeof(int8_t), FP16_ONE);   // move-in scale exactly 1.0 (rule 3)
  gemmini_config_ex(OUTPUT_STATIONARY, NO_ACTIVATION, 0);
  gemmini_config_st(DIM * sizeof(uint16_t));                // full-width accumulator rows: DIM FP16 values

  gemmini_mvin(A_in, A_sp);
  gemmini_mvin(B_in, B_sp);
  gemmini_mvin(B2_in, B2_sp);

  gemmini_preload_zeros(ACC | 0);                           // C1 = A.B
  gemmini_compute_preloaded(A_sp, B_sp);
  gemmini_preload_zeros(ACC | DIM);                         // C2 = A.B ...
  gemmini_compute_preloaded(A_sp, B_sp);
  gemmini_preload_zeros(ACC | ACCUMULATE | DIM);            // ... + A.B2, added in the accumulator
  gemmini_compute_preloaded(A_sp, B2_sp);

  gemmini_mvout(C1, ACC | FULL | 0);
  gemmini_mvout(C2, ACC | FULL | DIM);
  gemmini_fence();

  int bad = check("C1", C1, C1_gold) + check("C2", C2, C2_gold);
  printf("FULLCHIP MATMUL %s\n", bad ? "FAIL" : "PASS");
  return bad ? 1 : 0;
}
