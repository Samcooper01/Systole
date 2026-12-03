#!/bin/bash
# 2026-10-28 2026-10-29 4 AM driver (night_close18b for wp35d): wp35d (spread-pin fake abstract) to the clock tree, then the shell route and routed timing.
# Stops there: the real macro is regenerated with these pins only after the shell closes (Sam 2026-10-19, 2026-10-25).
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain
LOG=$C/night_close18e.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
memwait(){ while [ $(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) -lt $1 ]; do sleep 120; done; }
say "NIGHT CLOSE 18E START: wp35d (wp35d_chain.sh)"
memwait 10  # floorplan and placement peak about 8 GB; the clock tree stage waits for 25 GB itself
bash $C/wp35d_chain.sh > $C/wp35d_chain.out 2>&1; rc=$?
grep -E 'HRSTA_ALL wp35d_final|STOP' $C/wp35d_chain.log | tail -6 | tee -a $LOG
[ $rc -eq 0 ] || { say "STOP: wp35d stopped (rc $rc)"; exit 1; }
say "the shell route (spread-pin abstract)"
bash $C/wp35d_route.sh > $C/wp35d_route.out 2>&1 || { say "STOP: the shell route stopped"; grep -E 'STOP' $C/wp35d_chain.log | tail -2 | tee -a $LOG; exit 1; }
grep -E 'HRSTA_ALL wp35d_routed|Number of violations' $C/wp35d_chain.log | tail -6 | tee -a $LOG
say "NIGHT CLOSE 18E DONE: shell routed on the spread-pin abstract; next is regenerating the real macro with these pins"
