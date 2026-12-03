#!/bin/bash
# 2026-10-29: runs wp35e_vt_hold.tcl (threshold-voltage swap hold fix on the routed wp35e shell; no placement or routing).
# Writes 6_final_vt.odb beside 6_final.odb (the original is not touched) and the swap list.
C=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
R=/home/sam/Geetus2.0/Systole/flow/_probe/wp35e_s2/results/asap7/Scratchpad/base
L=$C/wp35e_vt_hold.log
say(){ echo "$(date +'%I:%M %p') $*" | tee -a $C/wp35e_chain.log; }
say "VT HOLD: threshold-voltage swap on the routed shell (target +2 ps hold, setup guard 20 ps)"
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME VT_OUT_DB=$R/6_final_vt.odb VT_SWAPS=$C/wp35e_vt_swaps.txt \
  HOLD_TARGET=2 SETUP_GUARD=20 bash -c "source $ORFS/env.sh >/dev/null 2>&1 && timeout 14400 openroad -exit -no_init -no_splash $C/wp35e_vt_hold.tcl" > $L 2>&1
grep -E '^VT|ERROR' $L | grep -v '^VT LEFT' | tee -a $C/wp35e_chain.log
grep '^VT LEFT' $L | head -8 | tee -a $C/wp35e_chain.log
say "VT HOLD finished"
