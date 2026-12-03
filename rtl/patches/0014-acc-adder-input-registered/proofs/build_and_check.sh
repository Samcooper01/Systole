#!/bin/bash
# Patch 0014 verification: build SystoleAccCheckAdderInConfig (patches 0011-0014, accumulator latency 5)
# and run scale_check + acc_accumulate_check on it, in parallel, against the stock words already on
# disk (/home/sam/Geetus2.0/Systole/rtl/patches/0012-gemmini-scale-pipe/out/sc.stock_parallel.words, acc_accumulate_check.SystoleAccCheckStockConfig.long.out).
CH=/home/sam/chipyard-saturn; O=/home/sam/Geetus2.0/Systole/rtl/patches/0012-gemmini-scale-pipe/out; P=/home/sam/Geetus2.0/Systole/rtl/patches/0014-acc-adder-input-registered/proofs; CFG=SystoleAccCheckAdderInConfig
source /home/sam/miniforge3/etc/profile.d/conda.sh; cd $CH && source env.sh >/dev/null 2>&1; export JAVA_HEAP_SIZE=6G
cd $CH/sims/verilator
echo "ELAB START $(date)"; make CONFIG=$CFG verilog > $P/elab.log 2>&1; echo "ELAB END rc=$? $(date)"
sed 's/\x1b\[[0-9;]*m//g' $P/elab.log | grep -E '\[error\]|error:' | grep -v 'error-device|error0' | head -6
echo "BUILD START $(date)"; make CONFIG=$CFG -j8 > $P/build.log 2>&1; echo "BUILD END rc=$? $(date)"
[ -x $CH/sims/verilator/simulator-chipyard.harness-$CFG ] || { echo "no simulator"; exit 1; }
bash /home/sam/Geetus2.0/Systole/rtl/patches/0012-gemmini-scale-pipe/proofs/run_one.sh $CFG scale_check 10800 &
bash /home/sam/Geetus2.0/Systole/rtl/patches/0012-gemmini-scale-pipe/proofs/run_one.sh $CFG acc_accumulate_check 10800 &
wait
w(){ grep -E '^(SPAD|ACC) ' $1 | grep -v 'CHECK DONE'; }
w $O/scale_check.$CFG.long.out > $P/scale_check.adderin.words; w $O/acc_accumulate_check.$CFG.long.out > $P/acc_accumulate_check.adderin.words
cp $O/sc.stock_parallel.words $P/scale_check.stock.words 2>/dev/null; w $O/acc_accumulate_check.SystoleAccCheckStockConfig.long.out > $P/acc_accumulate_check.stock.words
for t in scale_check acc_accumulate_check; do grep -E 'CHECK DONE' $O/$t.$CFG.long.out | tail -1; if cmp -s $P/$t.adderin.words $P/$t.stock.words; then echo "$t: ADDER-IN vs STOCK IDENTICAL ($(wc -w < $P/$t.adderin.words) words)"; else echo "$t: DIFFER"; diff $P/$t.adderin.words $P/$t.stock.words | head -4 | cut -c1-160; fi; done
echo "PATCH 0014 CHECK DONE $(date)"
