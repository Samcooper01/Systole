#!/bin/bash
# 2026-10-25 morning fallback driver: waits for night_close3 (the wp24 shell route on Metal 9, floorplan v4). If its
# global route stops on congestion, runs floorplan v5 instead (Scratchpad_fp5: wider channels and DMA band):
#   1. wp25_chain.sh to the clock tree and hold repair; 2. wp25_route.sh;
#   3. the macro's typical-corner repair, its second route and export; 4. wp25_route.sh again (re-time only).
# If night_close3 gets through its global route, this driver does nothing.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain
LOG=$C/night_close4.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
memwait(){ while [ $(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) -lt $1 ]; do sleep 120; done; }
say "NIGHT CLOSE 4 armed: waiting for night_close3"
while systemctl --user is-active -q systole-night-close3; do sleep 60; done
if [ "${FORCE_V5:-0}" = 1 ]; then say "forced (8:45 AM): the Metal 9 route on floorplan v4 still capped its congestion report at passes 5, 10 and 15; stopped"
elif ! grep -q 'STOP: the shell route stopped' $C/night_close3.log; then say "night_close3 did not stop at the shell route; nothing to do"; exit 0; fi
grep -E 'STOP|GRT-0116' $C/wp24_chain.log | tail -2 | tee -a $LOG
say "1. wp25 (floorplan v5) to the clock tree"
memwait 30
bash $C/${WP25_SCRIPT:-wp25_chain.sh} > $C/wp25_chain.out 2>&1; rc=$?
grep -E 'HRSTA_ALL wp25_final|STOP' $C/wp25_chain.log | tail -6 | tee -a $LOG
[ $rc -eq 0 ] || { say "STOP: wp25 stopped (rc $rc)"; exit 1; }
say "2. the shell route (floorplan v5)"
bash $C/wp25_route.sh > $C/wp25_route.out 2>&1 || { say "STOP: the shell route stopped"; grep -E 'STOP' $C/wp25_chain.log | tail -2 | tee -a $LOG; exit 1; }
grep -E 'HRSTA_ALL wp25_routed|Number of violations' $C/wp25_chain.log | tail -6 | tee -a $LOG
say "3. the macro's typical-corner repair (internal paths) and its second route"
memwait 36
SHELL_ROUTE_FIRST=0 bash $C/macro_grt_repair.sh || { say "STOP: macro repair failed"; exit 1; }
nd=$(grep -c 'ACCSUB 0025 BUILD DONE' $C/accsub_0025.log)
SIG_NETLIST=$S/rtl/patches/0027-mvout-req-registered/pre_partition/AccumulatorSubsystem.v bash $C/accsub_0025_build.sh route >> $C/accsub_0025_p2.out 2>&1
[ $(grep -c 'ACCSUB 0025 BUILD DONE' $C/accsub_0025.log) -gt $nd ] || { say "STOP: the repaired macro build did not finish"; tail -3 $C/accsub_0025.log | tee -a $LOG; exit 1; }
grep -E 'HRSTA acc0025_final|HRSTA_ALL acc0025_final' $C/accsub_0025.log | tail -6 | tee -a $LOG
bash $C/prep_real_macro.sh || { say "STOP: real macro directory not remade"; exit 1; }
say "4. the routed shell re-timed against the repaired macro"
bash $C/wp25_route.sh > $C/wp25_route2.out 2>&1
grep -E 'HRSTA_ALL wp25_routed' $C/wp25_chain.log | tail -4 | tee -a $LOG
say "NIGHT CLOSE 4 DONE"
