#!/bin/bash
# Fallback verification (2026-10-05): build the check model with the REGISTERED accumulator
# read-response queue (SystoleAccCheckRegRespConfig: patches 0011 + 0012 + acc_read_resp_registered)
# and run the scale and accumulate checks on it; its printed words must equal the stock model's
# (out/<test>.stock.words from run_scale_check.sh). Memory-frugal on purpose: 4 GB Java heap, -j6.
# The test binaries are NOT rebuilt (they were built for the 16-column check model on 2026-09-27).
CHIPYARD=${CHIPYARD:-/home/sam/chipyard-saturn}; OUT=/home/sam/Geetus2.0/Systole/rtl/patches/0012-gemmini-scale-pipe/out
source /home/sam/miniforge3/etc/profile.d/conda.sh; cd "$CHIPYARD" && source env.sh >/dev/null 2>&1
export JAVA_HEAP_SIZE=4G; CFG=SystoleAccCheckRegRespConfig
cd "$CHIPYARD/sims/verilator"
echo "REGRESP ELAB START $(date)"; make CONFIG=$CFG verilog > "$OUT/regresp_elab.log" 2>&1; echo "REGRESP ELAB END rc=$? $(date)"
sed 's/\x1b\[[0-9;]*m//g' "$OUT/regresp_elab.log" | grep -E '\[error\]|error:' | grep -v 'error-device\|error0' | head -6
grep -c 'Queue2_AccumulatorReadResp\|Queue2_AccumulatorReadResp' "$CHIPYARD/sims/verilator/generated-src/chipyard.harness.TestHarness.$CFG/gen-collateral/AccumulatorMem.sv" 2>/dev/null | sed 's/^/two-entry read-response queue instances in AccumulatorMem.sv: /'
echo "REGRESP BUILD START $(date)"; make CONFIG=$CFG -j6 > "$OUT/regresp_build.log" 2>&1; echo "REGRESP BUILD END rc=$? $(date)"
SIM=$CHIPYARD/sims/verilator/simulator-chipyard.harness-$CFG; [ -x $SIM ] || { echo "no simulator"; exit 1; }
FLAGS="+permissive +dramsim +dramsim_ini_dir=$CHIPYARD/generators/testchipip/src/main/resources/dramsim2_ini +max-cycles=40000000 +permissive-off"
TESTS=$CHIPYARD/generators/gemmini/software/gemmini-rocc-tests/build/bareMetalC; rc=0
for t in scale_check acc_accumulate_check; do
  echo "RUN $t on $CFG $(date +%H:%M:%S)"
  timeout 3600 $SIM $FLAGS $TESTS/$t-baremetal </dev/null > "$OUT/$t.$CFG.out" 2> "$OUT/$t.$CFG.err"; echo "  rc=$? $(grep -E 'CHECK DONE' "$OUT/$t.$CFG.out" | tail -1)"
  grep -E '^(SPAD|ACC) ' "$OUT/$t.$CFG.out" > "$OUT/$t.regresp.words"
  if [ -s "$OUT/$t.stock.words" ] && cmp -s "$OUT/$t.regresp.words" "$OUT/$t.stock.words"; then echo "$t: registered-queue vs stock IDENTICAL ($(wc -w < "$OUT/$t.regresp.words") words)"
  else echo "$t: registered-queue vs stock DIFFER or no stock reference"; diff "$OUT/$t.regresp.words" "$OUT/$t.stock.words" 2>&1 | head -4 | cut -c1-160; rc=1; fi
done
echo "REGRESP CHECK DONE rc=$rc $(date)"
