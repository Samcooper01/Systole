// Systole patch 0012 check: the three floating-point SCALE paths, and nothing else.
//   A. move-in scaling of e4m3 data into the scratchpad (VectorScalarMultiplier, mvin_scale_args),
//   B. move-in scaling of fp16 data into the accumulator (the accumulator's own VectorScalarMultiplier),
//   C. accumulator read-out scaling to e4m3 (AccumulatorScale, acc_scale_args) on a small-width move-out.
// Every phase prints the moved-out words in hex. No reference is computed for the scaled values: the
// same program runs on the stock model and on the staged-scaler model and the two outputs must be
// identical bit for bit. Two sanity references are checked here: scale 1.0 reproduces the input, and
// scale 2.0 raises a normal value's exponent by one.
#include <stdint.h>
#include <stddef.h>
#include <assert.h>
#include <stdlib.h>
#include <stdio.h>
#ifndef BAREMETAL
#include <sys/mman.h>
#endif
#include "include/gemmini_testutils.h"

#define NS 4
static const uint16_t fp16_scales[NS] = {0x3c00, 0x4000, 0x3800, 0x3555};   // 1.0, 2.0, 0.5, ~0.3333
static const float    acc_scales[NS]  = {1.0f, 2.0f, 0.25f, 0.3f};

static uint8_t rand_e4m3(void) {            // finite, normal e4m3: exponent 3..12, both signs
  return (uint8_t)(((rand() & 1) << 7) | ((3 + rand() % 10) << 3) | (rand() & 7));
}
static uint16_t rand_fp16(void) {           // finite, normal fp16: exponent 8..19, both signs
  return (uint16_t)(((rand() & 1) << 15) | ((8 + rand() % 12) << 10) | (rand() & 0x3FF));
}

int main() {
#ifndef BAREMETAL
  if (mlockall(MCL_CURRENT | MCL_FUTURE) != 0) { perror("mlockall failed"); exit(1); }
#endif
  gemmini_flush(0);

  static elem_t InA[DIM][DIM] row_align(1);
  static elem_t OutA[NS][DIM][DIM] row_align(1);
  static acc_t  InB[DIM][DIM] row_align_acc(1);
  static acc_t  OutB[NS][DIM][DIM] row_align_acc(1);
  static acc_t  InC[DIM][DIM] row_align_acc(1);
  static elem_t OutC[NS][DIM][DIM] row_align(1);

  for (size_t i = 0; i < DIM; ++i)
    for (size_t j = 0; j < DIM; ++j) {
      InA[i][j] = elem_t_bits_to_elem_t((uint64_t)rand_e4m3());
      InB[i][j] = acc_t_bits_to_acc_t((uint64_t)rand_fp16());
      // values that fit e4m3 after scaling: fp16 exponent 12..17 (about 1/8 .. 8)
      InC[i][j] = acc_t_bits_to_acc_t((uint64_t)(((rand() & 1) << 15) | ((12 + rand() % 6) << 10) | (rand() & 0x3FF)));
    }

  const uint32_t acc_full  = 5 << (ADDR_LEN - 3);   // accumulator, full width
  const uint32_t acc_small = 4 << (ADDR_LEN - 3);   // accumulator, small (scaled) width
  int bad = 0;

  // A. scratchpad move-in scaling (e4m3 in, e4m3 out through the scratchpad)
  for (size_t s = 0; s < NS; ++s) {
    gemmini_extended_config_ld(DIM * sizeof(elem_t), scale_t_bits_to_scale_t(fp16_scales[s]));
    gemmini_config_st(DIM * sizeof(elem_t));
    gemmini_mvin(InA, s * DIM);
    gemmini_mvout(OutA[s], s * DIM);
  }
  gemmini_fence();
  for (size_t s = 0; s < NS; ++s) {
    printf("SPAD SCALE %04x:", fp16_scales[s]);
    for (size_t i = 0; i < DIM; ++i) for (size_t j = 0; j < DIM; ++j) printf(" %02llx", (unsigned long long)elem_t_to_elem_t_bits(OutA[s][i][j]));
    printf("\n");
  }
  for (size_t i = 0; i < DIM; ++i) for (size_t j = 0; j < DIM; ++j) {
    uint8_t in = elem_t_to_elem_t_bits(InA[i][j]);
    if (elem_t_to_elem_t_bits(OutA[0][i][j]) != in) bad++;                          // x 1.0
    if (elem_t_to_elem_t_bits(OutA[1][i][j]) != (uint8_t)(in + 0x08)) bad++;        // x 2.0: exponent + 1
  }

  // B. accumulator move-in scaling (fp16 in, fp16 out at full width; the read-out scaler is bypassed)
  for (size_t s = 0; s < NS; ++s) {
    gemmini_extended_config_ld(DIM * sizeof(acc_t), scale_t_bits_to_scale_t(fp16_scales[s]));
    gemmini_config_st(DIM * sizeof(acc_t));
    gemmini_mvin(InB, acc_full + s * DIM);
    gemmini_mvout(OutB[s], acc_full + s * DIM);
  }
  gemmini_fence();
  for (size_t s = 0; s < NS; ++s) {
    printf("ACC MVIN SCALE %04x:", fp16_scales[s]);
    for (size_t i = 0; i < DIM; ++i) for (size_t j = 0; j < DIM; ++j) printf(" %04llx", (unsigned long long)acc_t_to_acc_t_bits(OutB[s][i][j]));
    printf("\n");
  }
  for (size_t i = 0; i < DIM; ++i) for (size_t j = 0; j < DIM; ++j) {
    uint16_t in = acc_t_to_acc_t_bits(InB[i][j]);
    if (acc_t_to_acc_t_bits(OutB[0][i][j]) != in) bad++;                           // x 1.0
    if (acc_t_to_acc_t_bits(OutB[1][i][j]) != (uint16_t)(in + 0x0400)) bad++;      // x 2.0: exponent + 1
  }

  // C. accumulator read-out scaling (fp16 in at scale 1.0, e4m3 out at the small width)
  gemmini_extended_config_ld(DIM * sizeof(acc_t), scale_t_bits_to_scale_t(0x3c00));
  gemmini_mvin(InC, acc_full);
  for (size_t s = 0; s < NS; ++s) {
    gemmini_extended_config_st(DIM * sizeof(elem_t), NO_ACTIVATION, acc_scales[s]);
    gemmini_mvout(OutC[s], acc_small);
  }
  gemmini_fence();
  for (size_t s = 0; s < NS; ++s) {
    printf("ACC OUT SCALE %u:", (unsigned)s);
    for (size_t i = 0; i < DIM; ++i) for (size_t j = 0; j < DIM; ++j) printf(" %02llx", (unsigned long long)elem_t_to_elem_t_bits(OutC[s][i][j]));
    printf("\n");
  }
  // x 2.0 at the read-out: exponent + 1 relative to the x 1.0 read-out
  for (size_t i = 0; i < DIM; ++i) for (size_t j = 0; j < DIM; ++j)
    if (elem_t_to_elem_t_bits(OutC[1][i][j]) != (uint8_t)(elem_t_to_elem_t_bits(OutC[0][i][j]) + 0x08)) bad++;

  printf("SCALE CHECK DONE: %d scale factors x 3 paths, sanity references %s (%d bad words)\n", NS, bad ? "FAIL" : "PASS", bad);
  exit(0);
}
