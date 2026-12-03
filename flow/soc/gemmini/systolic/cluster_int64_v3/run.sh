#!/bin/bash
# C3 rebuilt on the DEFAULT-CLOCK 16x16 abstract. Re-timing the existing C3 against the three
# available C2 models gave 741 / 838 / 794 MHz slow and 926 / 1088 / 1037 typical: the model C3 was
# originally built on was the worst of the three, and the difference is entirely in the arcs each
# C2 hands upward (arc sums 1065 vs 907 vs 861 ps), not in C2's own frequency.
set -uo pipefail
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; C=/home/sam/Geetus2.0/Systole/flow/common
D=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/cluster_int64_v3
C2=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/cluster_int16_slvt_defcts/results/asap7/PEClusterInt16/base
R=$D/results/asap7/PEClusterInt64/base; RPT=$D/reports/asap7/PEClusterInt64/base/6_finish.rpt
LOG=$D/summary.log; : > "$LOG"
say(){ echo "[$(date '+%F %T')] $*" | tee -a "$LOG"; }
orfs(){ ( env -i PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin HOME="$HOME" USER="${USER:-sam}" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash \
  bash -c "cd '$ORFS/flow' && source '$ORFS/env.sh' >/dev/null 2>&1 && timeout $2 make DESIGN_CONFIG='$D/config.mk' WORK_HOME='$D' PYTHON_EXE=/usr/bin/python3 '$1'" ) >> "$D/run.log" 2>&1; }
say "=== C3 rebuild: default-clock C2 abstract AND 6.032um channels ==="
for st in synth floorplan; do orfs $st 3600 || { say "$st FAILED"; exit 1; }; say "$st done"; done
say "pin gate: $(bash $C/pin_gate.sh $D PEClusterInt64 $C2/PEClusterInt16.lef PEClusterInt16 2>&1 | tail -1)"
for st in place cts; do orfs $st 7200 || { say "$st FAILED"; exit 1; }; say "$st done"; done
W=0; until [ "$(free -g | awk '/Mem:/{print $7}')" -ge 28 ] || [ $W -ge 480 ]; do [ $((W % 15)) -eq 0 ] && say "memory gate: $(free -g | awk '/Mem:/{print $7}')g, need 28g"; sleep 60; W=$((W+1)); done
orfs route 43200 || say "route nonzero"
[ -f $R/5_route.odb ] || { say "ROUTE FAILED"; exit 1; }
say "route done: $(grep -E 'Number of violations' $D/logs/asap7/PEClusterInt64/base/5_2_route.log | tail -1 | grep -oE '[0-9]+')"
orfs finish 7200 || say "finish nonzero"
say "FMAX(SS): $(grep -oE 'period_min = [0-9.]+ fmax = [0-9.]+' $RPT 2>/dev/null | tail -1) ; DRC $(grep -c 'violation type' $D/reports/asap7/PEClusterInt64/base/5_route_drc.rpt 2>/dev/null)"
say "corner models: $(VT=SLVT bash $C/write_corner_models.sh $R PEClusterInt64 $C2/PEClusterInt16 2>&1 | grep -E 'min period|Error' | tr '\n' ';')"
say "=== C3 v2 DONE ==="
