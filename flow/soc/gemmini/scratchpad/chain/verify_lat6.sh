#!/bin/bash
# 2026-10-07: check model with patches 0011-0017 and acc_latency 6 vs the stock words (both programs).
S=/home/sam/Geetus2.0/Systole; CH=/home/sam/chipyard-saturn; CFG=SystoleAccCheckLat6Config
P=$S/rtl/patches/0016-acc-read-req-registered/proofs/lat6; O=$S/rtl/patches/0012-gemmini-scale-pipe/out; LOG=$S/flow/soc/gemmini/scratchpad/chain/boundary_chain.log
say(){ echo "$(date +%m-%d_%H:%M) $*" | tee -a $LOG; }
source /home/sam/miniforge3/etc/profile.d/conda.sh; cd $CH && source env.sh >/dev/null 2>&1; export JAVA_HEAP_SIZE=6G
cd $CH/sims/verilator
say "lat6 elab start"; make CONFIG=$CFG verilog > $P/elab.log 2>&1; rc=$?; say "lat6 elab end rc=$rc"
[ $rc -eq 0 ] || { sed 's/\x1b\[[0-9;]*m//g' $P/elab.log | grep -E '\[error\]|error:' | grep -v 'error-device\|error0' | head -6 | tee -a $LOG; exit 1; }
say "lat6 build start"; make CONFIG=$CFG -j4 > $P/build.log 2>&1; say "lat6 build end rc=$?"
[ -x $CH/sims/verilator/simulator-chipyard.harness-$CFG ] || { say "lat6 STOP: no simulator"; exit 1; }
say "lat6 checks start (~85 min)"
bash $S/rtl/patches/0012-gemmini-scale-pipe/proofs/run_one.sh $CFG scale_check 10800 &
bash $S/rtl/patches/0012-gemmini-scale-pipe/proofs/run_one.sh $CFG acc_accumulate_check 10800 &
wait
w(){ grep -E '^(SPAD|ACC) ' $1 | grep -v 'CHECK DONE'; }
w $O/scale_check.$CFG.long.out > $P/scale_check.lat6.words; w $O/acc_accumulate_check.$CFG.long.out > $P/acc_accumulate_check.lat6.words
cp $O/sc.stock_parallel.words $P/scale_check.stock.words; w $O/acc_accumulate_check.SystoleAccCheckStockConfig.long.out > $P/acc_accumulate_check.stock.words
ok=0; for t in scale_check acc_accumulate_check; do
  if [ -s $P/$t.lat6.words ] && cmp -s $P/$t.lat6.words $P/$t.stock.words; then say "VERIFY LAT6 $t: IDENTICAL to stock ($(wc -w < $P/$t.lat6.words) words)"; ok=$((ok+1)); else say "VERIFY LAT6 $t: DIFFER or incomplete"; diff $P/$t.lat6.words $P/$t.stock.words | head -3 | cut -c1-140 | tee -a $LOG; fi; done
[ $ok -eq 2 ] && say "VERIFY LAT6 PASSED" || say "VERIFY LAT6 FAILED"
