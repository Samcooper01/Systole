// Saturn integer-pipe regression for batch 20 (every IntegerPipe op writes from its second stage):
// saturating add / subtract, averaging add / subtract under all four rounding modes, add / subtract
// with carry and the carry-out mask ops, compares into mask registers, min / max, merge, the
// sign / zero extension ops, widening add / subtract, and the min / max / sum reductions. Every
// result is compared bit-for-bit against a scalar reference; one load / op / store per loop.
#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include <riscv_vector.h>

#define N 64
static uint64_t lcg = 0x243F6A8885A308D3ull;
static uint64_t rnd(void) { lcg = lcg * 6364136223846793005ull + 1442695040888963407ull; return lcg ^ (lcg >> 29); }
static int errors = 0, checks = 0;
static int8_t   a8[N], b8[N], r8[N], e8[N];
static int16_t  a16[N], b16[N];
static int32_t  a32[N], b32[N], r32[N], e32[N];
static uint8_t  ma[N/8], mb[N/8], mr[N/8], me[N/8];

static void cmp(const char *what, const void *got, const void *exp, int bytes, int n) {
  for (int i = 0; i < n; i++) { checks++;
    if (memcmp((const char*)got + i*bytes, (const char*)exp + i*bytes, bytes)) { errors++;
      if (errors <= 16) { uint64_t g = 0, e = 0; memcpy(&g, (const char*)got + i*bytes, bytes); memcpy(&e, (const char*)exp + i*bytes, bytes);
        printf("MISMATCH %s[%d]: got %016lx expected %016lx\n", what, i, (unsigned long)g, (unsigned long)e); } } }
}
static void fill(void) {
  for (int i = 0; i < N; i++) { uint64_t x = rnd(), y = rnd();
    switch (i % 8) { case 0: x = 0x7F7FFFFF7FFF7F7Full; break; case 1: x = 0x8080000080008080ull; break; case 2: y = 0x7F7FFFFF7FFF7F7Full; break; case 3: y = 0x8080000080008080ull; break; case 4: x = -1; break; default: break; }
    a8[i] = x; b8[i] = y; a16[i] = x; b16[i] = y; a32[i] = x; b32[i] = y;
    if (i % 9 == 0) b32[i] = a32[i];
  }
  for (int i = 0; i < N/8; i++) { ma[i] = rnd(); mb[i] = rnd(); }
}
static int64_t clamp(int64_t v, int64_t lo, int64_t hi) { return v < lo ? lo : v > hi ? hi : v; }
// round off the low `d` bits of v per vxrm
static int64_t roundoff(int64_t v, int d, int mode) {
  int64_t low = v & ((1ll << d) - 1); int64_t r = 0;
  int vd = (v >> d) & 1, vd1 = (v >> (d - 1)) & 1; int64_t rest = low & ((1ll << (d - 1)) - 1);
  if (mode == 0) r = vd1;
  else if (mode == 1) r = vd1 && (rest != 0 || vd);
  else if (mode == 2) r = 0;
  else r = !vd && low != 0;
  return (v >> d) + r;
}
static uint64_t uroundoff(uint64_t v, int d, int mode) {
  uint64_t low = v & ((1ull << d) - 1); uint64_t r = 0;
  int vd = (v >> d) & 1, vd1 = (v >> (d - 1)) & 1; uint64_t rest = low & ((1ull << (d - 1)) - 1);
  if (mode == 0) r = vd1;
  else if (mode == 1) r = vd1 && (rest != 0 || vd);
  else if (mode == 2) r = 0;
  else r = !vd && low != 0;
  return (v >> d) + r;
}
#define MBIT(m, i) (((m)[(i)/8] >> ((i)%8)) & 1)

#define LOOP8(expr) for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e8m1(N - i); \
  vint8m1_t va = __riscv_vle8_v_i8m1(&a8[i], vl), vb = __riscv_vle8_v_i8m1(&b8[i], vl); (void)vb; \
  __riscv_vse8_v_i8m1(&r8[i], (expr), vl); }
#define LOOP32(expr) for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e32m1(N - i); \
  vint32m1_t va = __riscv_vle32_v_i32m1(&a32[i], vl), vb = __riscv_vle32_v_i32m1(&b32[i], vl); (void)vb; \
  __riscv_vse32_v_i32m1(&r32[i], (expr), vl); }
#define ULOOP32(expr) for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e32m1(N - i); \
  vuint32m1_t va = __riscv_vle32_v_u32m1((uint32_t*)&a32[i], vl), vb = __riscv_vle32_v_u32m1((uint32_t*)&b32[i], vl); (void)vb; \
  __riscv_vse32_v_u32m1((uint32_t*)&r32[i], (expr), vl); }
#define MLOOP32(expr) for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e32m1(N - i); \
  vint32m1_t va = __riscv_vle32_v_i32m1(&a32[i], vl), vb = __riscv_vle32_v_i32m1(&b32[i], vl); (void)vb; \
  vbool32_t vm = __riscv_vlm_v_b32(&ma[i/8], vl); (void)vm; \
  __riscv_vsm_v_b32(&mr[i/8], (expr), vl); }

int main(void) {
  for (int round = 0; round < 4; round++) {
    fill();
    // saturating
    LOOP8(__riscv_vsadd_vv_i8m1(va, vb, vl));  for (int i = 0; i < N; i++) e8[i] = clamp((int64_t)a8[i] + b8[i], -128, 127); cmp("vsadd8", r8, e8, 1, N);
    LOOP8(__riscv_vssub_vv_i8m1(va, vb, vl));  for (int i = 0; i < N; i++) e8[i] = clamp((int64_t)a8[i] - b8[i], -128, 127); cmp("vssub8", r8, e8, 1, N);
    LOOP32(__riscv_vsadd_vv_i32m1(va, vb, vl)); for (int i = 0; i < N; i++) e32[i] = clamp((int64_t)a32[i] + b32[i], INT32_MIN, INT32_MAX); cmp("vsadd32", r32, e32, 4, N);
    LOOP32(__riscv_vsadd_vx_i32m1(va, 100000, vl)); for (int i = 0; i < N; i++) e32[i] = clamp((int64_t)a32[i] + 100000, INT32_MIN, INT32_MAX); cmp("vsadd32x", r32, e32, 4, N);
    ULOOP32(__riscv_vsaddu_vv_u32m1(va, vb, vl)); for (int i = 0; i < N; i++) { uint64_t s = (uint64_t)(uint32_t)a32[i] + (uint32_t)b32[i]; e32[i] = s > 0xFFFFFFFFull ? -1 : (int32_t)s; } cmp("vsaddu32", r32, e32, 4, N);
    ULOOP32(__riscv_vssubu_vv_u32m1(va, vb, vl)); for (int i = 0; i < N; i++) { uint32_t x = a32[i], y = b32[i]; e32[i] = x < y ? 0 : (int32_t)(x - y); } cmp("vssubu32", r32, e32, 4, N);
    // averaging, all four rounding modes
    for (int m = 0; m < 4; m++) {   // GCC 13.2 intrinsics take the rounding mode from the vxrm CSR
      asm volatile("csrw vxrm, %0" :: "r"(m) : "memory");
      LOOP32(__riscv_vaadd_vv_i32m1(va, vb, vl));
      for (int i = 0; i < N; i++) e32[i] = roundoff((int64_t)a32[i] + b32[i], 1, m); cmp("vaadd32", r32, e32, 4, N);
      asm volatile("csrw vxrm, %0" :: "r"(m) : "memory");
      LOOP32(__riscv_vasub_vv_i32m1(va, vb, vl));
      for (int i = 0; i < N; i++) e32[i] = roundoff((int64_t)a32[i] - b32[i], 1, m); cmp("vasub32", r32, e32, 4, N);
      asm volatile("csrw vxrm, %0" :: "r"(m) : "memory");
      ULOOP32(__riscv_vaaddu_vv_u32m1(va, vb, vl));
      for (int i = 0; i < N; i++) e32[i] = (int32_t)uroundoff((uint64_t)(uint32_t)a32[i] + (uint32_t)b32[i], 1, m); cmp("vaaddu32", r32, e32, 4, N);
    }
    // carry in / carry out
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e32m1(N - i);
      __riscv_vse32_v_i32m1(&r32[i], __riscv_vadc_vvm_i32m1(__riscv_vle32_v_i32m1(&a32[i], vl), __riscv_vle32_v_i32m1(&b32[i], vl), __riscv_vlm_v_b32(&ma[i/8], vl), vl), vl); }
    for (int i = 0; i < N; i++) e32[i] = a32[i] + b32[i] + MBIT(ma, i); cmp("vadc", r32, e32, 4, N);
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e32m1(N - i);
      __riscv_vsm_v_b32(&mr[i/8], __riscv_vmadc_vvm_i32m1_b32(__riscv_vle32_v_i32m1(&a32[i], vl), __riscv_vle32_v_i32m1(&b32[i], vl), __riscv_vlm_v_b32(&ma[i/8], vl), vl), vl); }
    memset(me, 0, sizeof me); for (int i = 0; i < N; i++) { uint64_t s = (uint64_t)(uint32_t)a32[i] + (uint32_t)b32[i] + MBIT(ma, i); if (s >> 32) me[i/8] |= 1 << (i%8); } cmp("vmadc", mr, me, 1, N/8);
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e32m1(N - i);
      __riscv_vse32_v_i32m1(&r32[i], __riscv_vsbc_vvm_i32m1(__riscv_vle32_v_i32m1(&a32[i], vl), __riscv_vle32_v_i32m1(&b32[i], vl), __riscv_vlm_v_b32(&mb[i/8], vl), vl), vl); }
    for (int i = 0; i < N; i++) e32[i] = a32[i] - b32[i] - MBIT(mb, i); cmp("vsbc", r32, e32, 4, N);
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e32m1(N - i);
      __riscv_vsm_v_b32(&mr[i/8], __riscv_vmsbc_vvm_i32m1_b32(__riscv_vle32_v_i32m1(&a32[i], vl), __riscv_vle32_v_i32m1(&b32[i], vl), __riscv_vlm_v_b32(&mb[i/8], vl), vl), vl); }
    memset(me, 0, sizeof me); for (int i = 0; i < N; i++) { uint64_t x = (uint32_t)a32[i], y = (uint64_t)(uint32_t)b32[i] + MBIT(mb, i); if (x < y) me[i/8] |= 1 << (i%8); } cmp("vmsbc", mr, me, 1, N/8);
    MLOOP32(__riscv_vmadc_vv_i32m1_b32(va, vb, vl)); memset(me, 0, sizeof me); for (int i = 0; i < N; i++) { uint64_t s = (uint64_t)(uint32_t)a32[i] + (uint32_t)b32[i]; if (s >> 32) me[i/8] |= 1 << (i%8); } cmp("vmadc.vv", mr, me, 1, N/8);
    // compares into mask registers
    MLOOP32(__riscv_vmsle_vv_i32m1_b32(va, vb, vl)); memset(me, 0, sizeof me); for (int i = 0; i < N; i++) if (a32[i] <= b32[i]) me[i/8] |= 1 << (i%8); cmp("vmsle", mr, me, 1, N/8);
    MLOOP32(__riscv_vmsgt_vx_i32m1_b32(va, -5, vl)); memset(me, 0, sizeof me); for (int i = 0; i < N; i++) if (a32[i] > -5) me[i/8] |= 1 << (i%8); cmp("vmsgt.vx", mr, me, 1, N/8);
    MLOOP32(__riscv_vmseq_vv_i32m1_b32(va, vb, vl)); memset(me, 0, sizeof me); for (int i = 0; i < N; i++) if (a32[i] == b32[i]) me[i/8] |= 1 << (i%8); cmp("vmseq", mr, me, 1, N/8);
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e32m1(N - i);
      __riscv_vsm_v_b32(&mr[i/8], __riscv_vmsltu_vv_u32m1_b32(__riscv_vle32_v_u32m1((uint32_t*)&a32[i], vl), __riscv_vle32_v_u32m1((uint32_t*)&b32[i], vl), vl), vl); }
    memset(me, 0, sizeof me); for (int i = 0; i < N; i++) if ((uint32_t)a32[i] < (uint32_t)b32[i]) me[i/8] |= 1 << (i%8); cmp("vmsltu", mr, me, 1, N/8);
    // min / max / merge
    LOOP32(__riscv_vmin_vv_i32m1(va, vb, vl)); for (int i = 0; i < N; i++) e32[i] = a32[i] < b32[i] ? a32[i] : b32[i]; cmp("vmin", r32, e32, 4, N);
    LOOP32(__riscv_vmax_vx_i32m1(va, 7, vl)); for (int i = 0; i < N; i++) e32[i] = a32[i] > 7 ? a32[i] : 7; cmp("vmax.vx", r32, e32, 4, N);
    ULOOP32(__riscv_vmaxu_vv_u32m1(va, vb, vl)); for (int i = 0; i < N; i++) e32[i] = (uint32_t)a32[i] > (uint32_t)b32[i] ? a32[i] : b32[i]; cmp("vmaxu", r32, e32, 4, N);
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e32m1(N - i);
      __riscv_vse32_v_i32m1(&r32[i], __riscv_vmerge_vvm_i32m1(__riscv_vle32_v_i32m1(&a32[i], vl), __riscv_vle32_v_i32m1(&b32[i], vl), __riscv_vlm_v_b32(&ma[i/8], vl), vl), vl); }
    for (int i = 0; i < N; i++) e32[i] = MBIT(ma, i) ? b32[i] : a32[i]; cmp("vmerge", r32, e32, 4, N);
    // sign / zero extension and widening add / subtract: GCC 13.2 drops the vector-configuration
    // change between a load and a widening intrinsic in the same statement (the generated code ran
    // vsext.vf2 under e16, so it widened bytes), so these run as inline asm with explicit vsetvli.
#define VCLOB "t0", "v8", "v9", "v16", "v17", "v18", "v19", "v20", "v21", "v22", "v23", "vl", "vtype", "memory"
    for (int i = 0; i < N; i += 16) asm volatile(
      "vsetvli t0, %2, e16, m1, ta, ma\n\t" "vle16.v v8, (%0)\n\t"
      "vsetvli t0, %2, e32, m2, ta, ma\n\t" "vsext.vf2 v16, v8\n\t" "vse32.v v16, (%1)"
      :: "r"(&a16[i]), "r"(&r32[i]), "r"(16) : VCLOB);
    for (int i = 0; i < N; i++) e32[i] = a16[i]; cmp("vsext.vf2", r32, e32, 4, N);
    for (int i = 0; i < N; i += 32) asm volatile(
      "vsetvli t0, %2, e8, m1, ta, ma\n\t" "vle8.v v8, (%0)\n\t"
      "vsetvli t0, %2, e32, m4, ta, ma\n\t" "vzext.vf4 v16, v8\n\t" "vse32.v v16, (%1)"
      :: "r"(&a8[i]), "r"(&r32[i]), "r"(32) : VCLOB);
    for (int i = 0; i < N; i++) e32[i] = (uint8_t)a8[i]; cmp("vzext.vf4", r32, e32, 4, N);
    for (int i = 0; i < N; i += 32) asm volatile(
      "vsetvli t0, %2, e8, m1, ta, ma\n\t" "vle8.v v8, (%0)\n\t"
      "vsetvli t0, %2, e32, m4, ta, ma\n\t" "vsext.vf4 v16, v8\n\t" "vse32.v v16, (%1)"
      :: "r"(&a8[i]), "r"(&r32[i]), "r"(32) : VCLOB);
    for (int i = 0; i < N; i++) e32[i] = a8[i]; cmp("vsext.vf4", r32, e32, 4, N);
    for (int i = 0; i < N; i += 16) asm volatile(
      "vsetvli t0, %3, e16, m1, ta, ma\n\t" "vle16.v v8, (%0)\n\t" "vle16.v v9, (%1)\n\t"
      "vwsub.vv v16, v8, v9\n\t"
      "vsetvli t0, %3, e32, m2, ta, ma\n\t" "vse32.v v16, (%2)"
      :: "r"(&a16[i]), "r"(&b16[i]), "r"(&r32[i]), "r"(16) : VCLOB);
    for (int i = 0; i < N; i++) e32[i] = (int32_t)a16[i] - b16[i]; cmp("vwsub", r32, e32, 4, N);
    for (int i = 0; i < N; i += 16) asm volatile(
      "vsetvli t0, %3, e32, m2, ta, ma\n\t" "vle32.v v20, (%0)\n\t"
      "vsetvli t0, %3, e16, m1, ta, ma\n\t" "vle16.v v8, (%1)\n\t"
      "vwadd.wv v16, v20, v8\n\t"
      "vsetvli t0, %3, e32, m2, ta, ma\n\t" "vse32.v v16, (%2)"
      :: "r"(&a32[i]), "r"(&b16[i]), "r"(&r32[i]), "r"(16) : VCLOB);
    for (int i = 0; i < N; i++) e32[i] = a32[i] + b16[i]; cmp("vwadd.wv", r32, e32, 4, N);
    for (int i = 0; i < N; i += 16) asm volatile(
      "vsetvli t0, %3, e16, m1, ta, ma\n\t" "vle16.v v8, (%0)\n\t" "vle16.v v9, (%1)\n\t"
      "vwaddu.vv v16, v8, v9\n\t"
      "vsetvli t0, %3, e32, m2, ta, ma\n\t" "vse32.v v16, (%2)"
      :: "r"(&a16[i]), "r"(&b16[i]), "r"(&r32[i]), "r"(16) : VCLOB);
    for (int i = 0; i < N; i++) e32[i] = (uint32_t)(uint16_t)a16[i] + (uint16_t)b16[i]; cmp("vwaddu", r32, e32, 4, N);
    // reductions
    { size_t vl = __riscv_vsetvl_e32m1(N / 8);
      int32_t got = __riscv_vmv_x_s_i32m1_i32(__riscv_vredmin_vs_i32m1_i32m1(__riscv_vle32_v_i32m1(a32, vl), __riscv_vmv_s_x_i32m1(INT32_MAX, 1), vl));
      int32_t exp = INT32_MAX; for (int i = 0; i < N/8; i++) if (a32[i] < exp) exp = a32[i];
      checks++; if (got != exp) { errors++; printf("MISMATCH vredmin: got %08x expected %08x\n", got, exp); } }
    { size_t vl = __riscv_vsetvl_e32m1(N / 8);
      uint32_t got = __riscv_vmv_x_s_u32m1_u32(__riscv_vredmaxu_vs_u32m1_u32m1(__riscv_vle32_v_u32m1((uint32_t*)b32, vl), __riscv_vmv_s_x_u32m1(0, 1), vl));
      uint32_t exp = 0; for (int i = 0; i < N/8; i++) if ((uint32_t)b32[i] > exp) exp = b32[i];
      checks++; if (got != exp) { errors++; printf("MISMATCH vredmaxu: got %08x expected %08x\n", got, exp); } }
    { size_t vl = __riscv_vsetvl_e32m1(N / 8);
      int32_t got = __riscv_vmv_x_s_i32m1_i32(__riscv_vredsum_vs_i32m1_i32m1(__riscv_vle32_v_i32m1(a32, vl), __riscv_vmv_s_x_i32m1(5, 1), vl));
      int32_t exp = 5; for (int i = 0; i < N/8; i++) exp += a32[i];
      checks++; if (got != exp) { errors++; printf("MISMATCH vredsum: got %08x expected %08x\n", got, exp); } }
  }
  printf("VSAT CHECK: %d checks, %d errors: %s\n", checks, errors, errors ? "FAIL" : "PASS");
  return errors ? 1 : 0;
}
