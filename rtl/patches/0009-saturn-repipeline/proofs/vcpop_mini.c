#include <stdio.h>
#include <stdint.h>
#include <riscv_vector.h>
int main(void) {
  static int64_t a[8] = {1,5,3,9,2,8,7,4}, b[8] = {4,4,4,4,4,4,4,4};
  size_t vl = __riscv_vsetvl_e64m1(8);
  printf("vl=%lu\n", (unsigned long)vl);
  vbool64_t m = __riscv_vmslt_vv_i64m1_b64(__riscv_vle64_v_i64m1(a, vl), __riscv_vle64_v_i64m1(b, vl), vl);
  printf("before vcpop\n");
  unsigned long pc = __riscv_vcpop_m_b64(m, vl);
  printf("vcpop=%lu\n", pc);
  long f = __riscv_vfirst_m_b64(m, vl);
  printf("vfirst=%ld\n", f);
  return 0;
}
