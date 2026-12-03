#!/bin/bash
# 2026-11-17: check_only.sh <in.odb> <out.odb> <log>: windowed placement check, then write the database.
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; source $ORFS/env.sh >/dev/null 2>&1
ODB_IN=$1 ODB_OUT=$2 openroad -exit -no_init -no_splash /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/dplwin/check_only.tcl > $3 2>&1; rc=$?; echo "CHECK EXIT $rc" >> $3; exit $rc
