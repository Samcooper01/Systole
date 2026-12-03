#!/bin/bash
# 2026-11-17: run <name>.tcl of this directory (read-only measurements on the frozen Scratchpad database); log <name>.log
X=/home/sam/Geetus2.0/Systole/flow/_probe/scratchpad_outchar; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; N=${1:-outchar}
source $ORFS/env.sh >/dev/null 2>&1
openroad -exit -no_init -no_splash $X/$N.tcl > $X/$N.log 2>&1; echo "EXIT $?" >> $X/$N.log
