#!/bin/bash
# 2026-10-27 3:45 PM driver: waits for night_close10 (wp29, floorplan v7). Its clock tree stage left typical setup at
# -184 ps (240 endpoints, one-flop enable nets buffered as chains), so its route gate stops it. Then:
#   0. setup_hold_tt.sh on the clock tree database (typical-corner setup repair, then hold), both-corner recheck;
#   then as night_close10: the shell route (gated), the macro repair and second route, the routed shell re-timed.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain
W=$S/flow/_probe/wp29_s2; R=$W/results/asap7/Scratchpad/base
LOG=$C/night_close11.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
memwait(){ while [ $(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) -lt $1 ]; do sleep 120; done; }
say "NIGHT CLOSE 11 armed: waiting for night_close10"
while systemctl --user is-active -q systole-night-close10; do sleep 60; done
grep -q 'clock-tree stage not clean' $C/wp29_chain.log || { say "night_close10 did not stop at the clock-tree gate; nothing to do"; tail -3 $C/wp29_chain.log | tee -a $LOG; exit 0; }
[ -f $R/4_cts.odb ] && [ ! $R/4_cts.flow.odb -nt $R/4_cts.odb ] || { say "STOP: no untouched clock tree database"; exit 1; }
say "0. typical-corner setup then hold repair on the clock tree database"
[ -f $R/4_cts_tthold.odb ] && mv $R/4_cts_tthold.odb $R/4_cts_tthold_holdonly.odb
export HR_CLK_RC_LAYER=M7
bash $C/setup_hold_tt.sh $W $R/4_cts.odb $R/4_cts.sdc $R/4_cts_tthold.odb | tee -a $C/wp29_chain.log | tee -a $LOG
[ -f $R/4_cts_tthold.odb ] || { say "STOP: setup and hold repair failed"; exit 1; }
bash $C/hr_corner_sta.sh $W $R/4_cts_tthold.odb $R/4_cts.sdc placement wp29_final | tee -a $C/wp29_chain.log
grep -E 'HRSTA_ALL wp29_final' $C/wp29_chain.log | tail -4 | tee -a $LOG
say "2. the shell route (floorplan v7)"
bash $C/wp29_route.sh > $C/wp29_route.out 2>&1 || { say "STOP: the shell route stopped"; grep -E 'STOP' $C/wp29_chain.log | tail -2 | tee -a $LOG; exit 1; }
grep -E 'HRSTA_ALL wp29_routed|Number of violations' $C/wp29_chain.log | tail -6 | tee -a $LOG
say "3. the macro's typical-corner repair (internal paths) and its second route"
memwait 36
SHELL_ROUTE_FIRST=0 SHELL_GATE_LOG=$C/wp29_chain.log SHELL_GATE_TAG=wp29_routed bash $C/macro_grt_repair.sh || { say "STOP: macro repair failed"; exit 1; }
nd=$(grep -c 'ACCSUB 0025 BUILD DONE' $C/accsub_0025.log)
SIG_NETLIST=$S/rtl/patches/0027-mvout-req-registered/pre_partition/AccumulatorSubsystem.v bash $C/accsub_0025_build.sh route >> $C/accsub_0025_p2.out 2>&1
[ $(grep -c 'ACCSUB 0025 BUILD DONE' $C/accsub_0025.log) -gt $nd ] || { say "STOP: the repaired macro build did not finish"; tail -3 $C/accsub_0025.log | tee -a $LOG; exit 1; }
grep -E 'HRSTA acc0025_final|HRSTA_ALL acc0025_final' $C/accsub_0025.log | tail -6 | tee -a $LOG
bash $C/prep_real_macro.sh || { say "STOP: real macro directory not remade"; exit 1; }
say "4. the routed shell re-timed against the repaired macro"
bash $C/wp29_route.sh > $C/wp29_route2.out 2>&1
grep -E 'HRSTA_ALL wp29_routed' $C/wp29_chain.log | tail -4 | tee -a $LOG
say "NIGHT CLOSE 11 DONE"
