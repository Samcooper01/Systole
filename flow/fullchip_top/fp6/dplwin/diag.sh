#!/bin/bash
# diag.sh <tcl> <odb> <log>: run a read-only diagnostic script of this directory on a database.
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; source $ORFS/env.sh >/dev/null 2>&1
D=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/dplwin
ODB_IN=$2 FAIL=${FAIL:-$D/failR.txt} openroad -exit -no_init -no_splash $D/$1 > $3 2>&1; echo "DIAG EXIT $?" >> $3
