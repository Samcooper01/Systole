#!/bin/bash
# 2026-10-29 10:15 AM: wp35d's route again (the global route stopped on FastRoute's GRT-0183; the rerun uses 8
# congestion iterations a round). The clock tree stage result is kept.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain
LOG=$C/night_close18e.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
say "NIGHT CLOSE 18F: the shell route for wp35d, global route with 8 congestion iterations"
bash $C/wp35d_route.sh > $C/wp35d_route.out 2>&1 || { say "STOP: the shell route stopped"; grep -E 'STOP' $C/wp35d_chain.log | tail -2 | tee -a $LOG; exit 1; }
grep -E 'HRSTA_ALL wp35d_routed|Number of violations' $C/wp35d_chain.log | tail -6 | tee -a $LOG
say "NIGHT CLOSE 18F DONE: shell routed on the v10 fake abstract; next is regenerating the real macro with these pins"
