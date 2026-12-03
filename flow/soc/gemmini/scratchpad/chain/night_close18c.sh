#!/bin/bash
# 2026-10-29 12:10 AM: night_close18b's route step again (wp35b_route.sh pointed at a config file that does not exist,
# config_wp35b.mk, and make stopped at once; fixed to config_wp35.mk). The clock tree stage result is kept.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain
LOG=$C/night_close18b.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
say "NIGHT CLOSE 18C: the shell route for wp35b"
bash $C/wp35b_route.sh > $C/wp35b_route.out 2>&1 || { say "STOP: the shell route stopped"; grep -E 'STOP' $C/wp35b_chain.log | tail -2 | tee -a $LOG; exit 1; }
grep -E 'HRSTA_ALL wp35b_routed|Number of violations' $C/wp35b_chain.log | tail -6 | tee -a $LOG
say "NIGHT CLOSE 18C DONE: shell routed on the v9 fake abstract; next is regenerating the real macro with these pins"
