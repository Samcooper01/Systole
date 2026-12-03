// Saturn vector memory regression for the re-pipelined address generator: unit-stride, strided
// (positive and negative), indexed gather / scatter, masked, segmented (2 and 3 fields), short
// vectors (vl below VLMAX), accesses that cross a page boundary, and scalar/vector ordering
// (scalar store then vector load, vector store then scalar load, back to back). Every result is
// compared against a scalar reference.
#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include <riscv_vector.h>

#define N 64
static uint64_t lcg = 0x123456789ABCDEF1ull;
static uint64_t rnd(void) { lcg = lcg * 6364136223846793005ull + 1442695040888963407ull; return lcg ^ (lcg >> 31); }
static int errors = 0, checks = 0;
// a 12 KB arena so that a region can be placed across the 4 KB page boundary inside it
static uint8_t arena[12288] __attribute__((aligned(4096)));
static int64_t src[N * 4], dst[N * 4], ref[N * 4], idx[N];
static uint8_t src8[N * 4], dst8[N * 4], ref8[N * 4];

static void report(const char *what, const void *got, const void *exp, int n, int bytes) {
  for (int i = 0; i < n; i++) { checks++;
    if (memcmp((const char*)got + i*bytes, (const char*)exp + i*bytes, bytes)) { errors++;
      if (errors <= 16) { uint64_t g = 0, e = 0; memcpy(&g, (const char*)got + i*bytes, bytes); memcpy(&e, (const char*)exp + i*bytes, bytes);
        printf("MISMATCH %s[%d]: got %016lx expected %016lx\n", what, i, (unsigned long)g, (unsigned long)e); } } }
}
static void fill(void) { for (int i = 0; i < N*4; i++) { src[i] = rnd(); dst[i] = 0x5A5A5A5A5A5A5A5Aull; src8[i] = rnd(); dst8[i] = 0xA5; } for (int i = 0; i < N; i++) idx[i] = (rnd() % (N*4)) * 8; }

static void unit_stride(int64_t *s, int64_t *d, int n, const char *what) {
  for (size_t i = 0, vl; i < (size_t)n; i += vl) { vl = __riscv_vsetvl_e64m1(n - i); __riscv_vse64_v_i64m1(&d[i], __riscv_vle64_v_i64m1(&s[i], vl), vl); }
  report(what, d, s, n, 8);
}

int main(void) {
  for (int round = 0; round < 4; round++) {
    fill();
    // 1. unit stride, 64-bit and 8-bit, full and short vectors
    unit_stride(src, dst, N, "vle64/vse64");
    unit_stride(src, dst, 5, "vle64/vse64 vl=5");
    unit_stride(src, dst, 1, "vle64/vse64 vl=1");
    for (size_t i = 0, vl; i < N*4; i += vl) { vl = __riscv_vsetvl_e8m1(N*4 - i); __riscv_vse8_v_u8m1(&dst8[i], __riscv_vle8_v_u8m1(&src8[i], vl), vl); }
    report("vle8/vse8", dst8, src8, N*4, 1);
    // 2. strided loads and stores: stride 3 elements, and a negative stride
    for (int i = 0; i < N; i++) ref[i] = src[i*3];
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i); __riscv_vse64_v_i64m1(&dst[i], __riscv_vlse64_v_i64m1(&src[i*3], 24, vl), vl); }
    report("vlse64 stride 24", dst, ref, N, 8);
    for (int i = 0; i < N; i++) ref[i] = src[(N-1-i)*2];
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i); __riscv_vse64_v_i64m1(&dst[i], __riscv_vlse64_v_i64m1(&src[(N-1-i)*2], -16, vl), vl); }
    report("vlse64 stride -16", dst, ref, N, 8);
    for (int i = 0; i < N*4; i++) ref[i] = 0x5A5A5A5A5A5A5A5Aull; for (int i = 0; i < N; i++) ref[i*2] = src[i];
    for (int i = 0; i < N*4; i++) dst[i] = 0x5A5A5A5A5A5A5A5Aull;
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i); __riscv_vsse64_v_i64m1(&dst[i*2], 16, __riscv_vle64_v_i64m1(&src[i], vl), vl); }
    report("vsse64 stride 16", dst, ref, N*2, 8);
    // 3. indexed gather and scatter (byte offsets in idx)
    for (int i = 0; i < N; i++) ref[i] = src[idx[i] / 8];
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i);
      __riscv_vse64_v_i64m1(&dst[i], __riscv_vluxei64_v_i64m1(src, __riscv_vle64_v_u64m1((uint64_t*)&idx[i], vl), vl), vl); }
    report("vluxei64 gather", dst, ref, N, 8);
    { // scatter with distinct offsets so the result is order independent
      for (int i = 0; i < N; i++) idx[i] = ((i * 7) % (N*2)) * 8;
      for (int i = 0; i < N*4; i++) { dst[i] = 0x5A5A5A5A5A5A5A5Aull; ref[i] = 0x5A5A5A5A5A5A5A5Aull; }
      for (int i = 0; i < N; i++) ref[idx[i] / 8] = src[i];
      for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i);
        __riscv_vsuxei64_v_i64m1(dst, __riscv_vle64_v_u64m1((uint64_t*)&idx[i], vl), __riscv_vle64_v_i64m1(&src[i], vl), vl); }
      report("vsuxei64 scatter", dst, ref, N*2, 8); }
    // 4. masked load (even elements) and masked store (odd elements)
    for (int i = 0; i < N; i++) { dst[i] = -1; ref[i] = (i & 1) ? -1 : src[i]; }
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i);
      vuint64m1_t lane = __riscv_vid_v_u64m1(vl); vbool64_t m = __riscv_vmseq_vx_u64m1_b64(__riscv_vand_vx_u64m1(lane, 1, vl), 0, vl);
      __riscv_vse64_v_i64m1(&dst[i], __riscv_vle64_v_i64m1_mu(m, __riscv_vle64_v_i64m1(&dst[i], vl), &src[i], vl), vl); }
    report("vle64 masked", dst, ref, N, 8);
    for (int i = 0; i < N; i++) { dst[i] = -1; ref[i] = (i & 1) ? src[i] : -1; }
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i);
      vuint64m1_t lane = __riscv_vid_v_u64m1(vl); vbool64_t m = __riscv_vmsne_vx_u64m1_b64(__riscv_vand_vx_u64m1(lane, 1, vl), 0, vl);
      __riscv_vse64_v_i64m1_m(m, &dst[i], __riscv_vle64_v_i64m1(&src[i], vl), vl); }
    report("vse64 masked", dst, ref, N, 8);
    // 5. segmented: 2-field and 3-field unit-stride (inline assembly: the intrinsic tuple types are
    //    not in this GCC), de-interleave then re-interleave, compared against the source
    for (int i = 0; i < N*4; i++) dst[i] = 0;
    for (size_t i = 0, vl; i < N; i += vl) {
      asm volatile("vsetvli %0, %1, e64, m1, ta, ma\n\tvlseg2e64.v v2, (%2)\n\tvsseg2e64.v v2, (%3)"
                   : "=&r"(vl) : "r"(N - i), "r"(&src[2*i]), "r"(&dst[2*i]) : "v2", "v3", "vl", "vtype", "memory"); }
    report("vlseg2e64/vsseg2e64", dst, src, 2*N, 8);
    for (int i = 0; i < N*4; i++) dst[i] = 0;
    for (size_t i = 0, vl; i < N; i += vl) {
      asm volatile("vsetvli %0, %1, e64, m1, ta, ma\n\tvlseg3e64.v v4, (%2)\n\tvsseg3e64.v v4, (%3)"
                   : "=&r"(vl) : "r"(N - i), "r"(&src[3*i]), "r"(&dst[3*i]) : "v4", "v5", "v6", "vl", "vtype", "memory"); }
    report("vlseg3e64/vsseg3e64", dst, src, 3*N, 8);
    // 6. across a page boundary: a 512-byte region starting 200 bytes before the 4 KB line
    { int64_t *s = (int64_t*)(arena + 4096 - 200), *d = (int64_t*)(arena + 8192 - 200);
      for (int i = 0; i < N; i++) { s[i] = rnd(); d[i] = 0; }
      unit_stride(s, d, N, "vle64/vse64 across a page");
      for (int i = 0; i < N; i++) ref[i] = s[i*3 % N];
      for (size_t i = 0, vl; i < N/3; i += vl) { vl = __riscv_vsetvl_e64m1(N/3 - i); __riscv_vse64_v_i64m1(&dst[i], __riscv_vlse64_v_i64m1(&s[i*3], 24, vl), vl); }
      report("vlse64 across a page", dst, ref, N/3, 8); }
    // 7. scalar / vector ordering, back to back with no fence
    for (int i = 0; i < N; i++) { int64_t v = rnd(); src[i] = v; ref[i] = v; }   // scalar stores ...
    unit_stride(src, dst, N, "scalar store -> vle64");                             // ... then vector loads of them
    for (int i = 0; i < N; i++) ref[i] = src[i] ^ 0x1234;
    for (size_t i = 0, vl; i < N; i += vl) { vl = __riscv_vsetvl_e64m1(N - i); __riscv_vse64_v_i64m1(&dst[i], __riscv_vxor_vx_i64m1(__riscv_vle64_v_i64m1(&src[i], vl), 0x1234, vl), vl); }
    { int64_t sum = 0, esum = 0; for (int i = 0; i < N; i++) { sum += dst[i]; esum += ref[i]; }  // scalar loads right after the vector stores
      checks++; if (sum != esum) { errors++; printf("MISMATCH vse64 -> scalar load: %016lx vs %016lx\n", (unsigned long)sum, (unsigned long)esum); } }
  }
  printf("VMEM CHECK: %d checks, %d errors: %s\n", checks, errors, errors ? "FAIL" : "PASS");
  return errors ? 1 : 0;
}
