#!/bin/bash
# 2026-10-25 5:31 AM driver (night_close2.sh with the shell route on Metal 9, wp24_route_m9.sh; wp24's clock tree kept)
# 2026-10-25 2 AM driver, after wp23's global route overflowed over the accumulator macro (its top-edge shell ports sat
# above the macro, zero routing capacity there). One big run at a time:
#   1. wp24_chain.sh: the shell with the ports moved to the DMA band's side edges, to the clock tree and hold repair;
#   2. wp24_route.sh: the shell route (gated on a clean clock-tree stage), two-corner timing from extracted parasitics;
#   3. macro_grt_repair.sh (internal paths, typical corner) + accsub_0025_build.sh route + prep_real_macro.sh;
#   4. wp24_route.sh again: no route, the routed shell re-timed against the repaired macro's models.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain
LOG=$C/night_close3.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
memwait(){ while [ $(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) -lt $1 ]; do sleep 120; done; }
say "NIGHT CLOSE 3 START (5:31 AM): the Metal 8 shell route overflowed left of the macro; the route again with signals on Metal 9 (wp24 clock-tree stage kept)"
say "2. the shell route"
bash $C/wp24_route_m9.sh > $C/wp24_route.out 2>&1 || { say "STOP: the shell route stopped"; grep -E 'STOP' $C/wp24_chain.log | tail -2 | tee -a $LOG; exit 1; }
grep -E 'HRSTA_ALL wp24_routed|Number of violations' $C/wp24_chain.log | tail -6 | tee -a $LOG
say "3. the macro's typical-corner repair (internal paths) and its second route"
memwait 36
SHELL_ROUTE_FIRST=0 bash $C/macro_grt_repair.sh || { say "STOP: macro repair failed"; exit 1; }
nd=$(grep -c 'ACCSUB 0025 BUILD DONE' $C/accsub_0025.log)
SIG_NETLIST=$S/rtl/patches/0027-mvout-req-registered/pre_partition/AccumulatorSubsystem.v bash $C/accsub_0025_build.sh route >> $C/accsub_0025_p2.out 2>&1
[ $(grep -c 'ACCSUB 0025 BUILD DONE' $C/accsub_0025.log) -gt $nd ] || { say "STOP: the repaired macro build did not finish"; tail -3 $C/accsub_0025.log | tee -a $LOG; exit 1; }
grep -E 'HRSTA acc0025_final|HRSTA_ALL acc0025_final' $C/accsub_0025.log | tail -6 | tee -a $LOG
bash $C/prep_real_macro.sh || { say "STOP: real macro directory not remade"; exit 1; }
say "4. the routed shell re-timed against the repaired macro"
bash $C/wp24_route_m9.sh > $C/wp24_route2.out 2>&1
grep -E 'HRSTA_ALL wp24_routed' $C/wp24_chain.log | tail -4 | tee -a $LOG
say "NIGHT CLOSE 3 DONE"
