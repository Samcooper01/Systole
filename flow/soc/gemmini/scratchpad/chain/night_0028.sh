#!/bin/bash
# 2026-10-24 driver: 0028 partition -> fake v8 -> wp22 shell recheck. Gates: 0028 elaboration ok; the macro netlist
# unchanged by 0028 (shell-only); boundary signature of v8 matches (checked inside wp22_chain.sh).
# One big run at a time: the real macro's detailed route (systole-accsub-0025-pass2b) waits in its memory gate, which
# also waits while any process command line contains "global_route.tcl". The unit systole-macro-hold is such a
# process (started before this driver); this driver stops it when wp22 ends, so the macro route cannot start in the
# middle of wp22 and push both past the machine's memory.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; P10=$S/rtl/patches/0010-scratchpad-partition
LOG=$C/night_0028.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
B28=$S/rtl/patches/0028-mvin-bank-local/pre_partition; B25=$S/rtl/patches/0026-hr-bank-local/pre_partition
release(){ systemctl --user stop systole-macro-hold 2>/dev/null; say "macro route hold released"; }
say "NIGHT 0028 START: waiting for the 0028 elaboration"
until grep -q '0028 elab end' $C/patch0028.log 2>/dev/null; do sleep 30; done
grep -q '0028 elab end rc=0' $C/patch0028.log || { say "STOP: 0028 elaboration failed"; release; exit 1; }
say "partition (timestamps kept for unchanged files)"
bash $C/partition_keep_ts.sh > $C/partition_0028.log 2>&1 || { say "STOP: partition failed"; tail -3 $C/partition_0028.log | tee -a $LOG; release; exit 1; }
grep -E 'ports \(|KEEP_TS|changed:' $C/partition_0028.log | tee -a $LOG
grep -q "hr_mvin_head_sp" $P10/Scratchpad_shell.v && grep -q "q_occ_shadow" $(grep "/ScratchpadBank.sv$" $C/shell_files_v2.f) || { say "STOP: the shell lacks the 0028 registers (hr_mvin_head_sp*, q_occ_shadow)"; release; exit 1; }
python3 $C/macro_same.py $B28/AccumulatorSubsystem.v $P10/AccumulatorSubsystem.v | tail -2 | tee -a $LOG
python3 $C/macro_same.py $B28/AccumulatorSubsystem.v $P10/AccumulatorSubsystem.v | grep -q 'MACRO SAME' || { say "STOP: 0028 changed the macro"; release; exit 1; }
say "fake v8 for the current names"
mkdir -p $C/night_dummy_macro
bash $C/boundary_refresh.sh $B25/AccumulatorSubsystem.v $S/flow/_probe/accsub_fake_abs_v8 $C/night_dummy_macro > $C/boundary_refresh_v8.log 2>&1 || { say "STOP: boundary refresh failed"; tail -5 $C/boundary_refresh_v8.log | tee -a $LOG; release; exit 1; }
grep -E 'BUDGET|signature|lib pin' $C/boundary_refresh_v8.log | tee -a $LOG
while [ $(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) -lt 24 ]; do sleep 120; done
say "wp22"
bash $C/wp22_chain.sh > $C/wp22_chain.out 2>&1; rc=$?
say "NIGHT 0028 DONE (wp22 rc=$rc)"
release
