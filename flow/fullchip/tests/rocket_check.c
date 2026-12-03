// Full-chip plain Rocket program (2026-11-15): integer, multiply/divide and double-precision checks with known
// answers (no Gemmini, no vector). The fused multiply-add case needs a true FMA (patch 0008's pipelined FPU):
// (1 + 2^-30)(1 - 2^-30) - 1 = -2^-60 exactly, while a separate multiply and add gives 0.
#include <stdint.h>
#include <stdio.h>

#define EXPECTED_CRC 0xd9f6ab0bu
#define EXPECTED_MULHU 0x0121fa00ad77d742ULL

static uint8_t buf[4096];

static uint32_t crc32(const uint8_t *p, int n) {
  uint32_t c = 0xFFFFFFFFu;
  for (int i = 0; i < n; i++) {
    c ^= p[i];
    for (int k = 0; k < 8; k++) c = (c >> 1) ^ (0xEDB88320u & (0u - (c & 1u)));
  }
  return ~c;
}

static uint64_t dbits(double x) { union { double d; uint64_t u; } v; v.d = x; return v.u; }

int main() {
  int bad = 0;
  printf("ROCKET CHECK START\n");
  for (int i = 0; i < 4096; i++) buf[i] = (uint8_t)(i * 7 + (i >> 3));
  uint32_t crc = crc32(buf, 4096);
  if (crc != EXPECTED_CRC) { printf("crc32 0x%08x, expected 0x%08x\n", crc, EXPECTED_CRC); bad++; }

  volatile int64_t a = -123456789012345LL, b = 97531;
  if (a / b != -1265821010LL || a % b != -86035LL) { printf("div/rem wrong\n"); bad++; }
  volatile uint64_t x = 0xFEDCBA9876543210ULL, y = 0x0123456789ABCDEFULL;
  uint64_t hi; asm volatile("mulhu %0, %1, %2" : "=r"(hi) : "r"(x), "r"(y));
  if (hi != EXPECTED_MULHU) { printf("mulhu 0x%016llx\n", (unsigned long long)hi); bad++; }

  volatile double p = 1.0 + 0x1p-30, q = 1.0 - 0x1p-30, r = -1.0, f;
  asm volatile("fmadd.d %0, %1, %2, %3" : "=f"(f) : "f"(p), "f"(q), "f"(r));
  if (dbits(f) != dbits(-0x1p-60)) { printf("fmadd.d 0x%016llx\n", (unsigned long long)dbits(f)); bad++; }
  volatile double two = 2.0, three = 3.0, s, dv;
  asm volatile("fsqrt.d %0, %1" : "=f"(s) : "f"(two));
  asm volatile("fdiv.d %0, %1, %2" : "=f"(dv) : "f"((double)1.0), "f"(three));
  if (dbits(s) != 0x3FF6A09E667F3BCDULL) { printf("fsqrt.d 0x%016llx\n", (unsigned long long)dbits(s)); bad++; }
  if (dbits(dv) != 0x3FD5555555555555ULL) { printf("fdiv.d 0x%016llx\n", (unsigned long long)dbits(dv)); bad++; }

  printf("ROCKET CHECK %s (%d failures)\n", bad ? "FAIL" : "PASS", bad);
  return bad ? 1 : 0;
}
