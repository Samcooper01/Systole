#!/bin/bash
# 2026-10-21: patch 0021 (0019 kept, 0020 off; 0007 re-applied by the partition) -> proof (background), regen + repartition, macro-unchanged gate, fake libs
# renamed, wp4 map/LEF, gated probe wp4 (zero-writer with the reader). Times in 12-hour form.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; P10=$S/rtl/patches/0010-scratchpad-partition
F=$S/flow/_probe/accsub_fake_abs_v3; D=$S/flow/_probe/Scratchpad_fake; T=$S/flow/_probe/pin_loop/wp9; B=$S/rtl/patches/0023-queue-free-capture/proofs/pre_partition
LOG=$C/wp9_chain.log; : > $LOG; : > $C/patch0023.log; mkdir -p $T $B
say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
say "proof start (background)"; nohup bash $C/verify_0023.sh > $C/verify_0023.out 2>&1 &
until grep -qE 'elab end' $C/patch0023.log 2>/dev/null; do sleep 15; done
if ! grep -q 'elab end rc=0' $C/patch0023.log; then say "STOP: the check model does not elaborate"; sed 's/\x1b\[[0-9;]*m//g' $S/rtl/patches/0023-queue-free-capture/proofs/elab.log | grep -E '\[error\]|error:' | grep -v 'error-device\|error0' | head -8 | tee -a $LOG; exit 1; fi
GS=/home/sam/chipyard-saturn/sims/verilator/generated-src/chipyard.harness.TestHarness.SystoleAccCheckFreeCapConfig/gen-collateral
say "check model elaborated: RegQueue modules $(ls $GS | grep -c '^RegQueue'), reader stage refs $(grep -lc 'beat_q' $GS/StreamReader*.sv 2>/dev/null | wc -l) files"
[ -f $B/AccumulatorSubsystem.v ] || cp -p $P10/*.v $C/shell_files_v2.f $C/accsub_files_v2.f $B/
T0=$(date +%s); say "regen + repartition"
bash $C/partition_v2.sh > $C/partition_0023.log 2>&1
grep -q 'PARTITION V2 END' $C/partition_0023.log || { say "STOP: partition failed"; tail -5 $C/partition_0023.log | tee -a $LOG; exit 1; }
grep -E 'refreshed|added|ports \(|closure' $C/partition_0023.log | tee -a $LOG
n=0; for f in $(cat $C/accsub_files_v2.f); do case $f in *Scratchpad_partitioned.v) continue;; esac; [ $(stat -c %Y $f) -ge $T0 ] && { say "  macro file changed: $f"; n=$((n+1)); }; done
python3 $C/macro_same.py $B/AccumulatorSubsystem.v $P10/AccumulatorSubsystem.v | tee -a $LOG
if [ $n -ne 0 ] || ! python3 $C/macro_same.py $B/AccumulatorSubsystem.v $P10/AccumulatorSubsystem.v | grep -q 'MACRO SAME' || ! grep -q '^1601 ports' $C/partition_0023.log; then say "STOP: the macro changed ($n files)"; exit 1; fi
say "macro unchanged; renaming the fake macro's timing models"
for c in ss tt ff; do [ -f $F/AccumulatorSubsystem_${c}_pre0023.lib ] || cp -p $F/AccumulatorSubsystem_$c.lib $F/AccumulatorSubsystem_${c}_pre0023.lib
  python3 $S/tools/rename_lib_pins.py $B/AccumulatorSubsystem.v $P10/AccumulatorSubsystem.v $F/AccumulatorSubsystem_${c}_pre0023.lib $F/AccumulatorSubsystem_$c.lib | tail -1 | sed "s/^/$c: /" | tee -a $LOG; done
grep -q 'without a lib pin: 0; lib pins not in the new netlist: 0' <(python3 $S/tools/rename_lib_pins.py $B/AccumulatorSubsystem.v $P10/AccumulatorSubsystem.v $F/AccumulatorSubsystem_ss_pre0023.lib /dev/null 2>&1) || { say "STOP: lib pins do not match the new boundary"; exit 1; }
python3 $C/pinmap_wp6.py $P10/AccumulatorSubsystem.v $P10/AccumulatorSubsystem_bb.v $T/map_in.txt | head -1 | tee -a $LOG
python3 $S/tools/fake_abstract.py $F/AccumulatorSubsystem_coarse_1015.lef $F/AccumulatorSubsystem_coarse.lef 1.0 $P10/AccumulatorSubsystem_bb.v $T/map_in.txt > $T/fake.log 2>&1 && cp $F/AccumulatorSubsystem_coarse.lef $T/ || { say "STOP: fake abstract failed"; exit 1; }
cp $C/shell_files_v2.f $D/files.f
say "inputs ready; wp9 probe"
bash $C/wp9_run.sh > $C/wp9_run.out 2>&1
say "CHAIN DONE"
