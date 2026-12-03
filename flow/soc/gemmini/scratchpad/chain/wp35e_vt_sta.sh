#!/bin/bash
# 2026-10-29: independent routed timing of the threshold-voltage-swapped shell (6_final_vt.odb, same 6_final.spef: the
# swaps moved no shape), both corners, every endpoint; the slower-threshold libraries are read for each corner.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; W=$S/flow/_probe/wp35e_s2; R=$W/results/asap7/Scratchpad/base
LOG=$C/wp35e_chain.log; export HR_CLK_RC_LAYER=M7 HRSTA_EXTRA_VT="LVT RVT"
say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
say "routed timing of 6_final_vt.odb (threshold-voltage hold swaps), both corners, every endpoint"
bash $C/hr_corner_sta.sh $W $R/6_final_vt.odb $R/6_1_fill.sdc spef:$R/6_final.spef wp35e_vt | tee -a $LOG
say "WP35E VT ROUTED TIMING DONE"
