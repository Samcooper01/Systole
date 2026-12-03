#!/bin/bash
# 2026-10-23 6:10 PM: wp18 resumed after its typical-corner hold step crashed (reading a freed path object, fixed in
# hold_tt.sh). Steps 4 and 5 of wp18_chain.sh on the saved clock-tree database.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; W=$S/flow/_probe/wp18_s2; R=$W/results/asap7/Scratchpad/base
LOG=$C/wp18_chain.log; export HR_CLK_RC_LAYER=M7
say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
say "typical-corner hold repair (resumed)"
bash $C/hold_tt.sh $W $R/4_cts.odb $R/4_cts.sdc $R/4_cts_tthold.odb | tee -a $LOG
[ -f $R/4_cts_tthold.odb ] || { say "STOP: typical hold repair failed"; exit 1; }
say "clock-tree stage recheck, both corners, every endpoint"
bash $C/hr_corner_sta.sh $W $R/4_cts_tthold.odb $R/4_cts.sdc placement wp18_final | tee -a $LOG
say "WP18 DONE"
