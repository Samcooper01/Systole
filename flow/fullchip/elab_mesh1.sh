#!/bin/bash
# 2026-11-15: elaborate SystoleFP8SaturnMesh1Config (the flagship with 1x1 tiles, to fit the hardened integer
# Mesh's registered-per-PE shape). Verilog only; never `make run-binary`. Writes chipyard's generated-src for
# this config (a new directory; the flagship's own collateral is untouched). Log: flow/fullchip/elab_mesh1.log
CH=/home/sam/chipyard-saturn; LOG=/home/sam/Geetus2.0/Systole/flow/fullchip/elab_mesh1.log
source /home/sam/miniforge3/etc/profile.d/conda.sh; cd $CH && source env.sh >/dev/null 2>&1
export JAVA_HEAP_SIZE=${JAVA_HEAP_SIZE:-32G}
cd $CH/sims/verilator
echo "MESH1 ELAB START $(date '+%m-%d %I:%M %p')" > $LOG
make CONFIG=SystoleFP8SaturnMesh1Config verilog >> $LOG 2>&1; rc=$?
sed 's/\x1b\[[0-9;]*m//g' $LOG | grep -E '\[error\]|error:' | grep -v 'error-device\|error0' | head -5
echo "MESH1 ELAB END rc=$rc $(date '+%m-%d %I:%M %p')" >> $LOG
