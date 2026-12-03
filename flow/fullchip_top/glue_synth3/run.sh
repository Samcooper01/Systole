#!/bin/bash
T=/home/sam/Geetus2.0/Systole/flow/fullchip_top/glue_synth3; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
echo "GLUE SYNTH START $(date '+%I:%M %p')" > $T/status.log
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME USER=sam TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash \
  bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && make DESIGN_CONFIG=$T/config.mk WORK_HOME=$T synth" > $T/run.log 2>&1
echo "GLUE SYNTH EXIT $? $(date '+%I:%M %p')" >> $T/status.log
