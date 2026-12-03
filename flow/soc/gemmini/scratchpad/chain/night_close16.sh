#!/bin/bash
# 2026-10-28 8 AM: night_close15 for wp33 (v7e detailed placement); copied with wp32 -> wp33.
# 2026-10-27 9:50 PM driver: wp33 (floorplan v7b, v7e detailed placement), then as night_close4 (from the 2026-10-25 morning fallback driver): waits for night_close3 (the wp24 shell route on Metal 9, floorplan v4). If its
# global route stops on congestion, runs floorplan v5 instead (Scratchpad_fp5: wider channels and DMA band):
#   1. wp33_chain.sh to the clock tree and hold repair; 2. wp33_route.sh;
#   3. the macro's typical-corner repair, its second route and export; 4. wp33_route.sh again (re-time only).
# If night_close3 gets through its global route, this driver does nothing.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain
LOG=$C/night_close16.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
memwait(){ while [ $(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) -lt $1 ]; do sleep 120; done; }
say "NIGHT CLOSE 16 START: wp33 (wp33_chain.sh)"
say "1. wp33 (floorplan v7b, v7e detailed placement) to the clock tree"
memwait 30
bash $C/wp33_chain.sh > $C/wp33_chain.out 2>&1; rc=$?
grep -E 'HRSTA_ALL wp33_final|STOP' $C/wp33_chain.log | tail -6 | tee -a $LOG
[ $rc -eq 0 ] || { say "STOP: wp33 stopped (rc $rc)"; exit 1; }
say "2. the shell route (floorplan v7b, v7e detailed placement)"
bash $C/wp33_route.sh > $C/wp33_route.out 2>&1 || { say "STOP: the shell route stopped"; grep -E 'STOP' $C/wp33_chain.log | tail -2 | tee -a $LOG; exit 1; }
grep -E 'HRSTA_ALL wp33_routed|Number of violations' $C/wp33_chain.log | tail -6 | tee -a $LOG
say "3. the macro's typical-corner repair (internal paths) and its second route"
memwait 36
SHELL_ROUTE_FIRST=0 SHELL_GATE_LOG=$C/wp33_chain.log SHELL_GATE_TAG=wp33_routed bash $C/macro_grt_repair.sh || { say "STOP: macro repair failed"; exit 1; }
nd=$(grep -c 'ACCSUB 0025 BUILD DONE' $C/accsub_0025.log)
SIG_NETLIST=$S/rtl/patches/0027-mvout-req-registered/pre_partition/AccumulatorSubsystem.v bash $C/accsub_0025_build.sh route >> $C/accsub_0025_p2.out 2>&1
[ $(grep -c 'ACCSUB 0025 BUILD DONE' $C/accsub_0025.log) -gt $nd ] || { say "STOP: the repaired macro build did not finish"; tail -3 $C/accsub_0025.log | tee -a $LOG; exit 1; }
grep -E 'HRSTA acc0025_final|HRSTA_ALL acc0025_final' $C/accsub_0025.log | tail -6 | tee -a $LOG
bash $C/prep_real_macro.sh || { say "STOP: real macro directory not remade"; exit 1; }
say "4. the routed shell re-timed against the repaired macro"
bash $C/wp33_route.sh > $C/wp33_route2.out 2>&1
grep -E 'HRSTA_ALL wp33_routed' $C/wp33_chain.log | tail -4 | tee -a $LOG
say "NIGHT CLOSE 16 DONE"
