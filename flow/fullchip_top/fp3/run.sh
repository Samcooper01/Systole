#!/bin/bash
# 2026-11-16: fp3, the two-clock flat top with the Gemmini busy crossing register: floorplan, macros, power grid with bridges (no placement yet).
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp3; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
echo "FP3 START $(date '+%I:%M %p')" > $P/status.log
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME USER=sam TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash \
  bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && make DESIGN_CONFIG=$P/config.mk WORK_HOME=$P $P/results/asap7/ChipTop/base/2_4_floorplan_pdn.odb" > $P/run.log 2>&1
echo "FP3 EXIT $? $(date '+%I:%M %p')" >> $P/status.log
