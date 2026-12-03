// Saturn shares Rocket's scalar FPU for vector floating-point multiply-add. This program runs the
// vector FMA family (FP64, FP32, FP16) through Saturn and checks every element bit-for-bit against
// the scalar fmadd of the same operands, including dependent accumulation chains and scalar FMAs
// interleaved with the vector ones (both compete for the same shared pipe).
#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include <riscv_vector.h>

#define N 64
static uint64_t lcg = 0x9E3779B97F4A7C15ull;
static uint64_t rnd(void) { lcg = lcg * 6364136223846793005ull + 1442695040888963407ull; return lcg >> 8; }

// operand bit patterns: mostly finite, with zeros, infinities, NaNs and subnormals mixed in
static uint64_t pat64(void) { uint64_t r = rnd(); switch (rnd() % 12) {
  case 0: return r & 0x800FFFFFFFFFFFFFull;                  // zero or subnormal
  case 1: return (r & 0x8000000000000000ull) | 0x7FF0000000000000ull; // infinity
  case 2: return r | 0x7FF0000000000000ull;                  // NaN
  default: return r; } }
static uint32_t pat32(void) { uint32_t r = rnd(); switch (rnd() % 12) {
  case 0: return r & 0x807FFFFFu; case 1: return (r & 0x80000000u) | 0x7F800000u; case 2: return r | 0x7F800000u;
  default: return r; } }
static uint16_t pat16(void) { uint16_t r = rnd(); switch (rnd() % 12) {
  case 0: return r & 0x83FFu; case 1: return (r & 0x8000u) | 0x7C00u; case 2: return r | 0x7C00u;
  default: return r; } }

static double  a64[N], b64[N], c64[N], r64[N], e64[N];
static float   a32[N], b32[N], c32[N], r32[N], e32[N];
static _Float16 a16[N], b16[N], c16[N], r16[N], e16[N];
static int errors = 0, checks = 0;

static inline double   sfma64(double a, double b, double c)     { double r;   asm("fmadd.d %0,%1,%2,%3" : "=f"(r) : "f"(a), "f"(b), "f"(c)); return r; }
static inline float    sfma32(float a, float b, float c)        { float r;    asm("fmadd.s %0,%1,%2,%3" : "=f"(r) : "f"(a), "f"(b), "f"(c)); return r; }
static inline _Float16 sfma16(_Float16 a, _Float16 b, _Float16 c) { _Float16 r; asm("fmadd.h %0,%1,%2,%3" : "=f"(r) : "f"(a), "f"(b), "f"(c)); return r; }

static void cmp(const char *what, const void *got, const void *exp, int bytes) {
  for (int i = 0; i < N; i++) { checks++;
    if (memcmp((const char*)got + i*bytes, (const char*)exp + i*bytes, bytes)) { errors++;
      if (errors <= 24) { uint64_t g = 0, e = 0; memcpy(&g, (const char*)got + i*bytes, bytes); memcpy(&e, (const char*)exp + i*bytes, bytes);
        printf("MISMATCH %s[%d]: got %016lx expected %016lx\n", what, i, (unsigned long)g, (unsigned long)e);
        if (bytes == 8) { unsigned long x, y, z; memcpy(&x, &a64[i], 8); memcpy(&y, &b64[i], 8); memcpy(&z, &c64[i], 8);
          printf("   a=%016lx b=%016lx c=%016lx\n", x, y, z); } } } }
}

static void fill(void) {
  for (int i = 0; i < N; i++) { uint64_t x; uint32_t y; uint16_t z;
    x = pat64(); memcpy(&a64[i], &x, 8); x = pat64(); memcpy(&b64[i], &x, 8); x = pat64(); memcpy(&c64[i], &x, 8);
    y = pat32(); memcpy(&a32[i], &y, 4); y = pat32(); memcpy(&b32[i], &y, 4); y = pat32(); memcpy(&c32[i], &y, 4);
    z = pat16(); memcpy(&a16[i], &z, 2); z = pat16(); memcpy(&b16[i], &z, 2); z = pat16(); memcpy(&c16[i], &z, 2); }
}

// one round: vfmacc (c + a*b) on all three widths, then a 16-deep dependent accumulation chain with
// scalar FMAs interleaved, then vfmadd (a*c + b) and vfmul/vfadd (the same shared pipe, op codes differ)
static void round_(int r) {
  fill();
  for (int i = 0; i < N; i++) { e64[i] = sfma64(a64[i], b64[i], c64[i]); e32[i] = sfma32(a32[i], b32[i], c32[i]); e16[i] = sfma16(a16[i], b16[i], c16[i]); }
  for (size_t i = 0, vl; i < N; i += vl) {
    vl = __riscv_vsetvl_e64m1(N - i);
    vfloat64m1_t v = __riscv_vfmacc_vv_f64m1(__riscv_vle64_v_f64m1(&c64[i], vl), __riscv_vle64_v_f64m1(&a64[i], vl), __riscv_vle64_v_f64m1(&b64[i], vl), vl);
    __riscv_vse64_v_f64m1(&r64[i], v, vl); }
  for (size_t i = 0, vl; i < N; i += vl) {
    vl = __riscv_vsetvl_e32m1(N - i);
    vfloat32m1_t v = __riscv_vfmacc_vv_f32m1(__riscv_vle32_v_f32m1(&c32[i], vl), __riscv_vle32_v_f32m1(&a32[i], vl), __riscv_vle32_v_f32m1(&b32[i], vl), vl);
    __riscv_vse32_v_f32m1(&r32[i], v, vl); }
  cmp("vfmacc64", r64, e64, 8); cmp("vfmacc32", r32, e32, 4);

  // dependent chains, 16 deep, operands rescaled into [0.5, 2) so nothing overflows or underflows.
  // Four variants separate two effects: the vfmadd form (vd is a multiplicand) vs the vfmacc form
  // (vd is the addend), each with and without scalar FMAs interleaved with the in-flight vector ops.
  for (int i = 0; i < N; i++) { a64[i] = 0.5 + (rnd() % 1000) / 1000.0; b64[i] = 0.5 + (rnd() % 1000) / 1000.0; c64[i] = 0.5 + (rnd() % 1000) / 1000.0; }
  for (int v = 0; v < 4; v++) {
    int madd = (v & 1) == 0, inter = v >= 2; double sacc = 1.0, vsacc = 1.0;
    for (int i = 0; i < N; i++) e64[i] = c64[i];
    for (int k = 0; k < 16; k++) for (int i = 0; i < N; i++) {
      e64[i] = madd ? sfma64(e64[i], a64[i], b64[i]) : sfma64(a64[i], b64[i], e64[i]);
      if (inter) sacc = sfma64(sacc, 0.999, 0.001); }
    // The chain is inline assembly: GCC 13.2 compiled the intrinsic form of this loop with the
    // vsetvli write-back dropped (it took vl to be the requested count), so only the first chunk
    // was ever stored and the loads ran under the previous element width.
    for (size_t i = 0, vl; i < N; i += vl) {
      double s999 = 0.999, s001 = 0.001;
      if (madd && !inter) asm volatile(
        "vsetvli %0, %1, e64, m1, ta, ma\n\tvle64.v v24, (%2)\n\tvle64.v v25, (%3)\n\tvle64.v v26, (%4)\n\t"
        "li t0, 16\n1:\n\tvfmadd.vv v24, v25, v26\n\taddi t0, t0, -1\n\tbnez t0, 1b\n\tvse64.v v24, (%5)"
        : "=&r"(vl) : "r"(N - i), "r"(&c64[i]), "r"(&a64[i]), "r"(&b64[i]), "r"(&r64[i]) : "t0", "v24", "v25", "v26", "vl", "vtype", "memory");
      else if (!madd && !inter) asm volatile(
        "vsetvli %0, %1, e64, m1, ta, ma\n\tvle64.v v24, (%2)\n\tvle64.v v25, (%3)\n\tvle64.v v26, (%4)\n\t"
        "li t0, 16\n1:\n\tvfmacc.vv v24, v25, v26\n\taddi t0, t0, -1\n\tbnez t0, 1b\n\tvse64.v v24, (%5)"
        : "=&r"(vl) : "r"(N - i), "r"(&c64[i]), "r"(&a64[i]), "r"(&b64[i]), "r"(&r64[i]) : "t0", "v24", "v25", "v26", "vl", "vtype", "memory");
      else if (madd) asm volatile(   /* one scalar fmadd per element per vector op, in flight together */
        "vsetvli %0, %2, e64, m1, ta, ma\n\tvle64.v v24, (%3)\n\tvle64.v v25, (%4)\n\tvle64.v v26, (%5)\n\t"
        "li t0, 16\n1:\n\tvfmadd.vv v24, v25, v26\n\tmv t1, %0\n2:\n\tfmadd.d %1, %1, %7, %8\n\taddi t1, t1, -1\n\tbnez t1, 2b\n\t"
        "addi t0, t0, -1\n\tbnez t0, 1b\n\tvse64.v v24, (%6)"
        : "=&r"(vl), "+f"(vsacc) : "r"(N - i), "r"(&c64[i]), "r"(&a64[i]), "r"(&b64[i]), "r"(&r64[i]), "f"(s999), "f"(s001) : "t0", "t1", "v24", "v25", "v26", "vl", "vtype", "memory");
      else asm volatile(
        "vsetvli %0, %2, e64, m1, ta, ma\n\tvle64.v v24, (%3)\n\tvle64.v v25, (%4)\n\tvle64.v v26, (%5)\n\t"
        "li t0, 16\n1:\n\tvfmacc.vv v24, v25, v26\n\tmv t1, %0\n2:\n\tfmadd.d %1, %1, %7, %8\n\taddi t1, t1, -1\n\tbnez t1, 2b\n\t"
        "addi t0, t0, -1\n\tbnez t0, 1b\n\tvse64.v v24, (%6)"
        : "=&r"(vl), "+f"(vsacc) : "r"(N - i), "r"(&c64[i]), "r"(&a64[i]), "r"(&b64[i]), "r"(&r64[i]), "f"(s999), "f"(s001) : "t0", "t1", "v24", "v25", "v26", "vl", "vtype", "memory");
    }
    cmp(madd ? (inter ? "chain vfmadd+scalar" : "chain vfmadd") : (inter ? "chain vfmacc+scalar" : "chain vfmacc"), r64, e64, 8);
    checks++; if (memcmp(&sacc, &vsacc, 8)) { errors++; printf("MISMATCH scalar chain (variant %d)\n", v); }
  }

  // vfmul and vfadd through the same pipe
  for (int i = 0; i < N; i++) { e32[i] = a32[i] * b32[i]; e64[i] = a64[i] + b64[i]; }
  for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e32m1(N - i);
    __riscv_vse32_v_f32m1(&r32[i], __riscv_vfmul_vv_f32m1(__riscv_vle32_v_f32m1(&a32[i], vl), __riscv_vle32_v_f32m1(&b32[i], vl), vl), vl); }
  for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i);
    __riscv_vse64_v_f64m1(&r64[i], __riscv_vfadd_vv_f64m1(__riscv_vle64_v_f64m1(&a64[i], vl), __riscv_vle64_v_f64m1(&b64[i], vl), vl), vl); }
  cmp("vfmul32", r32, e32, 4); cmp("vfadd64", r64, e64, 8);

  // FP16 vector FMA in inline assembly (this GCC has no half-precision vector intrinsics). It runs LAST:
  // the asm rewrites vl/vtype behind the compiler's back, and an earlier version placed before the
  // intrinsic loops made the compiler skip a vsetvli, so the e64 chain ran with an e16 configuration.
  for (size_t i = 0, vl; i < N; i += vl) {
    asm volatile("vsetvli %0, %1, e16, m1, ta, ma\n\t"
                 "vle16.v v1, (%2)\n\tvle16.v v2, (%3)\n\tvle16.v v3, (%4)\n\t"
                 "vfmacc.vv v3, v1, v2\n\tvse16.v v3, (%5)"
                 : "=&r"(vl) : "r"(N - i), "r"(&a16[i]), "r"(&b16[i]), "r"(&c16[i]), "r"(&r16[i]) : "v1", "v2", "v3", "vl", "vtype", "memory"); }
  cmp("vfmacc16", r16, e16, 2);
  (void)r;
}

int main(void) {
  for (int r = 0; r < 8; r++) round_(r);
  printf("VFMA CHECK: %d checks, %d errors: %s\n", checks, errors, errors ? "FAIL" : "PASS");
  return errors ? 1 : 0;
}
