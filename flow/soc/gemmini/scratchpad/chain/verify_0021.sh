#!/bin/bash
# 2026-10-21: patch 0021 (scratchpad bank write registered) with 0019, 0020 off, vs the stock words.
S=/home/sam/Geetus2.0/Systole; CH=/home/sam/chipyard-saturn; CFG=SystoleAccCheckWriteRegConfig
P=$S/rtl/patches/0021-spad-write-registered/proofs; O=$S/rtl/patches/0012-gemmini-scale-pipe/out; LOG=$S/flow/soc/gemmini/scratchpad/chain/patch0021.log
say(){ echo "$(date +%m-%d_%H:%M) $*" | tee -a $LOG; }
source /home/sam/miniforge3/etc/profile.d/conda.sh; cd $CH && source env.sh >/dev/null 2>&1; export JAVA_HEAP_SIZE=6G
cd $CH/sims/verilator
say "0021 elab start"; make CONFIG=$CFG verilog > $P/elab.log 2>&1; rc=$?; say "0021 elab end rc=$rc"
[ $rc -eq 0 ] || { sed 's/\x1b\[[0-9;]*m//g' $P/elab.log | grep -E '\[error\]|error:' | grep -v 'error-device\|error0' | head -6 | tee -a $LOG; exit 1; }
say "0021 build start"; make CONFIG=$CFG -j4 > $P/build.log 2>&1; say "0021 build end rc=$?"
[ -x $CH/sims/verilator/simulator-chipyard.harness-$CFG ] || { say "0021 STOP: no simulator"; exit 1; }
say "0021 checks start (~85 min)"
bash $S/rtl/patches/0012-gemmini-scale-pipe/proofs/run_one.sh $CFG scale_check 10800 &
bash $S/rtl/patches/0012-gemmini-scale-pipe/proofs/run_one.sh $CFG acc_accumulate_check 10800 &
wait
w(){ grep -E '^(SPAD|ACC) ' $1 | grep -v 'CHECK DONE'; }
w $O/scale_check.$CFG.long.out > $P/scale_check.writereg.words; w $O/acc_accumulate_check.$CFG.long.out > $P/acc_accumulate_check.writereg.words
cp $O/sc.stock_parallel.words $P/scale_check.stock.words; w $O/acc_accumulate_check.SystoleAccCheckStockConfig.long.out > $P/acc_accumulate_check.stock.words
ok=0; for t in scale_check acc_accumulate_check; do
  if [ -s $P/$t.writereg.words ] && cmp -s $P/$t.writereg.words $P/$t.stock.words; then say "VERIFY 0021 $t: IDENTICAL to stock ($(wc -w < $P/$t.writereg.words) words)"; ok=$((ok+1)); else say "VERIFY 0021 $t: DIFFER or incomplete"; diff $P/$t.writereg.words $P/$t.stock.words | head -3 | cut -c1-140 | tee -a $LOG; fi; done
[ $ok -eq 2 ] && say "VERIFY 0021 PASSED" || say "VERIFY 0021 FAILED"
