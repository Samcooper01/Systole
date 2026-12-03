#!/bin/bash
# 2026-10-06 night (Sam: nothing guaranteed to fail, run autonomously). Patch 0015 (DMA ready from idle
# only) from verification to the real shell, each step gated on the one before:
#   1. wait for memory, elaborate + build SystoleAccCheckWriterConfig, run both check programs vs stock
#   2. identical -> regenerate the flagship, repartition, new shell closure
#   3. fake-abstract probe: floorplan + placement + placement timing gate
#   4. within limit -> SHELL_GO marker, wait for the macro chain's export, real shell through its gates
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; CH=/home/sam/chipyard-saturn; P15=$S/rtl/patches/0015-dma-registered-ready
O=$S/rtl/patches/0012-gemmini-scale-pipe/out; P=$P15/proofs; CFG=SystoleAccCheckWriterConfig; LOG=$C/overnight_writer.log
say(){ echo "$(date +%m-%d_%H:%M) $*" | tee -a $LOG; }
wait_mem(){ n=0; while :; do a=$(awk '/MemAvailable/ {print int($2/1024)}' /proc/meminfo); [ "$a" -ge "$1" ] && return; [ $((n % 15)) -eq 0 ] && say "waiting for ${1} MB (have ${a}) before $2"; n=$((n+1)); sleep 120; done; }
say "OVERNIGHT START"
# ---- 1. verification ----
wait_mem 14000 elaboration
source /home/sam/miniforge3/etc/profile.d/conda.sh; cd $CH && source env.sh >/dev/null 2>&1; export JAVA_HEAP_SIZE=6G
cd $CH/sims/verilator
say "elab start"; make CONFIG=$CFG verilog > $P/elab.log 2>&1; rc=$?; say "elab end rc=$rc"
[ $rc -eq 0 ] || { sed 's/\x1b\[[0-9;]*m//g' $P/elab.log | grep -E '\[error\]|error:' | grep -v 'error-device\|error0' | head -6 | tee -a $LOG; say "STOP: elaboration failed"; exit 1; }
grep -c 'registered_ready\|state_machine_ready' $CH/sims/verilator/generated-src/chipyard.harness.TestHarness.$CFG/gen-collateral/StreamWriter.sv >> $LOG 2>&1
say "build start"; make CONFIG=$CFG -j4 > $P/build.log 2>&1; rc=$?; say "build end rc=$rc"
[ -x $CH/sims/verilator/simulator-chipyard.harness-$CFG ] || { say "STOP: no simulator"; exit 1; }
say "checks start (two programs in parallel, ~85 min)"
bash $S/rtl/patches/0012-gemmini-scale-pipe/proofs/run_one.sh $CFG scale_check 10800 &
bash $S/rtl/patches/0012-gemmini-scale-pipe/proofs/run_one.sh $CFG acc_accumulate_check 10800 &
wait
w(){ grep -E '^(SPAD|ACC) ' $1 | grep -v 'CHECK DONE'; }
w $O/scale_check.$CFG.long.out > $P/scale_check.writer.words; w $O/acc_accumulate_check.$CFG.long.out > $P/acc_accumulate_check.writer.words
cp $O/sc.stock_parallel.words $P/scale_check.stock.words; w $O/acc_accumulate_check.SystoleAccCheckStockConfig.long.out > $P/acc_accumulate_check.stock.words
ok=0
for t in scale_check acc_accumulate_check; do
  if [ -s $P/$t.writer.words ] && cmp -s $P/$t.writer.words $P/$t.stock.words; then say "$t: WRITER vs STOCK IDENTICAL ($(wc -w < $P/$t.writer.words) words)"; ok=$((ok+1)); else say "$t: DIFFER or incomplete"; diff $P/$t.writer.words $P/$t.stock.words | head -3 | cut -c1-140 | tee -a $LOG; fi
done
[ $ok -eq 2 ] || { say "STOP: verification did not pass twice"; exit 1; }
# ---- 2. flagship + partition + closures ----
say "regenerate + repartition"; bash $C/partition_v2.sh > $C/partition_v2.log 2>&1; grep -q 'PARTITION V2 END' $C/partition_v2.log || { say "STOP: partition failed"; tail -4 $C/partition_v2.log | tee -a $LOG; exit 1; }
grep -E 'ports|closure' $C/partition_v2.log | tee -a $LOG
# ---- 3. fake-abstract probe ----
wait_mem 12000 probe
say "probe start (fake abstract, patched shell)"; bash $C/shell_probe_fake.sh > $C/shell_probe_fake.log 2>&1
grep -E 'VERDICT|PLACE_R2R' $C/shell_probe_fake.log | head -4 | cut -c1-200 | tee -a $LOG
grep -q 'within limit' $C/shell_probe_fake.log || { say "STOP: the probe's placement is beyond the limit; the walls are in shell_probe_fake.log"; exit 2; }
# ---- 4. the real shell ----
touch $C/SHELL_GO; say "SHELL_GO: probe passed"
until grep -qE 'CHAIN V2 END|macro v2 build failed|STOPPED AT THE MACRO GATE|export produced no' $C/accsub_v2_chain.log 2>/dev/null; do sleep 300; done
grep -qE 'macro gate passed' $C/accsub_v2_chain.log || { say "STOP: the macro chain did not pass its gate; see accsub_v2_chain.log"; exit 1; }
A=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem; [ -f $A/results/asap7/AccumulatorSubsystem/base/AccumulatorSubsystem_coarse.lef ] || { say "STOP: no exported abstract"; exit 1; }
wait_mem 12000 shell
say "real shell start"; PARK_TAG=1007_writer bash $C/shell_only_chain.sh > $C/shell_only_chain.log 2>&1
grep -E 'Scratchpad/shell:|VERDICT|router pin gate' $C/shell_build_v2.log | tee -a $LOG
say "OVERNIGHT END"
