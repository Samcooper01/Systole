#!/bin/bash
# Re-check patch 0008 (split-multiplier FMA pipe) against the RTL in the tree.
#   1. co-simulation, per width (FP64 e11s53, FP32 e8s24, FP16 e5s11): the stock latency-2 pipe in
#      original/ against the latency-3 split pipe in the tree, same inputs every cycle, every output
#      bit compared for every valid input (the split pipe answers one cycle later); operands cover
#      zero / infinity / NaN / subnormal / finite classes, every op code and rounding-mode code,
#      with validin every cycle and with random validin
#   2. if the Verilator model of SystoleFPUCheckConfig exists in the Chipyard checkout: the
#      riscv-tests rv64uf / rv64ud suites and the vector FMA check (proofs/vfma_check.c, Saturn's
#      shared use of this FPU), all of which must pass
# Usage: verify.sh [cycles per run, default 20000] [--no-sim]
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); RTL=$(cd "$HERE/../../.." && pwd); ORIG=$HERE/../original
STEPS=${1:-20000}; NOSIM=${2:-}; W=$(mktemp -d); trap 'rm -rf $W' EXIT; fail=0
CY=/home/sam/chipyard-saturn
for spec in "11 53 core/fpu" "8 24 core/fpu" "5 11 gemmini/systolic"; do set -- $spec; e=$1; s=$2; libdir=$RTL/soc/$3
  NEW=$(find $RTL/soc -name "MulAddRecFNPipe_l3_e${e}_s${s}.sv" | head -1)
  [ -n "$NEW" ] || { echo "FAIL  MulAddRecFNPipe_l3_e${e}_s${s}.sv not in the tree"; fail=1; continue; }
  # -y resolves the shared preMul / postMul / rounding submodules (unchanged by this patch) by module name
  iverilog -g2012 -DRANDOMIZE_REG_INIT -DRANDOM=0 -DOLD=MulAddRecFNPipe_l2_e${e}_s${s} -DNEW=MulAddRecFNPipe_l3_e${e}_s${s} \
    '-DNEWEXTRA=, .io_validout()' -P tb.EXPW=$e -P tb.SIGW=$s -y $RTL/soc/core/fpu -y $libdir -Y .sv \
    -o $W/e$e.vvp $HERE/fma_cosim_tb.sv $ORIG/MulAddRecFNPipe_l2_e${e}_s${s}.sv $NEW 2>$W/e$e.err \
    || { echo "FAIL  compile e${e}s${s}: $(grep -vi warn $W/e$e.err | head -2)"; fail=1; continue; }
  for run in "1 0" "2 0" "3 1"; do set -- $run
    r=$(timeout 3000 vvp -n $W/e$e.vvp +seed=$1 +steps=$STEPS +sparse=$2 | grep -E 'COSIM|MISMATCH' | tail -1)
    echo "      e${e}s${s} $([ $2 = 1 ] && echo sparse || echo dense ) $r"; echo "$r" | grep -q ', 0 errors' || fail=1
  done
done
[ $fail = 0 ] && echo "PASS  co-simulation, three widths x 3 runs x $STEPS cycles" || echo "FAIL  co-simulation"
SIM=$CY/sims/verilator/simulator-chipyard.harness-SystoleFPUCheckConfig
if [ "$NOSIM" != "--no-sim" ] && [ -x $SIM ]; then
  # conda's shell hooks are not clean under set -u
  set +u; source /home/sam/miniforge3/etc/profile.d/conda.sh; ( cd $CY && source env.sh >/dev/null 2>&1
    ISA=$RISCV/riscv64-unknown-elf/share/riscv-tests/isa
    BINS=$(ls $ISA/rv64uf-p-* $ISA/rv64ud-p-* | grep -v '\.dump$' | tr '\n' ' ')
    cd sims/verilator && make CONFIG=SystoleFPUCheckConfig -j8 run-binaries BINARIES="$BINS" >$W/isa.log 2>&1
    n=$(ls $ISA/rv64uf-p-* $ISA/rv64ud-p-* | grep -vc '\.dump$'); p=$(grep -la 'PASSED' output/chipyard.harness.TestHarness.SystoleFPUCheckConfig/rv64u[fd]-p-*.out output/chipyard.harness.TestHarness.SystoleFPUCheckConfig/rv64u[fd]-p-*.log 2>/dev/null | sed 's/\.\(out\|log\)$//' | sort -u | wc -l)
    [ "$p" = "$n" ] && echo "PASS  riscv-tests rv64uf + rv64ud: $p / $n" || { echo "FAIL  riscv-tests: $p / $n passed"; exit 1; }
    riscv64-unknown-elf-gcc -march=rv64gcv_zfh_zvfh -mabi=lp64d -mcmodel=medany -O2 -fno-common -fno-builtin-printf \
      -specs=htif_nano.specs -T $CY/tests/htif.ld -o $W/vfma_check.riscv $HERE/vfma_check.c || exit 1
    make CONFIG=SystoleFPUCheckConfig run-binary BINARY=$W/vfma_check.riscv >$W/vfma.log 2>&1
    r=$(grep -ah 'VFMA CHECK' output/chipyard.harness.TestHarness.SystoleFPUCheckConfig/vfma_check.out output/chipyard.harness.TestHarness.SystoleFPUCheckConfig/vfma_check.log 2>/dev/null | head -1)
    echo "$r" | grep -q 'PASS' && echo "PASS  vector FMA through the shared FPU: $r" || { echo "FAIL  vector FMA check: $r"; exit 1; } ) || fail=1
else
  echo "SKIP  Verilator checks (no simulator at $SIM or --no-sim)"
fi
[ $fail = 0 ] && echo "PASS" || echo "FAIL"
exit $fail
