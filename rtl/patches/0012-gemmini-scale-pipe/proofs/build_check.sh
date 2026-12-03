#!/bin/bash
# Patch 0012: elaborate and build the Verilator model of SystoleAccCheckConfig (Rocket + the FP8
# Gemmini at 16x16: the flagship's accumulator, scalers and DMA) with the patch applied, then rebuild
# gemmini-rocc-tests against the header that elaboration wrote. `make run-binary` is avoided on
# purpose (it silently re-elaborates when a Chisel source changed).
#   CHIPYARD=/path/to/chipyard-saturn ./build_check.sh [outdir]
# (no set -u: chipyard's env.sh references an unbound variable and would abort the script silently)
HERE=$(cd "$(dirname "$0")" && pwd); CHIPYARD=${CHIPYARD:-/home/sam/chipyard-saturn}; OUT=${1:-$HERE/../out}; mkdir -p "$OUT"
source /home/sam/miniforge3/etc/profile.d/conda.sh; cd "$CHIPYARD" && source env.sh >/dev/null 2>&1
cd "$CHIPYARD/sims/verilator"
echo "ELAB START $(date)"; make CONFIG=SystoleAccCheckConfig verilog > "$OUT/elab.log" 2>&1; echo "ELAB END rc=$? $(date)"
sed 's/\x1b\[[0-9;]*m//g' "$OUT/elab.log" | grep -E '\[error\]|Error:|Exception' | head -12
grep -q 'FloatScaleStages\|ScalePayload' "$CHIPYARD/sims/verilator/generated-src/chipyard.harness.TestHarness.SystoleAccCheckConfig/gen-collateral/AccumulatorScale.sv" 2>/dev/null && echo "staged scaler present in AccumulatorScale.sv" || echo "WARNING: staged scaler NOT found in AccumulatorScale.sv"
echo "BUILD START $(date)"; make CONFIG=SystoleAccCheckConfig -j16 > "$OUT/build.log" 2>&1; echo "BUILD END rc=$? $(date)"
ls -la --time-style=+%m-%d_%H:%M "$CHIPYARD/sims/verilator/simulator-chipyard.harness-SystoleAccCheckConfig" | awk '{print "simulator", $6, $7, $5}'
echo "TESTS START $(date)"; (cd "$CHIPYARD/generators/gemmini/software/gemmini-rocc-tests" && grep -m1 'define DIM' include/gemmini_params.h && ./build.sh > "$OUT/tests_build.log" 2>&1; echo "tests build rc=$?"); echo "TESTS END $(date)"
echo "CHECK BUILD DONE $(date)"
