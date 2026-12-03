#!/bin/bash
# 2026-10-07 (Sam: nothing guaranteed to fail, run autonomously). Patches 0016 (accumulator read request
# queue in the macro) + 0017 (DMA writer request queue in the shell) + macro pin plan v3 + shell
# floorplan v3, from verification to the fake-abstract probe:
#   1. elaborate + build SystoleAccCheckBoundaryConfig; both check programs vs stock in the background
#   2. regenerate the flagship, repartition (new boundary), derive the closures
#   3. fake abstract v3 from the new port list (timing model pins renamed if the boundary moved)
#   4. shell floorplan v3 (bands, die pins per partner), probe: floorplan + placement + timing gate
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; CH=/home/sam/chipyard-saturn
P10=$S/rtl/patches/0010-scratchpad-partition; P16=$S/rtl/patches/0016-acc-read-req-registered; P17=$S/rtl/patches/0017-dma-writer-req-registered
O=$S/rtl/patches/0012-gemmini-scale-pipe/out; CFG=SystoleAccCheckBoundaryConfig; LOG=$C/boundary_chain.log
FA=$S/flow/_probe/accsub_fake_abs_v3; OLDABS=$S/flow/_probe/accsub_fake_abs; T=$S/flow/_probe/Scratchpad_fake
say(){ echo "$(date +%m-%d_%H:%M) $*" | tee -a $LOG; }
say "BOUNDARY CHAIN START"
# ---- 1. check model ----
source /home/sam/miniforge3/etc/profile.d/conda.sh; cd $CH && source env.sh >/dev/null 2>&1; export JAVA_HEAP_SIZE=6G
cd $CH/sims/verilator
say "elab start"; make CONFIG=$CFG verilog > $P16/proofs/elab.log 2>&1; rc=$?; say "elab end rc=$rc"
[ $rc -eq 0 ] || { sed 's/\x1b\[[0-9;]*m//g' $P16/proofs/elab.log | grep -E '\[error\]|error:' | grep -v 'error-device\|error0' | head -8 | tee -a $LOG; say "STOP: elaboration failed"; exit 1; }
G=$CH/sims/verilator/generated-src/chipyard.harness.TestHarness.$CFG/gen-collateral
say "collateral: read_req queue in AccumulatorMem: $(grep -c 'read_req_q\|Queue2_AccumulatorReadReq' $G/AccumulatorMem.sv 2>/dev/null); writer_req_q in Scratchpad: $(grep -c 'writer_req_q' $G/Scratchpad.sv 2>/dev/null)"
say "build start"; make CONFIG=$CFG -j4 > $P16/proofs/build.log 2>&1; rc=$?; say "build end rc=$rc"
[ -x $CH/sims/verilator/simulator-chipyard.harness-$CFG ] || { say "STOP: no simulator"; exit 1; }
say "checks start in the background (two programs in parallel, ~85 min)"
( bash $S/rtl/patches/0012-gemmini-scale-pipe/proofs/run_one.sh $CFG scale_check 10800 &
  bash $S/rtl/patches/0012-gemmini-scale-pipe/proofs/run_one.sh $CFG acc_accumulate_check 10800 &
  wait
  w(){ grep -E '^(SPAD|ACC) ' $1 | grep -v 'CHECK DONE'; }
  w $O/scale_check.$CFG.long.out > $P16/proofs/scale_check.boundary.words; w $O/acc_accumulate_check.$CFG.long.out > $P16/proofs/acc_accumulate_check.boundary.words
  cp $O/sc.stock_parallel.words $P16/proofs/scale_check.stock.words; w $O/acc_accumulate_check.SystoleAccCheckStockConfig.long.out > $P16/proofs/acc_accumulate_check.stock.words
  ok=0
  for t in scale_check acc_accumulate_check; do
    if [ -s $P16/proofs/$t.boundary.words ] && cmp -s $P16/proofs/$t.boundary.words $P16/proofs/$t.stock.words; then say "VERIFY $t: BOUNDARY (0016+0017) vs STOCK IDENTICAL ($(wc -w < $P16/proofs/$t.boundary.words) words)"; ok=$((ok+1))
    else say "VERIFY $t: DIFFER or incomplete"; diff $P16/proofs/$t.boundary.words $P16/proofs/$t.stock.words | head -3 | cut -c1-140 | tee -a $LOG; fi
  done
  cp $P16/proofs/*.words $P17/proofs/ 2>/dev/null
  [ $ok -eq 2 ] && say "VERIFY PASSED" || say "VERIFY FAILED"
) > $P16/proofs/verify.log 2>&1 &
# ---- 2. flagship + partition ----
say "regenerate + repartition"; bash $C/partition_v2.sh > $C/partition_v3.log 2>&1; grep -q 'PARTITION V2 END' $C/partition_v3.log || { say "STOP: partition failed"; tail -4 $C/partition_v3.log | tee -a $LOG; exit 1; }
grep -E 'ports|closure|FLAGSHIP' $C/partition_v3.log | tee -a $LOG
# ---- 3. fake abstract v3 ----
rm -f $FA/*; cp $OLDABS/AccumulatorSubsystem_coarse.lef $FA/AccumulatorSubsystem_coarse_1015.lef; ln -sf $(readlink -f $OLDABS/6_final.gds) $FA/6_final.gds
if diff <(grep -E '^\s*(input|output)' $C/AccumulatorSubsystem_bb_0015_partition.v | sort) <(grep -E '^\s*(input|output)' $P10/AccumulatorSubsystem_bb.v | sort) > $C/boundary_port_diff.txt; then
  say "boundary port names unchanged; timing models reused as they are"; for c in ss tt ff; do ln -sf $(readlink -f $OLDABS/AccumulatorSubsystem_$c.lib) $FA/AccumulatorSubsystem_$c.lib; done
else
  say "boundary port names moved ($(grep -c '^[<>]' $C/boundary_port_diff.txt) lines); renaming the timing models' pins"
  for c in ss tt ff; do python3 $S/tools/rename_lib_pins.py $C/AccumulatorSubsystem_0015_partition.v $P10/AccumulatorSubsystem.v $(readlink -f $OLDABS/AccumulatorSubsystem_$c.lib) $FA/AccumulatorSubsystem_$c.lib 2>&1 | tail -3 | tee -a $LOG; done
  grep -q 'without a lib pin: 0;' $LOG || say "WARNING: some new pins have no timing arcs"
fi
python3 $S/tools/fake_abstract.py $FA/AccumulatorSubsystem_coarse_1015.lef $FA/AccumulatorSubsystem_coarse.lef 1.0 $P10/AccumulatorSubsystem_bb.v 2>&1 | tee -a $LOG
# ---- 4. shell floorplan v3 + probe ----
OLD=$S/flow/_superseded/Scratchpad_fake_1007_v2probe; mkdir -p $OLD; for x in results logs reports objects run.log; do [ -e $T/$x ] && mv $T/$x $OLD/; done
cp $C/shell_files_v2.f $T/files.f
sed -i "s#^ACC_ABS = .*#ACC_ABS = $FA#" $T/config.mk
/usr/bin/python3 $S/tools/gen_shell_floorplan_v3.py /home/sam/eda/srams_systole/mem_ext/mem_ext.lef $FA/AccumulatorSubsystem_coarse.lef $T 150 150 100 | tee -a $LOG
: > $T/run.log
say "probe start (fake abstract v3, floorplan v3, patched shell)"; bash $C/shell_probe_fake.sh > $C/shell_probe_fake_v3.log 2>&1
grep -E 'VERDICT|PLACE_R2R' $C/shell_probe_fake_v3.log | head -6 | cut -c1-200 | tee -a $LOG
grep -q 'within limit' $C/shell_probe_fake_v3.log && say "PROBE PASSED: shell placement within the limit" || say "PROBE STOP: beyond the limit; walls in shell_probe_fake_v3.log"
say "BOUNDARY CHAIN END (verification result lands in $P16/proofs/verify.log and this log)"
