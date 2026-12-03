#!/bin/bash
# 2026-11-15: build the full-chip Verilator simulator from rtl/fullchip/SystoleFP8SaturnMesh1L0Config/fullchip.f
# through chipyard's own simulator rule (its flags, harness and DRAM model), never `make run-binary`.
# Log: flow/fullchip/build_sim.log (with /usr/bin/time peak memory)
CFG=${CFG:-SystoleFP8SaturnMesh1L0Config}; CH=/home/sam/chipyard-saturn
# the original configuration keeps build_sim.log; any other gets build_sim_<CONFIG>.log
LOG=/home/sam/Geetus2.0/Systole/flow/fullchip/build_sim.log; [ $CFG = SystoleFP8SaturnMesh1L0Config ] || LOG=/home/sam/Geetus2.0/Systole/flow/fullchip/build_sim_$CFG.log
# SIMF (optional): a simulation-only file list (fullchip.f plus simulation checkers) to build from instead
F=${SIMF:-/home/sam/Geetus2.0/Systole/rtl/fullchip/$CFG/fullchip.f}
source /home/sam/miniforge3/etc/profile.d/conda.sh; cd $CH && source env.sh >/dev/null 2>&1
cd $CH/sims/verilator
echo "SIM BUILD START $(date '+%m-%d %I:%M %p')" > $LOG
# chipyard's make REGENERATES $(sim_common_files) from the elaboration's collateral whenever that file is older than
# the collateral (common.mk: $(sim_common_files): $(sim_files) ...), which silently replaced this list once
# (2026-11-15 4:25 PM). Touch it so make sees it up to date, and refuse if its contents change.
grep -q 'gen-collateral' $F && { echo "SIM BUILD STOP: $F lists collateral files" >> $LOG; exit 1; }
touch $F; SUM=$(md5sum < $F)
/usr/bin/time -v make CONFIG=$CFG -j8 sim_common_files=$F >> $LOG 2>&1; rc=$?
[ "$(md5sum < $F)" = "$SUM" ] || { echo "SIM BUILD STOP: make rewrote $F" >> $LOG; rc=1; }
# the simulator means nothing unless Verilator compiled the full-chip files: its dependency file lists every input
grep -rqs --include='*__ver.d' 'rtl/fullchip/'$CFG'/mesh/HWM_MeshInt128.v' $CH/sims/verilator/generated-src/chipyard.harness.TestHarness.$CFG \
  && echo "SIM BUILT FROM FULLCHIP FILES" >> $LOG || echo "SIM NOT BUILT FROM FULLCHIP FILES" >> $LOG
echo "SIM BUILD END rc=$rc $(date '+%m-%d %I:%M %p')" >> $LOG
