#!/bin/bash
# 2026-10-25 noon driver: wp26, then as night_close4 (from the 2026-10-25 morning fallback driver): waits for night_close3 (the wp24 shell route on Metal 9, floorplan v4). If its
# global route stops on congestion, runs floorplan v5 instead (Scratchpad_fp5: wider channels and DMA band):
#   1. wp26_chain.sh to the clock tree and hold repair; 2. wp26_route.sh;
#   3. the macro's typical-corner repair, its second route and export; 4. wp26_route.sh again (re-time only).
# If night_close3 gets through its global route, this driver does nothing.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain
LOG=$C/night_close6.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
memwait(){ while [ $(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) -lt $1 ]; do sleep 120; done; }
say "NIGHT CLOSE 6 START (3:50 PM): wp26 clock tree kept; the shell route again with layer adjustment 0.15 and -allow_congestion"
say "2. the shell route (floorplan v5)"
bash $C/wp26_route.sh > $C/wp26_route.out 2>&1 || { say "STOP: the shell route stopped"; grep -E 'STOP' $C/wp26_chain.log | tail -2 | tee -a $LOG; exit 1; }
grep -E 'HRSTA_ALL wp26_routed|Number of violations' $C/wp26_chain.log | tail -6 | tee -a $LOG
say "3. the macro's typical-corner repair (internal paths) and its second route"
memwait 36
SHELL_ROUTE_FIRST=0 bash $C/macro_grt_repair.sh || { say "STOP: macro repair failed"; exit 1; }
nd=$(grep -c 'ACCSUB 0025 BUILD DONE' $C/accsub_0025.log)
SIG_NETLIST=$S/rtl/patches/0027-mvout-req-registered/pre_partition/AccumulatorSubsystem.v bash $C/accsub_0025_build.sh route >> $C/accsub_0025_p2.out 2>&1
[ $(grep -c 'ACCSUB 0025 BUILD DONE' $C/accsub_0025.log) -gt $nd ] || { say "STOP: the repaired macro build did not finish"; tail -3 $C/accsub_0025.log | tee -a $LOG; exit 1; }
grep -E 'HRSTA acc0025_final|HRSTA_ALL acc0025_final' $C/accsub_0025.log | tail -6 | tee -a $LOG
bash $C/prep_real_macro.sh || { say "STOP: real macro directory not remade"; exit 1; }
say "4. the routed shell re-timed against the repaired macro"
bash $C/wp26_route.sh > $C/wp26_route2.out 2>&1
grep -E 'HRSTA_ALL wp26_routed' $C/wp26_chain.log | tail -4 | tee -a $LOG
say "NIGHT CLOSE 6 DONE"
