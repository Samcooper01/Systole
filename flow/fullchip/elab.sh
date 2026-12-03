#!/bin/bash
# Elaborate one chipyard config (Verilog only; never `make run-binary`). Usage: elab.sh <CONFIG>; log flow/fullchip/elab_<CONFIG>.log
CFG=$1; CH=/home/sam/chipyard-saturn; LOG=/home/sam/Geetus2.0/Systole/flow/fullchip/elab_$CFG.log
source /home/sam/miniforge3/etc/profile.d/conda.sh; cd $CH && source env.sh >/dev/null 2>&1
export JAVA_HEAP_SIZE=${JAVA_HEAP_SIZE:-16G}
cd $CH/sims/verilator
echo "ELAB START $CFG $(date '+%m-%d %I:%M %p')" > $LOG
make CONFIG=$CFG verilog >> $LOG 2>&1; rc=$?
echo "ELAB END $CFG rc=$rc $(date '+%m-%d %I:%M %p')" >> $LOG
