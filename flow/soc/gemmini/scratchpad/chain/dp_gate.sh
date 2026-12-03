#!/bin/bash
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; D=$S/flow/_probe/Scratchpad_fake; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; R=$D/results/asap7/Scratchpad/base
LOG=$C/fence_result.log
say(){ echo "$(date +%H:%M:%S) $*" | tee -a $LOG; }
rm -f $R/3_place.odb
say "detailed place start (fence held: write_dispatch_q in band Y1582-1742)"
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout 3600 make DESIGN_CONFIG=$D/config.mk WORK_HOME=$D PYTHON_EXE=/usr/bin/python3 NUM_CORES=8 GPL_TIMING_DRIVEN=1 $R/3_place.odb" >> $C/fence_run.log 2>&1
[ -f $R/3_place.odb ] || { say "detailed place failed"; tail -4 $C/fence_run.log | tee -a $LOG; exit 1; }
say "detailed place done; slow-corner gate"
D=$D bash $C/place_check.sh >> $LOG 2>&1
say "GATE DONE"
