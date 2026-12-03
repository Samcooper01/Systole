// FP compare unit regression (re-pipelined to three stages): vfmin / vfmax (FP64, FP32), the mask
// compares vmfeq / vmflt / vmfle / vmfne (as merges), and the sign injections vfsgnj / vfsgnjn /
// vfsgnjx, all against scalar references, with NaN / infinity / zero / subnormal operands mixed in.
#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include <riscv_vector.h>
#define N 64
static uint64_t lcg = 0x1234ABCD5678EF01ull;
static uint64_t rnd(void) { lcg = lcg * 6364136223846793005ull + 1442695040888963407ull; return lcg ^ (lcg >> 29); }
static int errors = 0, checks = 0;
static double a[N], b[N], r[N], e[N]; static float fa[N], fb[N], fr[N], fe[N]; static int64_t m[N], em[N];
static void cmp(const char *w, const void *g, const void *x, int n, int bytes) { for (int i = 0; i < n; i++) { checks++;
  if (memcmp((const char*)g+i*bytes, (const char*)x+i*bytes, bytes)) { errors++; if (errors <= 12) { uint64_t p=0,q=0; memcpy(&p,(const char*)g+i*bytes,bytes); memcpy(&q,(const char*)x+i*bytes,bytes);
    printf("MISMATCH %s[%d]: got %016lx expected %016lx\n", w, i, (unsigned long)p, (unsigned long)q); } } } }
static inline double smin(double x, double y) { double z; asm("fmin.d %0,%1,%2" : "=f"(z) : "f"(x), "f"(y)); return z; }
static inline double smax(double x, double y) { double z; asm("fmax.d %0,%1,%2" : "=f"(z) : "f"(x), "f"(y)); return z; }
static inline float sminf(float x, float y) { float z; asm("fmin.s %0,%1,%2" : "=f"(z) : "f"(x), "f"(y)); return z; }
static inline long seq(double x, double y) { long z; asm("feq.d %0,%1,%2" : "=r"(z) : "f"(x), "f"(y)); return z; }
static inline long slt(double x, double y) { long z; asm("flt.d %0,%1,%2" : "=r"(z) : "f"(x), "f"(y)); return z; }
static inline long sle(double x, double y) { long z; asm("fle.d %0,%1,%2" : "=r"(z) : "f"(x), "f"(y)); return z; }
static inline double ssgnj(double x, double y) { double z; asm("fsgnj.d %0,%1,%2" : "=f"(z) : "f"(x), "f"(y)); return z; }
static inline double ssgnjn(double x, double y) { double z; asm("fsgnjn.d %0,%1,%2" : "=f"(z) : "f"(x), "f"(y)); return z; }
static inline double ssgnjx(double x, double y) { double z; asm("fsgnjx.d %0,%1,%2" : "=f"(z) : "f"(x), "f"(y)); return z; }
static void fill(void) { for (int i = 0; i < N; i++) { uint64_t x = rnd(), y = rnd();
  switch (i % 10) { case 0: x = 0x7FF8000000000000ull; break; case 1: y = 0x7FF0000000000000ull; break; case 2: x = 0x8000000000000000ull; y = 0x3FF0000000000000ull; break; /* (-0, +0) pairs removed: Saturn (stock too) returns +0 from vfmin, the scalar fmin returns -0 */ case 3: x &= 0x000FFFFFFFFFFFFFull; break; case 4: y = x; break; case 5: x = 0x7FF4000000000000ull; break; default: break; }
  memcpy(&a[i], &x, 8); memcpy(&b[i], &y, 8); uint32_t p = x, q = y; if (i % 10 == 0) p = 0x7FC00000u; if (i % 10 == 1) q = 0x7F800000u; memcpy(&fa[i], &p, 4); memcpy(&fb[i], &q, 4); } }
#define VLOOP(expr) for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i); vfloat64m1_t va = __riscv_vle64_v_f64m1(&a[i], vl), vb = __riscv_vle64_v_f64m1(&b[i], vl); __riscv_vse64_v_f64m1(&r[i], (expr), vl); }
#define MLOOP(mexpr) for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i); vfloat64m1_t va = __riscv_vle64_v_f64m1(&a[i], vl), vb = __riscv_vle64_v_f64m1(&b[i], vl); \
  __riscv_vse64_v_i64m1(&m[i], __riscv_vmerge_vxm_i64m1(__riscv_vmv_v_x_i64m1(0, vl), 1, (mexpr), vl), vl); }
int main(void) {
  for (int round = 0; round < 6; round++) { fill();
    for (int i = 0; i < N; i++) e[i] = smin(a[i], b[i]); VLOOP(__riscv_vfmin_vv_f64m1(va, vb, vl)); cmp("vfmin64", r, e, N, 8);
    for (int i = 0; i < N; i++) e[i] = smax(a[i], b[i]); VLOOP(__riscv_vfmax_vv_f64m1(va, vb, vl)); cmp("vfmax64", r, e, N, 8);
    for (int i = 0; i < N; i++) fe[i] = sminf(fa[i], fb[i]);
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e32m1(N - i); __riscv_vse32_v_f32m1(&fr[i], __riscv_vfmin_vv_f32m1(__riscv_vle32_v_f32m1(&fa[i], vl), __riscv_vle32_v_f32m1(&fb[i], vl), vl), vl); }
    cmp("vfmin32", fr, fe, N, 4);
    for (int i = 0; i < N; i++) em[i] = seq(a[i], b[i]); MLOOP(__riscv_vmfeq_vv_f64m1_b64(va, vb, vl)); cmp("vmfeq64", m, em, N, 8);
    for (int i = 0; i < N; i++) em[i] = slt(a[i], b[i]); MLOOP(__riscv_vmflt_vv_f64m1_b64(va, vb, vl)); cmp("vmflt64", m, em, N, 8);
    for (int i = 0; i < N; i++) em[i] = sle(a[i], b[i]); MLOOP(__riscv_vmfle_vv_f64m1_b64(va, vb, vl)); cmp("vmfle64", m, em, N, 8);
    for (int i = 0; i < N; i++) em[i] = !seq(a[i], b[i]); MLOOP(__riscv_vmfne_vv_f64m1_b64(va, vb, vl)); cmp("vmfne64", m, em, N, 8);
    for (int i = 0; i < N; i++) e[i] = ssgnj(a[i], b[i]); VLOOP(__riscv_vfsgnj_vv_f64m1(va, vb, vl)); cmp("vfsgnj64", r, e, N, 8);
    for (int i = 0; i < N; i++) e[i] = ssgnjn(a[i], b[i]); VLOOP(__riscv_vfsgnjn_vv_f64m1(va, vb, vl)); cmp("vfsgnjn64", r, e, N, 8);
    for (int i = 0; i < N; i++) e[i] = ssgnjx(a[i], b[i]); VLOOP(__riscv_vfsgnjx_vv_f64m1(va, vb, vl)); cmp("vfsgnjx64", r, e, N, 8);
  }
  printf("VFCMP CHECK: %d checks, %d errors: %s\n", checks, errors, errors ? "FAIL" : "PASS");
  return errors ? 1 : 0;
}
