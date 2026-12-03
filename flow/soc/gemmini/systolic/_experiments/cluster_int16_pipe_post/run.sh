#!/bin/bash
set -uo pipefail
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
D=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/cluster_int16_pipe_post
C1=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/cluster_int4_slvt/results/asap7/PEClusterInt4/base
RPT=$D/reports/asap7/PEClusterInt16/base/6_finish.rpt; LOG=$D/run.log.summary; : > "$LOG"
say(){ echo "[$(date '+%F %T')] $*" | tee -a "$LOG"; }
orfs(){ ( env -i PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin HOME="$HOME" USER="${USER:-sam}" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash \
  bash -c "cd '$ORFS/flow' && source '$ORFS/env.sh' >/dev/null 2>&1 && timeout $2 make DESIGN_CONFIG='$D/config.mk' WORK_HOME='$D' PYTHON_EXE=/usr/bin/python3 '$1'" ) >> "$D/run.log" 2>&1; }
say "=== C2 with REGISTERED block boundaries (entry 27 test) ==="
for st in synth floorplan place cts route finish; do orfs $st 7200 || { say "$st nonzero"; [ "$st" = finish ] || { grep -iE "error" $D/run.log | tail -3 | sed 's/^/   /' | tee -a "$LOG"; exit 1; }; }; say "$st done"; done
say "FMAX(SS): $(grep -E 'period_min' $RPT 2>/dev/null | tail -1) ; DRC: $(grep -c 'violation type' $D/reports/asap7/PEClusterInt16/base/5_route_drc.rpt 2>/dev/null)"
say "corner models: $(VT=SLVT bash /home/sam/Geetus2.0/Systole/flow/common/write_corner_models.sh $D/results/asap7/PEClusterInt16/base PEClusterInt16 $C1/PEClusterInt4 2>&1 | grep -E 'min period|Error' | tr '\n' ';')"
say "=== DONE ==="
