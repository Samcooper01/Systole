// Systole patch 0011 check: the accumulator's read-modify-write ADD path, and nothing else.
// For each matrix: move In0 into the accumulator (plain write), move In1 into the same rows with
// the ACCUMULATE bit set (acc = acc + In1 through AccPipe), move the rows out at full width and
// print them in hex. No reference is computed here: the same program runs on the stock model and
// on the pipelined-adder model and the two outputs must be identical bit for bit.
#include <stdint.h>
#include <stddef.h>
#include <assert.h>
#include <stdlib.h>
#include <stdio.h>
#ifndef BAREMETAL
#include <sys/mman.h>
#endif
#include "include/gemmini_testutils.h"

#define N 6

int main() {
#ifndef BAREMETAL
  if (mlockall(MCL_CURRENT | MCL_FUTURE) != 0) { perror("mlockall failed"); exit(1); }
#endif
  gemmini_flush(0);

  static acc_t In0[N][DIM][DIM] row_align_acc(1);
  static acc_t In1[N][DIM][DIM] row_align_acc(1);
  static acc_t Out[N][DIM][DIM] row_align_acc(1);

  // finite fp16 values with exponents in a band (no NaN, no inf, no denormals), both signs
  for (size_t n = 0; n < N; ++n)
    for (size_t i = 0; i < DIM; ++i)
      for (size_t j = 0; j < DIM; ++j) {
        uint16_t e0 = 8 + (rand() % 12), e1 = 8 + (rand() % 12);
        uint16_t m0 = rand() & 0x3FF, m1 = rand() & 0x3FF;
        uint16_t s0 = (rand() & 1) << 15, s1 = (rand() & 1) << 15;
        In0[n][i][j] = acc_t_bits_to_acc_t((uint64_t)(s0 | (e0 << 10) | m0));
        In1[n][i][j] = acc_t_bits_to_acc_t((uint64_t)(s1 | (e1 << 10) | m1));
        if (n == 0 && i == j) In1[n][i][j] = In0[n][i][j];                 // x + x
        if (n == 1 && i == j) In1[n][i][j] = acc_t_bits_to_acc_t((uint64_t)(acc_t_to_acc_t_bits(In0[n][i][j]) ^ 0x8000)); // x + (-x)
        // matrices 4 and 5 carry their own reference: 1.0 + 2.0 = 3.0 (0x4200), 1.5 + (-0.5) = 1.0 (0x3c00)
        if (n == 4) { In0[n][i][j] = acc_t_bits_to_acc_t(0x3c00); In1[n][i][j] = acc_t_bits_to_acc_t(0x4000); }
        if (n == 5) { In0[n][i][j] = acc_t_bits_to_acc_t(0x3e00); In1[n][i][j] = acc_t_bits_to_acc_t(0xb800); }
      }

  const uint32_t acc_write = 5 << (ADDR_LEN - 3);   // accumulator, full width
  const uint32_t acc_accum = 7 << (ADDR_LEN - 3);   // accumulator, full width, ACCUMULATE

  gemmini_config_ld(DIM * sizeof(acc_t));
  gemmini_config_ex(0, NO_ACTIVATION, 0);
  gemmini_config_st(DIM * sizeof(acc_t));

  for (size_t n = 0; n < N; ++n) {
    gemmini_mvin(In0[n], acc_write + n * DIM);
    gemmini_mvin(In1[n], acc_accum + n * DIM);
    gemmini_mvout(Out[n], acc_write + n * DIM);
  }
  gemmini_fence();

  for (size_t n = 0; n < N; ++n) {
    printf("ACC %u:", (unsigned)n);
    for (size_t i = 0; i < DIM; ++i)
      for (size_t j = 0; j < DIM; ++j)
        printf(" %04llx", (unsigned long long)acc_t_to_acc_t_bits(Out[n][i][j]));
    printf("\n");
  }
  int bad = 0;
  for (size_t i = 0; i < DIM; ++i)
    for (size_t j = 0; j < DIM; ++j) {
      if (acc_t_to_acc_t_bits(Out[4][i][j]) != 0x4200) bad++;
      if (acc_t_to_acc_t_bits(Out[5][i][j]) != 0x3c00) bad++;
    }
  printf("ACC CHECK DONE: %d matrices, reference matrices %s (%d bad words)\n", N, bad ? "FAIL" : "PASS", bad);
  exit(0);
}
