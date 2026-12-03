#!/bin/bash
# Decisive isolation experiment: does the STOCK FP16 Gemmini run mvin_mvout in the Systole
# SoC? If yes -> my FP8 edits broke it. If no -> FP Gemmini + this SoC is the problem.
set -o pipefail
CY=/home/sam/chipyard
D=/home/sam/Geetus2.0/Systole/runs/03-fp8-verify/debug
source /home/sam/miniforge3/etc/profile.d/conda.sh
conda activate "$CY/.conda-env"
cd "$CY" && source env.sh

echo "===== 1/4: build FP16acc sim (elaborate + Verilator) ====="
cd "$CY/sims/verilator"
make CONFIG=SystoleFP16accConfig > "$D/fp16acc_1_build.log" 2>&1
RC=$?
SIM=$(ls -t "$CY/sims/verilator/simulator-"*SystoleFP16accConfig 2>/dev/null | head -1)
echo "  build rc=$RC ; sim=$SIM"
echo "  header: $(grep -E '#define DIM|ELEM_T_EXP_BITS|typedef.*elem_t' $CY/generators/gemmini/software/gemmini-rocc-tests/include/gemmini_params.h | tr '\n' ' ')"
[ -z "$SIM" ] && { echo "STOCK FP16 BUILD FAILED - see fp16acc_1_build.log"; tail -5 "$D/fp16acc_1_build.log"; exit 1; }

echo "===== 2/4: rebuild test ELFs against FP16 header ====="
cd "$CY/generators/gemmini/software/gemmini-rocc-tests"
./build.sh bareMetalC > "$D/fp16acc_2_tests.log" 2>&1
echo "  build.sh rc=$?"

INI=$CY/generators/testchipip/src/main/resources/dramsim2_ini
run_one () {
  local T="$1" MAXC="$2"
  local ELF=$CY/generators/gemmini/software/gemmini-rocc-tests/build/bareMetalC/${T}-baremetal
  stdbuf -oL "$SIM" +permissive +dramsim +dramsim_ini_dir=$INI +max-cycles=$MAXC +permissive-off $ELF </dev/null > "$D/fp16acc_${T}.out" 2>&1
  echo "  [$T] $(grep -aiE 'PASSED|FAILED|timeout' "$D/fp16acc_${T}.out" | tail -1)"
}

echo "===== 3/4: run mvin_mvout (pure DMA) on FP16acc ====="
run_one mvin_mvout 1500000

echo "===== 4/4: run matmul_os on FP16acc ====="
run_one matmul_os 3000000

echo "===== VERDICT ====="
echo "FP16acc mvin_mvout: $(grep -aiE 'PASSED|FAILED|timeout' $D/fp16acc_mvin_mvout.out | tail -1)"
echo "FP16acc matmul_os : $(grep -aiE 'PASSED|FAILED|timeout' $D/fp16acc_matmul_os.out | tail -1)"
