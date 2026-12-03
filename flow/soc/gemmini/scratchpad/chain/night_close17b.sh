#!/bin/bash
# 2026-10-28 5 PM: night_close17 resumed at the clock tree (wp34b_chain.sh).
# 2026-10-28 1:30 PM driver: wp34 (spread-pin fake abstract) to the clock tree, then the shell route and routed timing.
# Stops there: the real macro is regenerated with these pins only after the shell closes (Sam 2026-10-19, 2026-10-25).
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain
LOG=$C/night_close17.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
memwait(){ while [ $(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) -lt $1 ]; do sleep 120; done; }
say "NIGHT CLOSE 17B START: wp34b (wp34b_chain.sh, clock tree onward)"
memwait 20
bash $C/wp34b_chain.sh > $C/wp34b_chain.out 2>&1; rc=$?
grep -E 'HRSTA_ALL wp34_final|STOP' $C/wp34_chain.log | tail -6 | tee -a $LOG
[ $rc -eq 0 ] || { say "STOP: wp34 stopped (rc $rc)"; exit 1; }
say "the shell route (spread-pin abstract)"
bash $C/wp34_route.sh > $C/wp34_route.out 2>&1 || { say "STOP: the shell route stopped"; grep -E 'STOP' $C/wp34_chain.log | tail -2 | tee -a $LOG; exit 1; }
grep -E 'HRSTA_ALL wp34_routed|Number of violations' $C/wp34_chain.log | tail -6 | tee -a $LOG
say "NIGHT CLOSE 17 DONE: shell routed on the spread-pin abstract; next is regenerating the real macro with these pins"
