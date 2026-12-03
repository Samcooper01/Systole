#!/bin/bash
# 2026-10-29: re-time the frozen routed shell (wp35e 6_final_vt.odb: routed against the fake v11 abstract, threshold-
# voltage hold swaps) against the REAL v11 macro's models (flow/_probe/accsub_real_v11, via the library-list config
# flow/_probe/Scratchpad_sta_v11). The pins and outline are the v11 ones, so the routing stays valid; only the macro's
# timing changes. Both corners, every endpoint; the typical corner is the gate (setup >= 0, hold >= -1).
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; W=$S/flow/_probe/wp35e_s2; R=$W/results/asap7/Scratchpad/base
LOG=$C/wp35e_chain.log; export HR_CLK_RC_LAYER=M7 HRSTA_EXTRA_VT="LVT RVT" HRSTA_CFG=$S/flow/_probe/Scratchpad_sta_v11
say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
[ -s $S/flow/_probe/accsub_real_v11/AccumulatorSubsystem_tt.lib ] || { say "STOP: no real v11 macro models yet"; exit 1; }
say "re-time the frozen shell (6_final_vt.odb) against the real v11 macro, both corners, every endpoint"
bash $C/hr_corner_sta.sh $W $R/6_final_vt.odb $R/6_1_fill.sdc spef:$R/6_final.spef wp35e_v11 | tee -a $LOG
say "WP35E RETIME V11 DONE"
