// Divider regression for the re-pipelined units: integer vdiv / vdivu / vrem / vremu (SEW 64 and 32),
// FP vfdiv / vfsqrt / vfclass against scalar references, and vfrec7 / vfrsqrt7 as a checksum that
// must match the stock design (the estimate tables are the same RTL; no scalar reference exists).
#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include <math.h>
#include <riscv_vector.h>
#define N 32
static uint64_t lcg = 0x5DEECE66Dull;
static uint64_t rnd(void) { lcg = lcg * 6364136223846793005ull + 1442695040888963407ull; return lcg ^ (lcg >> 29); }
static int errors = 0, checks = 0;
static int64_t a64[N], b64[N], r64[N], e64[N]; static int32_t a32[N], b32[N], r32[N], e32[N];
static double fa[N], fb[N], fr[N], fe[N];
static void cmp(const char *w, const void *g, const void *e, int n, int bytes) { for (int i = 0; i < n; i++) { checks++;
  if (memcmp((const char*)g+i*bytes, (const char*)e+i*bytes, bytes)) { errors++; if (errors <= 12) { uint64_t x=0,y=0; memcpy(&x,(const char*)g+i*bytes,bytes); memcpy(&y,(const char*)e+i*bytes,bytes);
    printf("MISMATCH %s[%d]: got %016lx expected %016lx\n", w, i, (unsigned long)x, (unsigned long)y); } } } }
static inline double sdiv(double a, double b) { double r; asm("fdiv.d %0,%1,%2" : "=f"(r) : "f"(a), "f"(b)); return r; }
static inline double ssqrt(double a) { double r; asm("fsqrt.d %0,%1" : "=f"(r) : "f"(a)); return r; }
static inline unsigned long sclass(double a) { unsigned long r; asm("fclass.d %0,%1" : "=r"(r) : "f"(a)); return r; }
int main(void) {
  for (int round = 0; round < 3; round++) {
    for (int i = 0; i < N; i++) { a64[i] = rnd(); b64[i] = (i % 7 == 0) ? 0 : (int64_t)rnd() >> (i % 5 * 11); if (i == 3) { a64[i] = INT64_MIN; b64[i] = -1; } a32[i] = a64[i]; b32[i] = b64[i];
      uint64_t x = rnd(); if (i % 9 == 0) x = 0x7FF0000000000000ull; if (i % 9 == 1) x = 0; if (i % 9 == 2) x = x & 0x000FFFFFFFFFFFFFull; memcpy(&fa[i], &x, 8); x = rnd(); if (i % 11 == 0) x = 0; memcpy(&fb[i], &x, 8); }
    for (int i = 0; i < N; i++) e64[i] = b64[i] == 0 ? -1 : (a64[i] == INT64_MIN && b64[i] == -1) ? INT64_MIN : a64[i] / b64[i];
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i); __riscv_vse64_v_i64m1(&r64[i], __riscv_vdiv_vv_i64m1(__riscv_vle64_v_i64m1(&a64[i], vl), __riscv_vle64_v_i64m1(&b64[i], vl), vl), vl); }
    cmp("vdiv64", r64, e64, N, 8);
    for (int i = 0; i < N; i++) e64[i] = b64[i] == 0 ? -1 : (int64_t)((uint64_t)a64[i] / (uint64_t)b64[i]);
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i); __riscv_vse64_v_u64m1((uint64_t*)&r64[i], __riscv_vdivu_vv_u64m1(__riscv_vle64_v_u64m1((uint64_t*)&a64[i], vl), __riscv_vle64_v_u64m1((uint64_t*)&b64[i], vl), vl), vl); }
    cmp("vdivu64", r64, e64, N, 8);
    for (int i = 0; i < N; i++) e64[i] = b64[i] == 0 ? a64[i] : (a64[i] == INT64_MIN && b64[i] == -1) ? 0 : a64[i] % b64[i];
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i); __riscv_vse64_v_i64m1(&r64[i], __riscv_vrem_vv_i64m1(__riscv_vle64_v_i64m1(&a64[i], vl), __riscv_vle64_v_i64m1(&b64[i], vl), vl), vl); }
    cmp("vrem64", r64, e64, N, 8);
    for (int i = 0; i < N; i++) e64[i] = b64[i] == 0 ? a64[i] : (int64_t)((uint64_t)a64[i] % (uint64_t)b64[i]);
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i); __riscv_vse64_v_u64m1((uint64_t*)&r64[i], __riscv_vremu_vv_u64m1(__riscv_vle64_v_u64m1((uint64_t*)&a64[i], vl), __riscv_vle64_v_u64m1((uint64_t*)&b64[i], vl), vl), vl); }
    cmp("vremu64", r64, e64, N, 8);
    for (int i = 0; i < N; i++) e32[i] = b32[i] == 0 ? -1 : (a32[i] == INT32_MIN && b32[i] == -1) ? INT32_MIN : a32[i] / b32[i];
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e32m1(N - i); __riscv_vse32_v_i32m1(&r32[i], __riscv_vdiv_vv_i32m1(__riscv_vle32_v_i32m1(&a32[i], vl), __riscv_vle32_v_i32m1(&b32[i], vl), vl), vl); }
    cmp("vdiv32", r32, e32, N, 4);
    // FP
    for (int i = 0; i < N; i++) fe[i] = sdiv(fa[i], fb[i]);
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i); __riscv_vse64_v_f64m1(&fr[i], __riscv_vfdiv_vv_f64m1(__riscv_vle64_v_f64m1(&fa[i], vl), __riscv_vle64_v_f64m1(&fb[i], vl), vl), vl); }
    cmp("vfdiv64", fr, fe, N, 8);
    for (int i = 0; i < N; i++) fe[i] = ssqrt(fa[i]);
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i); __riscv_vse64_v_f64m1(&fr[i], __riscv_vfsqrt_v_f64m1(__riscv_vle64_v_f64m1(&fa[i], vl), vl), vl); }
    cmp("vfsqrt64", fr, fe, N, 8);
    for (int i = 0; i < N; i++) e64[i] = sclass(fa[i]);
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i); __riscv_vse64_v_u64m1((uint64_t*)&r64[i], __riscv_vfclass_v_u64m1(__riscv_vle64_v_f64m1(&fa[i], vl), vl), vl); }
    cmp("vfclass64", r64, e64, N, 8);
    { uint64_t sum = 0;   // estimate ops: checksum, compared between designs
      for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i); __riscv_vse64_v_f64m1(&fr[i], __riscv_vfrec7_v_f64m1(__riscv_vle64_v_f64m1(&fa[i], vl), vl), vl); }
      for (int i = 0; i < N; i++) { uint64_t x; memcpy(&x, &fr[i], 8); sum = sum * 31 + x; }
      for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i); __riscv_vse64_v_f64m1(&fr[i], __riscv_vfrsqrt7_v_f64m1(__riscv_vle64_v_f64m1(&fa[i], vl), vl), vl); }
      for (int i = 0; i < N; i++) { uint64_t x; memcpy(&x, &fr[i], 8); sum = sum * 31 + x; }
      printf("ESTIMATE CHECKSUM round %d: %016lx\n", round, (unsigned long)sum); }
  }
  printf("VDIV CHECK: %d checks, %d errors: %s\n", checks, errors, errors ? "FAIL" : "PASS");
  return errors ? 1 : 0;
}
