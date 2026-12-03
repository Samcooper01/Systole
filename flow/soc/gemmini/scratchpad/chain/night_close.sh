#!/bin/bash
# 2026-10-24 night driver (Sam ~7:20 PM: "work autonomously on this ... close the scratchpad"). One big run at a time:
#   1. wait for the macro build (systole-accsub-0025-route2): route, finish, two-corner timing, abstract;
#   2. prep_real_macro.sh: export and rename -> flow/_probe/accsub_real_0025;
#   3. wp23_chain.sh: the shell on the real macro through the clock tree and the typical-corner hold repair;
#   4. macro_grt_repair.sh + accsub_0025_build.sh route: the macro's typical-corner repair at the global-route stage,
#      routed again, then prep_real_macro.sh again (pins and outline unchanged, so wp23's placement stays valid);
#   5. wp23_route.sh: the shell route (gated on a clean clock-tree stage), two-corner timing from extracted parasitics.
# Any STOP ends the driver; the logs say which gate stopped it.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain
A=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_0025; R=$A/results/asap7/AccumulatorSubsystem/base
LOG=$C/night_close.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
memwait(){ while [ $(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) -lt $1 ]; do sleep 120; done; }
if [ "${RESUME:-}" != wp23 ]; then
say "NIGHT CLOSE START: the macro build's remaining steps (its route is done; make skips it)"
while systemctl --user is-active -q systole-accsub-0025-route2; do sleep 60; done
nd=$(grep -c 'ACCSUB 0025 BUILD DONE' $C/accsub_0025.log)
SIG_NETLIST=$S/rtl/patches/0027-mvout-req-registered/pre_partition/AccumulatorSubsystem.v bash $C/accsub_0025_build.sh route >> $C/accsub_0025_p2.out 2>&1
[ $(grep -c 'ACCSUB 0025 BUILD DONE' $C/accsub_0025.log) -gt $nd ] || { say "STOP: the macro build did not finish"; tail -3 $C/accsub_0025.log | tee -a $LOG; exit 1; }
grep -E 'Number of violations|violations' $A/logs/asap7/AccumulatorSubsystem/base/5_2_route.log | tail -1 | tee -a $LOG
grep -E 'HRSTA_ALL acc0025_final|HRSTA acc0025_final' $C/accsub_0025.log | tail -6 | tee -a $LOG
say "2. export and rename"
memwait 30
bash $C/prep_real_macro.sh || { say "STOP: real macro directory not made"; exit 1; }
else say "NIGHT CLOSE RESUME at wp23 (macro built, exported and renamed)"; fi
say "3. wp23: the shell on the real macro, to the clock tree"
memwait 30
bash $C/${WP23_SCRIPT:-wp23_chain.sh} > $C/wp23_chain.out 2>&1; rc=$?
grep -E 'HRSTA_ALL wp23_final|STOP' $C/wp23_chain.log | tail -6 | tee -a $LOG
[ $rc -eq 0 ] || { say "STOP: wp23 stopped (rc $rc)"; exit 1; }
msw=$(grep -h 'HRSTA_ALL acc0025_final TT setup' $C/accsub_0025.log | tail -1 | grep -oE 'worst -?[0-9]+' | awk '{print $2}')
mhw=$(grep -h 'HRSTA_ALL acc0025_final TT hold' $C/accsub_0025.log | tail -1 | grep -oE 'worst -?[0-9]+' | awk '{print $2}')
if [ -n "$msw" ] && [ "$msw" -ge 0 ] && [ -n "$mhw" ] && [ "$mhw" -ge 0 ]; then
  say "4. the routed macro is clean at the typical corner (setup $msw ps, hold $mhw ps): no repair"
else
say "4. the macro's typical-corner repair and its second route (routed: setup ${msw:-none} ps, hold ${mhw:-none} ps)"
memwait 36
bash $C/macro_grt_repair.sh || { say "STOP: macro repair failed"; exit 1; }
nd=$(grep -c 'ACCSUB 0025 BUILD DONE' $C/accsub_0025.log)
SIG_NETLIST=$S/rtl/patches/0027-mvout-req-registered/pre_partition/AccumulatorSubsystem.v bash $C/accsub_0025_build.sh route >> $C/accsub_0025_p2.out 2>&1
[ $(grep -c 'ACCSUB 0025 BUILD DONE' $C/accsub_0025.log) -gt $nd ] || { say "STOP: the repaired macro build did not finish"; tail -3 $C/accsub_0025.log | tee -a $LOG; exit 1; }
grep -E 'HRSTA_ALL acc0025_final' $C/accsub_0025.log | tail -4 | tee -a $LOG
bash $C/prep_real_macro.sh || { say "STOP: real macro directory not remade"; exit 1; }
fi
say "5. the shell route"
bash $C/wp23_route.sh > $C/wp23_route.out 2>&1; rc=$?
grep -E 'HRSTA_ALL wp23_routed|Number of violations|STOP' $C/wp23_chain.log | tail -8 | tee -a $LOG
say "NIGHT CLOSE DONE (route rc $rc)"
