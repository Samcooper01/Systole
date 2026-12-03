#!/bin/bash
# 2026-10-30: runs accsub_v11_vt_hold.tcl (threshold-voltage swap hold fix on the routed v11 macro; no placement or
# routing). Writes 6_final_vt.odb beside 6_final.odb (the original is not touched) and the swap list.
C=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; R=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11/results/asap7/AccumulatorSubsystem/base
L=$C/accsub_v11_vt_hold.log
echo "$(date +'%I:%M %p') MACRO VT HOLD: threshold-voltage swap on the routed v11 macro (target +2 ps hold, setup guard 20 ps)" | tee -a $C/accsub_v11.log
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME VT_OUT_DB=$R/6_final_vt.odb VT_SWAPS=$C/accsub_v11_vt_swaps.txt \
  HOLD_TARGET=2 SETUP_GUARD=20 bash -c "source $ORFS/env.sh >/dev/null 2>&1 && timeout 14400 openroad -exit -no_init -no_splash $C/accsub_v11_vt_hold.tcl" > $L 2>&1
grep -E '^VT|ERROR' $L | grep -v '^VT LEFT' | sed 's/^/MACRO /' | tee -a $C/accsub_v11.log
grep '^VT LEFT' $L | head -8 | sed 's/^/MACRO /' | tee -a $C/accsub_v11.log
echo "$(date +'%I:%M %p') MACRO VT HOLD finished" | tee -a $C/accsub_v11.log
