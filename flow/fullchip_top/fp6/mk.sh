#!/bin/bash
# 2026-11-17: one flow step of fp6. mk.sh <label> <make arguments...>: runs make in the flow with fp6's config and
# work directory; log in run_<label>.log; start and exit lines (with the make exit code) appended to status.log.
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6; export ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
L=$1; shift
echo "$L START $(date '+%I:%M %p')" >> $P/status.log
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME USER=sam TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash ORFS=$ORFS \
  bash -c 'cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && make "$@"' mk DESIGN_CONFIG=$P/config.mk WORK_HOME=$P "$@" > $P/run_$L.log 2>&1
echo "$L EXIT $? $(date '+%I:%M %p')" >> $P/status.log
