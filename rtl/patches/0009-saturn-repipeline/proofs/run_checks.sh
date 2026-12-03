#!/bin/bash
# Patch 0009 regression: elaborate and build the Verilator model of SystoleFPUCheckConfig (Rocket +
# Saturn with the flagship's vector parameters), then run riscv-tests rv64uf / rv64ud and every check
# program in this directory by invoking the simulator binary directly. `make run-binary` is avoided on
# purpose: it silently re-elaborates and rebuilds the model when a Chisel source changed.
#
#   CHIPYARD=/path/to/chipyard-saturn ./run_checks.sh [outdir]
#
# Each check prints one "<NAME> CHECK: N checks, E errors: PASS|FAIL" line (vcpop_mini prints its
# two counts); any MISMATCH or "Assertion failed" line is a failure.
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
CHIPYARD=${CHIPYARD:-/home/sam/chipyard-saturn}
OUT=${1:-$HERE/out}; mkdir -p "$OUT"
source /home/sam/miniforge3/etc/profile.d/conda.sh; cd "$CHIPYARD" && source env.sh >/dev/null 2>&1

cd "$CHIPYARD/sims/verilator"
echo "ELAB START $(date)"; make CONFIG=SystoleFPUCheckConfig verilog > "$OUT/elab.log" 2>&1; echo "ELAB END rc=$? $(date)"
sed 's/\x1b\[[0-9;]*m//g' "$OUT/elab.log" | grep -E '\[error\]|Error:' | head -8
echo "BUILD START $(date)"; make CONFIG=SystoleFPUCheckConfig -j16 > "$OUT/build.log" 2>&1; echo "BUILD END rc=$? $(date)"
SIM="$CHIPYARD/sims/verilator/simulator-chipyard.harness-SystoleFPUCheckConfig"
FLAGS="+permissive +dramsim +dramsim_ini_dir=$CHIPYARD/generators/testchipip/src/main/resources/dramsim2_ini +max-cycles=20000000 +permissive-off"

# the check programs
CFLAGS="-march=rv64gcv_zfh_zvfh -mabi=lp64d -mcmodel=medany -O2 -fno-common -fno-builtin-printf -specs=htif_nano.specs -T $CHIPYARD/tests/htif.ld"
for c in "$HERE"/*.c; do t=$(basename "$c" .c); riscv64-unknown-elf-gcc $CFLAGS -o "$OUT/$t.riscv" "$c" -lm 2>&1 | grep -E 'error' ; done

ISA=$RISCV/riscv64-unknown-elf/share/riscv-tests/isa; pass=0; n=0
for b in $(ls $ISA/rv64uf-p-* $ISA/rv64ud-p-* | grep -v '\.dump$'); do n=$((n+1)); $SIM $FLAGS $b </dev/null > "$OUT/isa_$(basename $b).out" 2>/dev/null && pass=$((pass+1)); done
echo "riscv-tests passed: $pass / $n"
for t in vcpop_mini vsat_check vperm_check vfma_check vint_check vmem_check vdiv_check vfcmp_check; do
  $SIM $FLAGS "$OUT/$t.riscv" </dev/null > "$OUT/direct_$t.out" 2>&1
  grep -aE 'CHECK:|CHECKSUM|MISMATCH|vfirst=|vcpop=|Assertion failed' "$OUT/direct_$t.out" | head -12
done
echo "BATCH END $(date)"
