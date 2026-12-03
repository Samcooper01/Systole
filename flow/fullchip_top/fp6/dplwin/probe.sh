#!/bin/bash
# 2026-11-17: run clock/discover.tcl on a database: discover.sh <odb> <log>
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; source $ORFS/env.sh >/dev/null 2>&1
ODB_IN=$1 openroad -exit -no_init -no_splash /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/dplwin/probe.tcl > $2 2>&1; echo "PROBE EXIT $?" >> $2
