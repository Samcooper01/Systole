#!/bin/bash
# 2026-10-23 night driver: 0027 partition -> fake v7 -> wp21 shell recheck. Gates: 0027 elaboration ok; the macro
# netlist unchanged by 0027 (shell-only); boundary signature of v7 matches.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; P10=$S/rtl/patches/0010-scratchpad-partition
LOG=$C/night_0027.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
B27=$S/rtl/patches/0027-mvout-req-registered/pre_partition; B25=$S/rtl/patches/0026-hr-bank-local/pre_partition
say "NIGHT 0027 START: waiting for the 0027 elaboration"
until grep -q '0027 elab end' $C/patch0027.log; do sleep 30; done
grep -q '0027 elab end rc=0' $C/patch0027.log || { say "STOP: 0027 elaboration failed"; exit 1; }
say "partition (timestamps kept for unchanged files)"
bash $C/partition_keep_ts.sh > $C/partition_0027.log 2>&1 || { say "STOP: partition failed"; tail -3 $C/partition_0027.log | tee -a $LOG; exit 1; }
grep -E 'ports \(|KEEP_TS|changed:' $C/partition_0027.log | tee -a $LOG
python3 $C/macro_same.py $B27/AccumulatorSubsystem.v $P10/AccumulatorSubsystem.v | tail -2 | tee -a $LOG
python3 $C/macro_same.py $B27/AccumulatorSubsystem.v $P10/AccumulatorSubsystem.v | grep -q 'MACRO SAME' || { say "STOP: 0027 changed the macro"; exit 1; }
say "fake v7 for the current names"
mkdir -p $C/night_dummy_macro
bash $C/boundary_refresh.sh $B25/AccumulatorSubsystem.v $S/flow/_probe/accsub_fake_abs_v7 $C/night_dummy_macro > $C/boundary_refresh_v7.log 2>&1 || { say "STOP: boundary refresh failed"; tail -5 $C/boundary_refresh_v7.log | tee -a $LOG; exit 1; }
grep -E 'BUDGET|signature|lib pin' $C/boundary_refresh_v7.log | tee -a $LOG
say "wp21 waits for wp20 to finish (memory: the macro route is running)"
while systemctl --user is-active -q systole-wp20; do sleep 60; done
while [ $(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) -lt 24 ]; do sleep 120; done
say "wp21"
bash $C/wp21_chain.sh > $C/wp21_chain.out 2>&1
say "NIGHT 0027 DONE (wp21 rc=$?)"
