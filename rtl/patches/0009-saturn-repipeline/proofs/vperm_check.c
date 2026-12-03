// Saturn permutation regression: the gather, slide, mask-register and reduction paths whose
// register-file element groups batch 19 registers in the execute sequencer. Every result is
// compared bit-for-bit against a scalar reference. Each loop does one load / op / store so the
// compiler's vector-configuration handling stays trivial; the vector length is chosen equal to
// VLMAX for the gathers and slides so the register tail holds known data (out-of-range gather
// indices and slid-in elements read as zero by the specification).
#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include <riscv_vector.h>

#define N 256
static uint64_t lcg = 0x9E3779B97F4A7C15ull;
static uint64_t rnd(void) { lcg = lcg * 6364136223846793005ull + 1442695040888963407ull; return lcg ^ (lcg >> 29); }
static int errors = 0, checks = 0;
static int8_t   a8[N], b8[N], c8[N], r8[N], e8[N];
static int16_t  a16[N], r16[N], e16[N];
static uint16_t i16[N];
static int32_t  a32[N], r32[N], e32[N];
static int64_t  a64[N], r64[N], e64[N];
static uint8_t  idx8[N];
static uint32_t idx32[N];
static uint64_t idx64[N];
static uint8_t  m1[N/8], m2[N/8], m3[N/8];

static void cmp(const char *what, const void *got, const void *exp, int bytes, int n) {
  for (int i = 0; i < n; i++) { checks++;
    if (memcmp((const char*)got + i*bytes, (const char*)exp + i*bytes, bytes)) { errors++;
      if (errors <= 16) { uint64_t g = 0, e = 0; memcpy(&g, (const char*)got + i*bytes, bytes); memcpy(&e, (const char*)exp + i*bytes, bytes);
        printf("MISMATCH %s[%d]: got %016lx expected %016lx\n", what, i, (unsigned long)g, (unsigned long)e); } } }
}
static void fill(void) {
  for (int i = 0; i < N; i++) { uint64_t x = rnd(), y = rnd();
    a8[i] = x; b8[i] = y; c8[i] = x >> 8; a16[i] = x; a32[i] = x; a64[i] = x;
    idx8[i] = (i % 5 == 0) ? (uint8_t)(128 + (y & 127)) : (uint8_t)(y & 127);     // some out of range for VLMAX 128
    i16[i]  = (i % 7 == 0) ? (uint16_t)(128 + (y & 1023)) : (uint16_t)(y & 127);
    idx32[i] = (i % 6 == 0) ? (uint32_t)(16 + (y & 0xFFFF)) : (uint32_t)(y & 15);   // VLMAX 16
    idx64[i] = (i % 3 == 0) ? (uint64_t)(4 + (y & 0xFFFF)) : (uint64_t)(y & 3);     // VLMAX 4
    if (i % 11 == 0) a8[i] = b8[i];                                                // equal pairs for the mask ops
  }
}

int main(void) {
  for (int round = 0; round < 4; round++) {
    fill();

    // ---- vrgather.vv: e8 m4 (VLMAX 128, 8 element groups), e32 m2 (VLMAX 16), e64 m1 (VLMAX 4)
    { size_t vl = __riscv_vsetvl_e8m4(128);
      __riscv_vse8_v_i8m4(r8, __riscv_vrgather_vv_i8m4(__riscv_vle8_v_i8m4(a8, vl), __riscv_vle8_v_u8m4(idx8, vl), vl), vl);
      for (int i = 0; i < 128; i++) e8[i] = idx8[i] < 128 ? a8[idx8[i]] : 0;
      cmp("vrgather.vv e8m4", r8, e8, 1, 128); }
    { size_t vl = __riscv_vsetvl_e32m2(16);
      __riscv_vse32_v_i32m2(r32, __riscv_vrgather_vv_i32m2(__riscv_vle32_v_i32m2(a32, vl), __riscv_vle32_v_u32m2(idx32, vl), vl), vl);
      for (int i = 0; i < 16; i++) e32[i] = idx32[i] < 16 ? a32[idx32[i]] : 0;
      cmp("vrgather.vv e32m2", r32, e32, 4, 16); }
    { size_t vl = __riscv_vsetvl_e64m1(4);
      __riscv_vse64_v_i64m1(r64, __riscv_vrgather_vv_i64m1(__riscv_vle64_v_i64m1(a64, vl), __riscv_vle64_v_u64m1(idx64, vl), vl), vl);
      for (int i = 0; i < 4; i++) e64[i] = idx64[i] < 4 ? a64[idx64[i]] : 0;
      cmp("vrgather.vv e64m1", r64, e64, 8, 4); }

    // ---- vrgather.vx: scalar index in range and out of range, e8 m4 and e32 m2
    for (int k = 0; k < 4; k++) {
      size_t x = (size_t[]){0, 77, 127, 130}[k];
      size_t vl = __riscv_vsetvl_e8m4(128);
      __riscv_vse8_v_i8m4(r8, __riscv_vrgather_vx_i8m4(__riscv_vle8_v_i8m4(a8, vl), x, vl), vl);
      for (int i = 0; i < 128; i++) e8[i] = x < 128 ? a8[x] : 0;
      cmp("vrgather.vx e8m4", r8, e8, 1, 128); }
    for (int k = 0; k < 3; k++) {
      size_t x = (size_t[]){3, 15, 16}[k];
      size_t vl = __riscv_vsetvl_e32m2(16);
      __riscv_vse32_v_i32m2(r32, __riscv_vrgather_vx_i32m2(__riscv_vle32_v_i32m2(a32, vl), x, vl), vl);
      for (int i = 0; i < 16; i++) e32[i] = x < 16 ? a32[x] : 0;
      cmp("vrgather.vx e32m2", r32, e32, 4, 16); }

    // ---- vrgatherei16.vv: 16-bit indices, e8 m4 data (index vector e16 m8) and e32 m2 (index e16 m1)
    { size_t vl = __riscv_vsetvl_e8m4(128);
      __riscv_vse8_v_i8m4(r8, __riscv_vrgatherei16_vv_i8m4(__riscv_vle8_v_i8m4(a8, vl), __riscv_vle16_v_u16m8(i16, vl), vl), vl);
      for (int i = 0; i < 128; i++) e8[i] = i16[i] < 128 ? a8[i16[i]] : 0;
      cmp("vrgatherei16 e8m4", r8, e8, 1, 128); }
    { size_t vl = __riscv_vsetvl_e32m2(16);
      __riscv_vse32_v_i32m2(r32, __riscv_vrgatherei16_vv_i32m2(__riscv_vle32_v_i32m2(a32, vl), __riscv_vle16_v_u16m1(i16, vl), vl), vl);
      for (int i = 0; i < 16; i++) e32[i] = i16[i] < 16 ? a32[i16[i]] : 0;
      cmp("vrgatherei16 e32m2", r32, e32, 4, 16); }

    // ---- vslideup / vslidedown by 0, 1, 3, 7, 33: e16 m2 (VLMAX 32) and e8 m4 (VLMAX 128)
    for (int k = 0; k < 5; k++) {
      size_t off = (size_t[]){0, 1, 3, 7, 33}[k];
      { size_t vl = __riscv_vsetvl_e16m2(32);
        __riscv_vse16_v_i16m2(r16, __riscv_vslideup_vx_i16m2(__riscv_vle16_v_i16m2(a16 + 64, vl), __riscv_vle16_v_i16m2(a16, vl), off, vl), vl);
        for (int i = 0; i < 32; i++) e16[i] = (size_t)i < off ? a16[64 + i] : a16[i - off];
        cmp("vslideup e16m2", r16, e16, 2, 32); }
      { size_t vl = __riscv_vsetvl_e16m2(32);
        __riscv_vse16_v_i16m2(r16, __riscv_vslidedown_vx_i16m2(__riscv_vle16_v_i16m2(a16, vl), off, vl), vl);
        for (int i = 0; i < 32; i++) e16[i] = (size_t)i + off < 32 ? a16[i + off] : 0;
        cmp("vslidedown e16m2", r16, e16, 2, 32); }
      { size_t vl = __riscv_vsetvl_e8m4(128);
        __riscv_vse8_v_i8m4(r8, __riscv_vslideup_vx_i8m4(__riscv_vle8_v_i8m4(b8, vl), __riscv_vle8_v_i8m4(a8, vl), off, vl), vl);
        for (int i = 0; i < 128; i++) e8[i] = (size_t)i < off ? b8[i] : a8[i - off];
        cmp("vslideup e8m4", r8, e8, 1, 128); }
      { size_t vl = __riscv_vsetvl_e8m4(128);
        __riscv_vse8_v_i8m4(r8, __riscv_vslidedown_vx_i8m4(__riscv_vle8_v_i8m4(a8, vl), off, vl), vl);
        for (int i = 0; i < 128; i++) e8[i] = (size_t)i + off < 128 ? a8[i + off] : 0;
        cmp("vslidedown e8m4", r8, e8, 1, 128); }
    }

    // ---- vslide1up / vslide1down: e64 m1 and e32 m2
    { size_t vl = __riscv_vsetvl_e64m1(4); int64_t x = a64[9];
      __riscv_vse64_v_i64m1(r64, __riscv_vslide1up_vx_i64m1(__riscv_vle64_v_i64m1(a64, vl), x, vl), vl);
      e64[0] = x; for (int i = 1; i < 4; i++) e64[i] = a64[i - 1];
      cmp("vslide1up e64m1", r64, e64, 8, 4); }
    { size_t vl = __riscv_vsetvl_e64m1(4); int64_t x = a64[9];
      __riscv_vse64_v_i64m1(r64, __riscv_vslide1down_vx_i64m1(__riscv_vle64_v_i64m1(a64, vl), x, vl), vl);
      for (int i = 0; i < 3; i++) e64[i] = a64[i + 1]; e64[3] = x;
      cmp("vslide1down e64m1", r64, e64, 8, 4); }
    { size_t vl = __riscv_vsetvl_e32m2(16); int32_t x = a32[21];
      __riscv_vse32_v_i32m2(r32, __riscv_vslide1up_vx_i32m2(__riscv_vle32_v_i32m2(a32, vl), x, vl), vl);
      e32[0] = x; for (int i = 1; i < 16; i++) e32[i] = a32[i - 1];
      cmp("vslide1up e32m2", r32, e32, 4, 16); }
    { size_t vl = __riscv_vsetvl_e32m2(16); int32_t x = a32[21];
      __riscv_vse32_v_i32m2(r32, __riscv_vslide1down_vx_i32m2(__riscv_vle32_v_i32m2(a32, vl), x, vl), vl);
      for (int i = 0; i < 15; i++) e32[i] = a32[i + 1]; e32[15] = x;
      cmp("vslide1down e32m2", r32, e32, 4, 16); }

    // ---- mask registers across two element groups: vmseq / vmsne (e8 m8, vl 256 = 256 mask bits),
    //      vmand.mm, then vmerge under the mask
    { size_t vl = __riscv_vsetvl_e8m8(N);
      __riscv_vsm_v_b1(m1, __riscv_vmseq_vv_i8m8_b1(__riscv_vle8_v_i8m8(a8, vl), __riscv_vle8_v_i8m8(b8, vl), vl), vl); }
    { size_t vl = __riscv_vsetvl_e8m8(N);
      __riscv_vsm_v_b1(m2, __riscv_vmsne_vv_i8m8_b1(__riscv_vle8_v_i8m8(a8, vl), __riscv_vle8_v_i8m8(c8, vl), vl), vl); }
    { size_t vl = __riscv_vsetvl_e8m8(N);
      __riscv_vsm_v_b1(m3, __riscv_vmand_mm_b1(__riscv_vlm_v_b1(m1, vl), __riscv_vlm_v_b1(m2, vl), vl), vl); }
    { size_t vl = __riscv_vsetvl_e8m8(N);
      __riscv_vse8_v_i8m8(r8, __riscv_vmerge_vvm_i8m8(__riscv_vle8_v_i8m8(a8, vl), __riscv_vle8_v_i8m8(c8, vl), __riscv_vlm_v_b1(m3, vl), vl), vl); }
    { uint8_t em1[N/8], em2[N/8], em3[N/8]; memset(em1, 0, sizeof em1); memset(em2, 0, sizeof em2); memset(em3, 0, sizeof em3);
      for (int i = 0; i < N; i++) { int q = a8[i] == b8[i], w = a8[i] != c8[i];
        if (q) em1[i/8] |= 1 << (i%8); if (w) em2[i/8] |= 1 << (i%8); if (q && w) em3[i/8] |= 1 << (i%8);
        e8[i] = (q && w) ? c8[i] : a8[i]; }
      cmp("vmseq", m1, em1, 1, N/8); cmp("vmsne", m2, em2, 1, N/8); cmp("vmand", m3, em3, 1, N/8); cmp("vmerge", r8, e8, 1, N); }

    // ---- widening reduction (wide destination, element index 0): vwredsum e16 m2 -> e32
    { size_t vl = __riscv_vsetvl_e16m2(32);
      vint32m1_t init = __riscv_vmv_s_x_i32m1(-1234567, 1);
      int32_t got = __riscv_vmv_x_s_i32m1_i32(__riscv_vwredsum_vs_i16m2_i32m1(__riscv_vle16_v_i16m2(a16, vl), init, vl));
      int32_t exp = -1234567; for (int i = 0; i < 32; i++) exp += a16[i];
      checks++; if (got != exp) { errors++; printf("MISMATCH vwredsum: got %08x expected %08x\n", got, exp); } }
  }
  printf("VPERM CHECK: %d checks, %d errors: %s\n", checks, errors, errors ? "FAIL" : "PASS");
  return errors ? 1 : 0;
}
