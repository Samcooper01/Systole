// Full-chip memory test (2026-11-15, patch 0030 + two clocks): byte, halfword, word and doubleword stores into the
// on-chip scratchpad RAM (random-access memory, 64 KiB at 0x08000000, mem_1_ext) and enough DRAM (dynamic RAM)
// lines mapping to the same L2 (level 2 cache) set to force multi-way L2 directory writes (cc_dir_ext, whole-row
// read-modify-write after patch 0030), L2 evictions and dirty writebacks into the scratchpad RAM, then refills.
// L2: 512 KiB, 8 ways, 64-byte lines, 1024 sets: lines 64 KiB apart share a set. Every value is checked against a
// closed-form expectation (no shadow copy).
#include <stdint.h>
#include <stdio.h>

#define SPAD   0x08000000UL
#define DRAMX  0x88000000UL   /* conflict lines, far above the program */
#define SET_STRIDE 0x10000UL  /* 64 KiB: same L2 set */
#define NLINES 16             /* scratchpad lines under test, each in its own L2 set */
#define NCONF  64             /* conflicting lines per set: P(a line survives random replacement) ~ (7/8)^64 */

static inline uint8_t pat(int j, int b, int round) { return (uint8_t)(j * 37 + b * 11 + round * 101 + 5); }
static inline uint64_t cpat(int j, int k) { return 0x9E3779B97F4A7C15ULL * (uint64_t)(j * 131 + k + 1); }

int main() {
  int bad = 0;
  printf("MEMTEST START\n");
  for (int round = 0; round < 2; round++) {
    // 1. sub-word stores into the scratchpad RAM lines (L1 data cache then L2 hold them dirty)
    for (int j = 0; j < NLINES; j++) {
      volatile uint8_t *ln = (volatile uint8_t *)(SPAD + j * (0x1000UL + 0x40UL));
      for (int b = 0; b < 64; b++) {
        uint8_t v = pat(j, b, round);
        switch ((b + round) & 3) {
          case 0: ln[b] = v; break;                                   // byte store
          case 1: ln[b] = v; break;
          case 2: if ((b & 1) == 0) { *(volatile uint16_t *)(ln + b) = (uint16_t)(v | (pat(j, b + 1, round) << 8)); b++; }
                  else ln[b] = v; break;                              // halfword store
          case 3: ln[b] = v; break;
        }
      }
    }
    // 2. evict them: NCONF dirty DRAM lines in each of the same L2 sets (and the same L1 sets)
    for (int j = 0; j < NLINES; j++) {
      uintptr_t off = (SPAD + j * (0x1000UL + 0x40UL)) & (SET_STRIDE - 1);
      for (int k = 0; k < NCONF; k++)
        *(volatile uint64_t *)(DRAMX + (uintptr_t)k * SET_STRIDE + off + 8 * (k & 7)) = cpat(j, k) ^ round;
    }
    // 3. read everything back (the scratchpad lines refill from the RAM through the L2)
    for (int j = 0; j < NLINES; j++) {
      volatile uint8_t *ln = (volatile uint8_t *)(SPAD + j * (0x1000UL + 0x40UL));
      for (int b = 0; b < 64; b++)
        if (ln[b] != pat(j, b, round)) { if (bad < 10) printf("spad r%d line %d byte %d: 0x%02x expected 0x%02x\n", round, j, b, ln[b], pat(j, b, round)); bad++; }
      uintptr_t off = (SPAD + j * (0x1000UL + 0x40UL)) & (SET_STRIDE - 1);
      for (int k = 0; k < NCONF; k++) {
        uint64_t got = *(volatile uint64_t *)(DRAMX + (uintptr_t)k * SET_STRIDE + off + 8 * (k & 7));
        if (got != (cpat(j, k) ^ round)) { if (bad < 10) printf("dram r%d set %d line %d wrong\n", round, j, k); bad++; }
      }
    }
    // 4. a doubleword and a word store into lines that were just refilled, then evict and check once more
    for (int j = 0; j < NLINES; j++) {
      volatile uint8_t *ln = (volatile uint8_t *)(SPAD + j * (0x1000UL + 0x40UL));
      *(volatile uint64_t *)(ln + 8) = 0x0123456789ABCDEFULL + j;
      *(volatile uint32_t *)(ln + 20) = 0xCAFE0000u + j;
    }
    for (int j = 0; j < NLINES; j++) {
      uintptr_t off = (SPAD + j * (0x1000UL + 0x40UL)) & (SET_STRIDE - 1);
      for (int k = 0; k < NCONF; k++) (void)*(volatile uint64_t *)(DRAMX + (uintptr_t)k * SET_STRIDE + off + 8 * (k & 7));
    }
    for (int j = 0; j < NLINES; j++) {
      volatile uint8_t *ln = (volatile uint8_t *)(SPAD + j * (0x1000UL + 0x40UL));
      if (*(volatile uint64_t *)(ln + 8) != 0x0123456789ABCDEFULL + j) { if (bad < 10) printf("dword r%d line %d wrong\n", round, j); bad++; }
      if (*(volatile uint32_t *)(ln + 20) != 0xCAFE0000u + j) { if (bad < 10) printf("word r%d line %d wrong\n", round, j); bad++; }
      for (int b = 0; b < 64; b++) {
        if ((b >= 8 && b < 16) || (b >= 20 && b < 24)) continue;
        if (ln[b] != pat(j, b, round)) { if (bad < 10) printf("spad2 r%d line %d byte %d wrong\n", round, j, b); bad++; }
      }
    }
    printf("round %d done, %d failures so far\n", round, bad);
  }
  printf("MEMTEST %s (%d failures; %d scratchpad lines x 2 rounds, %d conflict lines per set)\n", bad ? "FAIL" : "PASS", bad, NLINES, NCONF);
  return bad ? 1 : 0;
}
