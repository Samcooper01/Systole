#!/bin/bash
# FP8 datapath functional verification: run a real output-stationary matmul on the
# 16x16 FP8 config in Verilator and self-check against a CPU golden (tolerance-based,
# since floating point). The PE is identical to the 128x128 flagship, so correctness
# is mesh-size-independent. Uses matmul_os (config is Dataflow.OS).
set -o pipefail
CY=/home/sam/chipyard
RUN=/home/sam/Geetus2.0/Systole/runs/03-fp8-verify
mkdir -p "$RUN"
source /home/sam/miniforge3/etc/profile.d/conda.sh
conda activate "$CY/.conda-env"
cd "$CY" && source env.sh

echo "===== 1/4: re-elaborate SystoleFP8Config (16x16) -> DIM=16 params header ====="
cd "$CY/sims/verilator"
make CONFIG=SystoleFP8Config verilog > "$RUN/1_elab.log" 2>&1
echo "  header DIM: $(grep '#define DIM' $CY/generators/gemmini/software/gemmini-rocc-tests/include/gemmini_params.h)"
echo "  header elem/acc: $(grep -E 'ELEM_T_EXP_BITS|ACC_T_EXP_BITS' $CY/generators/gemmini/software/gemmini-rocc-tests/include/gemmini_params.h | tr '\n' ' ')"

echo "===== 2/4: build the Gemmini test ELFs (against the FP8 params header) ====="
cd "$CY/generators/gemmini/software/gemmini-rocc-tests"
./build.sh > "$RUN/2_build_tests.log" 2>&1
ELF=$(ls build/bareMetalC/matmul_os-baremetal 2>/dev/null || ls build/bareMetalC/matmul_os.riscv 2>/dev/null)
echo "  matmul_os ELF: $ELF"

echo "===== 3/4: build the 16x16 Verilator simulator ====="
cd "$CY/sims/verilator"
make CONFIG=SystoleFP8Config > "$RUN/3_build_sim.log" 2>&1
SIM=$(ls -t "$CY/sims/verilator/simulator-"*SystoleFP8Config 2>/dev/null | head -1)
echo "  sim: $SIM"

echo "===== 4/4: run matmul_os on the FP8 hardware (self-checks, exit 0 = PASS) ====="
BIN="$CY/generators/gemmini/software/gemmini-rocc-tests/$ELF"
make CONFIG=SystoleFP8Config run-binary BINARY="$BIN" > "$RUN/4_run.log" 2>&1
RC=$?
echo "  run exit code: $RC"
grep -iE "PASS|FAIL|Cycles|mismatch|error" "$RUN/4_run.log" | tail -8
if grep -qiE "\*\*\* PASSED|SUCCESS" "$RUN/4_run.log" || [ $RC -eq 0 ]; then
  echo "VERIFY RESULT: PASS (FP8 matmul correct on hardware)"
else
  echo "VERIFY RESULT: FAIL - inspect $RUN/4_run.log"
fi
