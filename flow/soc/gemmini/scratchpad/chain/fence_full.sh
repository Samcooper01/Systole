#!/bin/bash
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; D=$S/flow/_probe/Scratchpad_fake; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; R=$D/results/asap7/Scratchpad/base
LOG=$C/fence_result.log; : > $LOG
say(){ echo "$(date +%H:%M:%S) $*" | tee -a $LOG; }
say "FENCE v2 (snug box 340-660 x 1582-1696): gp + detailed place"
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout 5400 make DESIGN_CONFIG=$D/config.mk WORK_HOME=$D PYTHON_EXE=/usr/bin/python3 NUM_CORES=8 GPL_TIMING_DRIVEN=1 $R/3_place.odb" > $C/fence_run.log 2>&1
if [ ! -f $R/3_place.odb ]; then
  say "PLACE FAILED"; grep -E 'DPL-0036|ERROR|Error [12]' $C/fence_run.log | grep -v RSZ | tail -4 | tee -a $LOG; exit 1
fi
say "place done; slow-corner gate"
grep '^FENCE wr_top' $C/fence_run.log | tail -1 | tee -a $LOG
D=$D bash $C/place_check.sh >> $LOG 2>&1
say "GATE DONE"
