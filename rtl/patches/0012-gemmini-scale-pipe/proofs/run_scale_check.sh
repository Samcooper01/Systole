#!/bin/bash
# Patch 0012 regression: run the scale-path check (and patch 0011's accumulate check) on the staged
# model (SystoleAccCheckConfig, built with the patch) and on the stock model (SystoleAccCheckStockConfig,
# built with the Gemmini edits stashed on 2026-09-26: stock adder and stock scalers), and diff the
# printed words. Both binaries are invoked directly (never `make run-binary`).
#   CHIPYARD=/path/to/chipyard-saturn ./run_scale_check.sh [outdir]
HERE=$(cd "$(dirname "$0")" && pwd); CHIPYARD=${CHIPYARD:-/home/sam/chipyard-saturn}; OUT=${1:-$HERE/../out}; mkdir -p "$OUT"
source /home/sam/miniforge3/etc/profile.d/conda.sh; cd "$CHIPYARD" && source env.sh >/dev/null 2>&1
SV=$CHIPYARD/sims/verilator
FLAGS="+permissive +dramsim +dramsim_ini_dir=$CHIPYARD/generators/testchipip/src/main/resources/dramsim2_ini +max-cycles=40000000 +permissive-off"
TESTS=$CHIPYARD/generators/gemmini/software/gemmini-rocc-tests/build/bareMetalC
rc=0
for t in scale_check acc_accumulate_check; do
  for cfg in SystoleAccCheckConfig SystoleAccCheckStockConfig; do
    echo "RUN $t on $cfg $(date +%H:%M:%S)"
    timeout 3600 $SV/simulator-chipyard.harness-$cfg $FLAGS $TESTS/$t-baremetal </dev/null > "$OUT/$t.$cfg.out" 2> "$OUT/$t.$cfg.err"
    echo "  rc=$? $(grep -E 'CHECK DONE' "$OUT/$t.$cfg.out" | tail -1)"
    grep -E 'Assertion failed|MISMATCH' "$OUT/$t.$cfg.out" "$OUT/$t.$cfg.err" | head -3
  done
  grep -E '^(SPAD|ACC) ' "$OUT/$t.SystoleAccCheckConfig.out" > "$OUT/$t.patched.words"
  grep -E '^(SPAD|ACC) ' "$OUT/$t.SystoleAccCheckStockConfig.out" > "$OUT/$t.stock.words"
  if cmp -s "$OUT/$t.patched.words" "$OUT/$t.stock.words"; then echo "$t: patched vs stock IDENTICAL ($(wc -l < "$OUT/$t.patched.words") lines, $(wc -w < "$OUT/$t.patched.words") words)"
  else echo "$t: patched vs stock DIFFER"; diff "$OUT/$t.patched.words" "$OUT/$t.stock.words" | head -6 | cut -c1-160; rc=1; fi
done
echo "SCALE CHECK RUN DONE rc=$rc $(date)"
