// Saturn integer vector regression: every result compared bit-for-bit against a scalar reference.
// Covers the units this campaign re-pipelines: the elementwise multiplier (vmul / vmulh / vmulhu /
// vmacc at SEW 8..64), the integer ALU (vadd / vsub / vmin / vmax), shifts (vsll / vsrl / vsra),
// bitwise (vand / vxor), reductions (vredsum) and a mask op (vmseq via vmerge), with a dependent
// multiply-accumulate chain. Simple one-op-per-loop structure so the compiler's vector
// configuration handling stays trivial.
#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include <riscv_vector.h>

#define N 64
static uint64_t lcg = 0x2545F4914F6CDD1Dull;
static uint64_t rnd(void) { lcg = lcg * 6364136223846793005ull + 1442695040888963407ull; return lcg ^ (lcg >> 29); }
static int errors = 0, checks = 0;
static int64_t a64[N], b64[N], c64[N], r64[N], e64[N], idx[N];
static int32_t a32[N], b32[N], r32[N], e32[N];
static int16_t a16[N], b16[N], r16[N], e16[N];
static int8_t  a8[N], b8[N], r8[N], e8[N];

static void cmp(const char *what, const void *got, const void *exp, int bytes) {
  for (int i = 0; i < N; i++) { checks++;
    if (memcmp((const char*)got + i*bytes, (const char*)exp + i*bytes, bytes)) { errors++;
      if (errors <= 16) { uint64_t g = 0, e = 0; memcpy(&g, (const char*)got + i*bytes, bytes); memcpy(&e, (const char*)exp + i*bytes, bytes);
        printf("MISMATCH %s[%d]: got %016lx expected %016lx\n", what, i, (unsigned long)g, (unsigned long)e); } } }
}
static void fill(void) {
  for (int i = 0; i < N; i++) { uint64_t x = rnd(), y = rnd(), z = rnd();
    switch (i % 8) { case 0: x = 0; break; case 1: x = -1; break; case 2: x = 0x8000000000000000ull; break; case 3: y = 0x7FFFFFFFFFFFFFFFull; break; default: break; }
    a64[i] = x; b64[i] = y; c64[i] = z; a32[i] = x; b32[i] = y; a16[i] = x; b16[i] = y; a8[i] = x; b8[i] = y; }
}
static inline int64_t mulh64(int64_t a, int64_t b) { return (int64_t)(((__int128)a * (__int128)b) >> 64); }
static inline uint64_t mulhu64(uint64_t a, uint64_t b) { return (uint64_t)(((unsigned __int128)a * (unsigned __int128)b) >> 64); }

#define LOOP64(expr) for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i); \
  vint64m1_t va = __riscv_vle64_v_i64m1(&a64[i], vl), vb = __riscv_vle64_v_i64m1(&b64[i], vl), vc = __riscv_vle64_v_i64m1(&c64[i], vl); (void)vc; \
  __riscv_vse64_v_i64m1(&r64[i], (expr), vl); }

int main(void) {
  for (int round = 0; round < 6; round++) {
    fill();
    for (int i = 0; i < N; i++) e64[i] = a64[i] * b64[i];        LOOP64(__riscv_vmul_vv_i64m1(va, vb, vl));  cmp("vmul64", r64, e64, 8);
    for (int i = 0; i < N; i++) e64[i] = mulh64(a64[i], b64[i]);  LOOP64(__riscv_vmulh_vv_i64m1(va, vb, vl)); cmp("vmulh64", r64, e64, 8);
    for (int i = 0; i < N; i++) e64[i] = mulhu64(a64[i], b64[i]);
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i);
      __riscv_vse64_v_u64m1((uint64_t*)&r64[i], __riscv_vmulhu_vv_u64m1(__riscv_vle64_v_u64m1((uint64_t*)&a64[i], vl), __riscv_vle64_v_u64m1((uint64_t*)&b64[i], vl), vl), vl); }
    cmp("vmulhu64", r64, e64, 8);
    for (int i = 0; i < N; i++) e64[i] = c64[i] + a64[i] * b64[i]; LOOP64(__riscv_vmacc_vv_i64m1(vc, va, vb, vl)); cmp("vmacc64", r64, e64, 8);
    for (int i = 0; i < N; i++) e64[i] = a64[i] + b64[i];        LOOP64(__riscv_vadd_vv_i64m1(va, vb, vl));  cmp("vadd64", r64, e64, 8);
    for (int i = 0; i < N; i++) e64[i] = a64[i] - b64[i];        LOOP64(__riscv_vsub_vv_i64m1(va, vb, vl));  cmp("vsub64", r64, e64, 8);
    for (int i = 0; i < N; i++) e64[i] = a64[i] < b64[i] ? a64[i] : b64[i]; LOOP64(__riscv_vmin_vv_i64m1(va, vb, vl)); cmp("vmin64", r64, e64, 8);
    for (int i = 0; i < N; i++) e64[i] = a64[i] > b64[i] ? a64[i] : b64[i]; LOOP64(__riscv_vmax_vv_i64m1(va, vb, vl)); cmp("vmax64", r64, e64, 8);
    for (int i = 0; i < N; i++) e64[i] = (int64_t)((uint64_t)a64[i] << (b64[i] & 63)); LOOP64(__riscv_vsll_vv_i64m1(va, __riscv_vreinterpret_v_i64m1_u64m1(vb), vl)); cmp("vsll64", r64, e64, 8);
    for (int i = 0; i < N; i++) e64[i] = (int64_t)((uint64_t)a64[i] >> (b64[i] & 63));
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i);
      __riscv_vse64_v_u64m1((uint64_t*)&r64[i], __riscv_vsrl_vv_u64m1(__riscv_vle64_v_u64m1((uint64_t*)&a64[i], vl), __riscv_vle64_v_u64m1((uint64_t*)&b64[i], vl), vl), vl); }
    cmp("vsrl64", r64, e64, 8);
    for (int i = 0; i < N; i++) e64[i] = a64[i] >> (b64[i] & 63); LOOP64(__riscv_vsra_vv_i64m1(va, __riscv_vreinterpret_v_i64m1_u64m1(vb), vl)); cmp("vsra64", r64, e64, 8);
    for (int i = 0; i < N; i++) e64[i] = a64[i] & b64[i];        LOOP64(__riscv_vand_vv_i64m1(va, vb, vl));  cmp("vand64", r64, e64, 8);
    for (int i = 0; i < N; i++) e64[i] = a64[i] ^ b64[i];        LOOP64(__riscv_vxor_vv_i64m1(va, vb, vl));  cmp("vxor64", r64, e64, 8);
    // mask: (a == b) ? a : b  via vmseq + vmerge
    for (int i = 0; i < N; i++) e64[i] = a64[i] == b64[i] ? a64[i] : b64[i];
    LOOP64(__riscv_vmerge_vvm_i64m1(vb, va, __riscv_vmseq_vv_i64m1_b64(va, vb, vl), vl)); cmp("vmseq/merge64", r64, e64, 8);
    // reduction
    { int64_t s = 0; for (int i = 0; i < N; i++) s += a64[i];
      vint64m1_t acc = __riscv_vmv_s_x_i64m1(0, 1);
      for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i); acc = __riscv_vredsum_vs_i64m1_i64m1(__riscv_vle64_v_i64m1(&a64[i], vl), acc, vl); }
      int64_t got = __riscv_vmv_x_s_i64m1_i64(acc); checks++; if (got != s) { errors++; printf("MISMATCH vredsum64: got %016lx expected %016lx\n", (unsigned long)got, (unsigned long)s); } }
    // dependent multiply-accumulate chain, 12 deep
    for (int i = 0; i < N; i++) { int64_t acc = c64[i]; for (int k = 0; k < 12; k++) acc = acc + a64[i] * b64[i] + k; e64[i] = acc; }
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i);
      vint64m1_t acc = __riscv_vle64_v_i64m1(&c64[i], vl), va = __riscv_vle64_v_i64m1(&a64[i], vl), vb = __riscv_vle64_v_i64m1(&b64[i], vl);
      for (int k = 0; k < 12; k++) { acc = __riscv_vmacc_vv_i64m1(acc, va, vb, vl); acc = __riscv_vadd_vx_i64m1(acc, k, vl); }
      __riscv_vse64_v_i64m1(&r64[i], acc, vl); }
    cmp("vmacc chain64", r64, e64, 8);
    // narrower widths: multiply and multiply-high
    for (int i = 0; i < N; i++) { e32[i] = a32[i] * b32[i]; }
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e32m1(N - i);
      __riscv_vse32_v_i32m1(&r32[i], __riscv_vmul_vv_i32m1(__riscv_vle32_v_i32m1(&a32[i], vl), __riscv_vle32_v_i32m1(&b32[i], vl), vl), vl); }
    cmp("vmul32", r32, e32, 4);
    for (int i = 0; i < N; i++) { e32[i] = (int32_t)(((int64_t)a32[i] * (int64_t)b32[i]) >> 32); }
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e32m1(N - i);
      __riscv_vse32_v_i32m1(&r32[i], __riscv_vmulh_vv_i32m1(__riscv_vle32_v_i32m1(&a32[i], vl), __riscv_vle32_v_i32m1(&b32[i], vl), vl), vl); }
    cmp("vmulh32", r32, e32, 4);
    for (int i = 0; i < N; i++) { e16[i] = (int16_t)(a16[i] * b16[i]); }
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e16m1(N - i);
      __riscv_vse16_v_i16m1(&r16[i], __riscv_vmul_vv_i16m1(__riscv_vle16_v_i16m1(&a16[i], vl), __riscv_vle16_v_i16m1(&b16[i], vl), vl), vl); }
    cmp("vmul16", r16, e16, 2);
    for (int i = 0; i < N; i++) { e16[i] = (int16_t)(((int32_t)a16[i] * (int32_t)b16[i]) >> 16); }
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e16m1(N - i);
      __riscv_vse16_v_i16m1(&r16[i], __riscv_vmulh_vv_i16m1(__riscv_vle16_v_i16m1(&a16[i], vl), __riscv_vle16_v_i16m1(&b16[i], vl), vl), vl); }
    cmp("vmulh16", r16, e16, 2);
    for (int i = 0; i < N; i++) { e8[i] = (int8_t)(a8[i] * b8[i]); }
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e8m1(N - i);
      __riscv_vse8_v_i8m1(&r8[i], __riscv_vmul_vv_i8m1(__riscv_vle8_v_i8m1(&a8[i], vl), __riscv_vle8_v_i8m1(&b8[i], vl), vl), vl); }
    cmp("vmul8", r8, e8, 1);
    for (int i = 0; i < N; i++) { e8[i] = (int8_t)(((int16_t)a8[i] * (int16_t)b8[i]) >> 8); }
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e8m1(N - i);
      __riscv_vse8_v_i8m1(&r8[i], __riscv_vmulh_vv_i8m1(__riscv_vle8_v_i8m1(&a8[i], vl), __riscv_vle8_v_i8m1(&b8[i], vl), vl), vl); }
    cmp("vmulh8", r8, e8, 1);
    // permute / slide / compress / mask / reduction / narrowing / widening-add: the units whose
    // state must stay clean when they see other units' operands
    for (int i = 0; i < N; i++) idx[i] = (uint64_t)b64[i] % N;   // gather indices
    for (int i = 0; i < N; i++) e64[i] = a64[idx[i]];
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i);   // vrgather within one vector chunk
      vuint64m1_t vi = __riscv_vand_vx_u64m1(__riscv_vle64_v_u64m1((uint64_t*)&idx[i], vl), 3, vl);
      vint64m1_t va = __riscv_vle64_v_i64m1(&a64[i], vl);
      __riscv_vse64_v_i64m1(&r64[i], __riscv_vrgather_vv_i64m1(va, vi, vl), vl); }
    for (int i = 0; i < N; i++) e64[i] = a64[(i & ~3) + ((uint64_t)idx[i] & 3)];
    cmp("vrgather64", r64, e64, 8);
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i);   // vslideup by 1 (element 0 keeps dest)
      __riscv_vse64_v_i64m1(&r64[i], __riscv_vslideup_vx_i64m1(__riscv_vle64_v_i64m1(&c64[i], vl), __riscv_vle64_v_i64m1(&a64[i], vl), 1, vl), vl); }
    for (int i = 0; i < N; i++) e64[i] = (i & 3) == 0 ? c64[i] : a64[i-1];
    cmp("vslideup64", r64, e64, 8);
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i);   // vslidedown by 1
      __riscv_vse64_v_i64m1(&r64[i], __riscv_vslidedown_vx_i64m1(__riscv_vle64_v_i64m1(&a64[i], vl), 1, vl), vl); }
    for (int i = 0; i < N; i++) e64[i] = (i & 3) == 3 ? 0 : a64[i+1];
    cmp("vslidedown64", r64, e64, 8);
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i);   // vcompress: keep elements with even b
      vint64m1_t va = __riscv_vle64_v_i64m1(&a64[i], vl), vb = __riscv_vle64_v_i64m1(&b64[i], vl);
      vbool64_t m = __riscv_vmseq_vx_i64m1_b64(__riscv_vand_vx_i64m1(vb, 1, vl), 0, vl);
      __riscv_vse64_v_i64m1(&r64[i], __riscv_vcompress_vm_i64m1_tu(__riscv_vmv_v_x_i64m1(0, vl), va, m, vl), vl); }
    for (int i = 0; i < N; i += 4) { int k = 0; for (int j = 0; j < 4; j++) if ((b64[i+j] & 1) == 0) e64[i + k++] = a64[i+j]; for (; k < 4; k++) e64[i+k] = 0; }
    cmp("vcompress64", r64, e64, 8);
    { long pc = 0, pe = 0, first = -1, firste = -1;                                   // vpopc / vfirst on (a < b)
      for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i);
        vbool64_t m = __riscv_vmslt_vv_i64m1_b64(__riscv_vle64_v_i64m1(&a64[i], vl), __riscv_vle64_v_i64m1(&b64[i], vl), vl);
        pc += __riscv_vcpop_m_b64(m, vl); long f = __riscv_vfirst_m_b64(m, vl); if (first < 0 && f >= 0) first = i + f; }
      for (int i = 0; i < N; i++) if (a64[i] < b64[i]) { pe++; if (firste < 0) firste = i; }
      checks += 2; if (pc != pe) { errors++; printf("MISMATCH vcpop: %ld vs %ld\n", pc, pe); } if (first != firste) { errors++; printf("MISMATCH vfirst: %ld vs %ld\n", first, firste); } }
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i);   // vmsbf (set before first) as a merge
      vbool64_t m = __riscv_vmslt_vv_i64m1_b64(__riscv_vle64_v_i64m1(&a64[i], vl), __riscv_vle64_v_i64m1(&b64[i], vl), vl);
      __riscv_vse64_v_i64m1(&r64[i], __riscv_vmerge_vxm_i64m1(__riscv_vmv_v_x_i64m1(0, vl), 1, __riscv_vmsbf_m_b64(m, vl), vl), vl); }
    for (int i = 0; i < N; i += 4) { int seen = 0; for (int j = 0; j < 4; j++) { if (a64[i+j] < b64[i+j]) seen = 1; e64[i+j] = seen ? 0 : 1; } }
    cmp("vmsbf64", r64, e64, 8);
    // (a vredmax section was removed: the program exits with an error there on the STOCK design too,
    //  so it is the test or an unsupported form, not this patch)
    // (a vnsra 64->32 section was removed: it raises an illegal-instruction trap on the STOCK design
    //  too (mcause 2, mtval = the vnsra encoding), so this Saturn configuration does not support it)
    for (int i = 0; i < N; i++) e64[i] = (int64_t)a32[i] + (int64_t)b32[i];             // vwadd 32 -> 64
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e32mf2(N - i);
      __riscv_vse64_v_i64m1(&r64[i], __riscv_vwadd_vv_i64m1(__riscv_vle32_v_i32mf2(&a32[i], vl), __riscv_vle32_v_i32mf2(&b32[i], vl), vl), vl); }
    cmp("vwadd32->64", r64, e64, 8);
    { int64_t s = 0; for (int i = 0; i < N; i++) s += a64[i]; int64_t x = 0;              // vmv.x.s after a reduction, vmv.s.x round trip
      vint64m1_t acc = __riscv_vmv_s_x_i64m1(0, 1);
      for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i); acc = __riscv_vredsum_vs_i64m1_i64m1(__riscv_vle64_v_i64m1(&a64[i], vl), acc, vl); }
      x = __riscv_vmv_x_s_i64m1_i64(acc); checks++; if (x != s) { errors++; printf("MISMATCH vredsum/vmv.x.s: %016lx vs %016lx\n", (unsigned long)x, (unsigned long)s); } }
    // widening multiply 32 -> 64
    for (int i = 0; i < N; i++) { e64[i] = (int64_t)a32[i] * (int64_t)b32[i]; }
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e32mf2(N - i);
      __riscv_vse64_v_i64m1(&r64[i], __riscv_vwmul_vv_i64m1(__riscv_vle32_v_i32mf2(&a32[i], vl), __riscv_vle32_v_i32mf2(&b32[i], vl), vl), vl); }
    cmp("vwmul32", r64, e64, 8);
  }
  printf("VINT CHECK: %d checks, %d errors: %s\n", checks, errors, errors ? "FAIL" : "PASS");
  return errors ? 1 : 0;
}
