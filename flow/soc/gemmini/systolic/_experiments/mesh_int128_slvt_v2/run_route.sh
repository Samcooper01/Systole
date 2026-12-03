#!/bin/bash
# Resume the Mesh from detailed routing (synth..global route are already in results/) and finish.
# Kept inside the design directory on purpose: the session scratchpad is wiped between sessions,
# which is how the previous run's logs were lost.
set -uo pipefail
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
D=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/mesh_int128_slvt_v2
R=$D/results/asap7/MeshInt128/base; RPT=$D/reports/asap7/MeshInt128/base/6_finish.rpt
C3=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/cluster_int64_slvt/results/asap7/PEClusterInt64/base
LOG=$D/run_route.log; : > "$LOG"
say(){ echo "[$(date '+%F %T')] $*" | tee -a "$LOG"; }
orfs(){ ( env -i PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin HOME="$HOME" USER="${USER:-sam}" \
    TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash \
  bash -c "cd '$ORFS/flow' && source '$ORFS/env.sh' >/dev/null 2>&1 && \
    timeout $2 make DESIGN_CONFIG='$D/config.mk' WORK_HOME='$D' PYTHON_EXE=/usr/bin/python3 '$1'" \
  ) >> "$D/run.log" 2>&1; }
W=0; until [ "$(free -g | awk '/Mem:/{print $7}')" -ge 40 ] || [ $W -ge 720 ]; do
  [ $((W % 15)) -eq 0 ] && say "memory gate: $(free -g | awk '/Mem:/{print $7}')g available, need 40g"; sleep 60; W=$((W+1)); done
say "memory gate passed: $(free -g | awk '/Mem:/{print $7}')g"
rm -f $R/5_2_route.odb $R/5_3_*.odb $R/5_route.odb $R/6_*.odb
say ">> detailed route (resuming; synth through global route kept)"
orfs route 43200 || say "route nonzero"
[ -f $R/5_route.odb ] || { say "ROUTE FAILED"; exit 1; }
say "route ok: $(grep -E 'Number of violations' $D/logs/asap7/MeshInt128/base/5_2_route.log | tail -1) $(grep -E 'Elapsed time' $D/logs/asap7/MeshInt128/base/5_2_route.log | tail -1 | grep -oE 'Elapsed time: [0-9:.]+|Peak memory: [0-9]+KB' | tr '\n' ' ')"
orfs finish 7200 || say "finish nonzero"
say "FMAX(SS): $(grep -E 'period_min' $RPT 2>/dev/null | tail -1) ; DRC: $(grep -c 'violation type' $D/reports/asap7/MeshInt128/base/5_route_drc.rpt 2>/dev/null)"
say "merged GDS: $(ls -l $R/6_1_merged.gds 2>/dev/null | awk '{printf "%.1f MB", $5/1e6}')"
say "power check: $(grep -c 'PSM-0038' $D/logs/asap7/MeshInt128/base/6_report.log 2>/dev/null) unconnected shapes"
say "corner models: $(VT=SLVT bash /home/sam/Geetus2.0/Systole/flow/common/write_corner_models.sh $R MeshInt128 $C3/PEClusterInt64 2>&1 | grep -E 'min period|Error' | tr '\n' ';')"
say "##### MESH FINAL COMPLETE #####"
