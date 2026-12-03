#!/bin/bash
# 2026-10-29 7:45 PM: wp35e's routed timing (the route script's last step). The finish stage's optional report ran the
# unit into its 58 GB cap during power-grid analysis (19:40, oom-kill) after 6_final.odb and 6_final.spef were written.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; W=$S/flow/_probe/wp35e_s2; R=$W/results/asap7/Scratchpad/base
LOG=$C/wp35e_chain.log; export HR_CLK_RC_LAYER=M7
say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
say "routed timing (6_final.odb with 6_final.spef; constraints 6_1_fill.sdc, since 6_final.sdc is written by the killed report step), both corners, every endpoint"
bash $C/hr_corner_sta.sh $W $R/6_final.odb $R/6_1_fill.sdc spef:$R/6_final.spef wp35e_routed | tee -a $LOG
say "WP35E ROUTED TIMING DONE"
