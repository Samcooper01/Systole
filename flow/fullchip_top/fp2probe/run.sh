#!/bin/bash
# 2026-11-15: flat-top floorplan v1 up to macro placement + tap cells (no power grid, no placement): for Sam to review.
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp2probe; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
echo "FP2PROBE START $(date '+%I:%M %p')" > $P/status.log
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME USER=sam TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash \
  bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && make DESIGN_CONFIG=$P/config.mk WORK_HOME=$P $P/results/asap7/ChipTop/base/2_4_floorplan_pdn.odb" > $P/run.log 2>&1
echo "FP2PROBE EXIT $? $(date '+%I:%M %p')" >> $P/status.log
