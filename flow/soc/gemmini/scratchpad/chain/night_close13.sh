#!/bin/bash
# 2026-10-27 5:20 PM driver: waits for night_close12 (wp30, floorplan v7b). Its clock tree stage was clean on setup
# (+26 ps typical) but the typical-corner hold repair stopped at its default 10,000 passes with -21 ps on 683 SRAM 0
# write-data endpoints (still improving), so the route gate stops it. Then:
#   0. a second hold repair (hold_tt.sh, now -max_passes 100000) continuing from that database, both-corner recheck;
#   then as night_close12: the shell route (gated, with the corner-congestion gate), the macro repair and second
#   route, the routed shell re-timed.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain
W=$S/flow/_probe/wp30_s2; R=$W/results/asap7/Scratchpad/base
LOG=$C/night_close13.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
memwait(){ while [ $(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) -lt $1 ]; do sleep 120; done; }
say "NIGHT CLOSE 13 armed: waiting for night_close12"
while systemctl --user is-active -q systole-night-close12; do sleep 60; done
grep -q 'clock-tree stage not clean' $C/wp30_chain.log || { say "night_close12 did not stop at the clock-tree gate; nothing to do"; tail -3 $C/wp30_chain.log | tee -a $LOG; exit 0; }
[ -f $R/4_cts_tthold.odb ] && [ ! -f $R/4_cts.flow.odb ] || { say "STOP: no hold-repaired clock tree database, or the route already started"; exit 1; }
say "0. second typical-corner hold repair, continuing"
export HR_CLK_RC_LAYER=M7
cp -p $R/4_cts_tthold.odb $R/4_cts_tthold_pass1.odb
bash $C/hold_tt.sh $W $R/4_cts_tthold_pass1.odb $R/4_cts.sdc $R/4_cts_tthold.odb | tee -a $C/wp30_chain.log | tee -a $LOG
[ $R/4_cts_tthold.odb -nt $R/4_cts_tthold_pass1.odb ] || { say "STOP: the second hold repair wrote nothing"; exit 1; }
bash $C/hr_corner_sta.sh $W $R/4_cts_tthold.odb $R/4_cts.sdc placement wp30_final | tee -a $C/wp30_chain.log
grep -E 'HRSTA_ALL wp30_final' $C/wp30_chain.log | tail -4 | tee -a $LOG
say "2. the shell route (floorplan v7b)"
bash $C/wp30_route.sh > $C/wp30_route.out 2>&1 || { say "STOP: the shell route stopped"; grep -E 'STOP' $C/wp30_chain.log | tail -2 | tee -a $LOG; exit 1; }
grep -E 'HRSTA_ALL wp30_routed|Number of violations' $C/wp30_chain.log | tail -6 | tee -a $LOG
say "3. the macro's typical-corner repair (internal paths) and its second route"
memwait 36
SHELL_ROUTE_FIRST=0 SHELL_GATE_LOG=$C/wp30_chain.log SHELL_GATE_TAG=wp30_routed bash $C/macro_grt_repair.sh || { say "STOP: macro repair failed"; exit 1; }
nd=$(grep -c 'ACCSUB 0025 BUILD DONE' $C/accsub_0025.log)
SIG_NETLIST=$S/rtl/patches/0027-mvout-req-registered/pre_partition/AccumulatorSubsystem.v bash $C/accsub_0025_build.sh route >> $C/accsub_0025_p2.out 2>&1
[ $(grep -c 'ACCSUB 0025 BUILD DONE' $C/accsub_0025.log) -gt $nd ] || { say "STOP: the repaired macro build did not finish"; tail -3 $C/accsub_0025.log | tee -a $LOG; exit 1; }
grep -E 'HRSTA acc0025_final|HRSTA_ALL acc0025_final' $C/accsub_0025.log | tail -6 | tee -a $LOG
bash $C/prep_real_macro.sh || { say "STOP: real macro directory not remade"; exit 1; }
say "4. the routed shell re-timed against the repaired macro"
bash $C/wp30_route.sh > $C/wp30_route2.out 2>&1
grep -E 'HRSTA_ALL wp30_routed' $C/wp30_chain.log | tail -4 | tee -a $LOG
say "NIGHT CLOSE 13 DONE"
