// Full-chip Gemmini diagnostics (2026-11-15), run after fullchip_matmul returned +infinity everywhere.
//   1. accumulator round trip: FP16 values moved into the accumulator and back at full width (no array)
//   2. zero matmul: A = 0, B = 0, preload zero -> +0
//   3. identity matmul: A = I, B[k][j] = small integers -> C = B as FP16
#include <stdint.h>
#include <stddef.h>
#include <stdio.h>
#include "include/gemmini_testutils.h"

static uint16_t accin[DIM][DIM] __attribute__((aligned(64)));
static uint16_t out[DIM][DIM] __attribute__((aligned(64)));
static int8_t A[DIM][DIM] __attribute__((aligned(64)));
static int8_t B[DIM][DIM] __attribute__((aligned(64)));

static uint16_t i2h(int v) {        // small integers (|v| < 2048) to FP16 bits, exact
  if (v == 0) return 0;
  uint16_t s = v < 0 ? 0x8000 : 0; unsigned m = v < 0 ? -v : v; int e = 0;
  while ((m >> e) > 1) e++;
  return s | (uint16_t)((e + 15) << 10) | (uint16_t)(((m << 10) >> e) & 0x3ff);
}

static void show(const char *n, int rows) {
  for (int i = 0; i < rows; i++) printf("%s row %d: %04x %04x %04x %04x ... %04x\n", n, i, out[i][0], out[i][1], out[i][2], out[i][3], out[i][DIM-1]);
}

int main() {
  const uint32_t ACC = 1u << 31, FULL = 1u << 29;
  int bad;
  gemmini_flush(0);
  gemmini_config_ex(OUTPUT_STATIONARY, NO_ACTIVATION, 0);
  gemmini_config_st(DIM * sizeof(uint16_t));

  // 1. accumulator round trip
  for (int i = 0; i < DIM; i++) for (int j = 0; j < DIM; j++) accin[i][j] = i2h((i * 7 + j) % 200 - 100);
  gemmini_config_ld(DIM * sizeof(uint16_t));
  gemmini_mvin(accin, ACC | 256);
  gemmini_mvout(out, ACC | FULL | 256);
  gemmini_fence();
  bad = 0; for (int i = 0; i < DIM; i++) for (int j = 0; j < DIM; j++) bad += out[i][j] != accin[i][j];
  printf("DIAG 1 accumulator round trip: %d of %d differ\n", bad, DIM * DIM); show("acc", 2);

  // 2. zero matmul
  for (int i = 0; i < DIM; i++) for (int j = 0; j < DIM; j++) { A[i][j] = 0; B[i][j] = 0; }
  gemmini_config_ld(DIM * sizeof(int8_t));
  gemmini_mvin(A, 0); gemmini_mvin(B, DIM);
  gemmini_preload_zeros(ACC | 0);
  gemmini_compute_preloaded(0, DIM);
  gemmini_mvout(out, ACC | FULL | 0);
  gemmini_fence();
  bad = 0; for (int i = 0; i < DIM; i++) for (int j = 0; j < DIM; j++) bad += out[i][j] != 0;
  printf("DIAG 2 zero matmul: %d of %d nonzero\n", bad, DIM * DIM); show("zero", 2);

  // 3. identity matmul
  for (int i = 0; i < DIM; i++) for (int j = 0; j < DIM; j++) { A[i][j] = i == j; B[i][j] = (int8_t)((i + 2 * j) % 20); }
  gemmini_mvin(A, 0); gemmini_mvin(B, DIM);
  gemmini_preload_zeros(ACC | DIM);
  gemmini_compute_preloaded(0, DIM);
  gemmini_mvout(out, ACC | FULL | DIM);
  gemmini_fence();
  bad = 0; for (int i = 0; i < DIM; i++) for (int j = 0; j < DIM; j++) bad += out[i][j] != i2h(B[i][j]);
  printf("DIAG 3 identity matmul: %d of %d differ\n", bad, DIM * DIM); show("ident", 3);
  printf("DIAG expected ident row 0: %04x %04x %04x %04x ... %04x\n", i2h(B[0][0]), i2h(B[0][1]), i2h(B[0][2]), i2h(B[0][3]), i2h(B[0][DIM-1]));
  printf("DIAG DONE\n");
  return 0;
}
