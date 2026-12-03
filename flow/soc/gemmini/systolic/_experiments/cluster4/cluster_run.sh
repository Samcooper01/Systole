#!/usr/bin/env bash
# Harden the 4x4 PE cluster (16 PE macros abut). Small + low memory. Full flow from synth.
set -uo pipefail
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
D=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/cluster4
DA=/home/sam/Geetus2.0/Systole/flow/common/detailed_abstract.tcl
LOG=$D/cluster_run.log; SUM=$D/cluster_status.txt
ODB=$D/results/asap7/PECluster4/base
: > "$LOG"; : > "$SUM"
say(){ echo "[$(date '+%F %T')] $*" | tee -a "$SUM"; }
runt(){ local t=$1 tmo=$2; say ">> make $t"
  ( env -i PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin HOME="$HOME" USER="${USER:-sam}" \
      TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash \
    bash -c "cd '$ORFS/flow' && source '$ORFS/env.sh' >/dev/null 2>&1 && \
      timeout $tmo make DESIGN_CONFIG='$D/config.mk' WORK_HOME='$D' PYTHON_EXE=/usr/bin/python3 '$t'" \
  ) >> "$LOG" 2>&1; local rc=$?; say "   $t -> $rc"; return $rc; }
say "=== 4x4 cluster harden START ==="
runt synth 3600      || { say "synth FAILED"; grep -iE "error|not found" "$LOG"|tail -6|sed 's/^/    /'; exit 1; }
runt floorplan 1800  || { say "floorplan FAILED"; exit 1; }
runt place 3600      || { say "place FAILED"; exit 1; }
# report inter-PE wire lengths / peak mem after place
say "   place peak mem: $(grep -oE 'Peak memory: [0-9]+' "$LOG"|tail -1)"
runt cts 1800        || say "cts nonzero"
runt route 7200
if [ ! -f "$ODB/5_route.odb" ]; then say "ROUTE FAILED"; grep -E "DRT-0074|DRT-0206|GRT-0116|\[ERROR" "$LOG"|tail -8|sed 's/^/    /'; exit 1; fi
say "=== ROUTE OK (peak mem $(grep -oE 'Peak memory: [0-9]+ *KB'|tail -1 < "$LOG")) ==="
runt finish 1800 || say "finish nonzero"
runt generate_abstract 1800 || { say "gen_abstract FAILED"; exit 1; }
( env -i PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin HOME="$HOME" USER="${USER:-sam}" \
    TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 WORK="$D" \
  bash -c "cd '$ORFS/flow' && source '$ORFS/env.sh' >/dev/null 2>&1 && openroad -exit '$DA'" ) >> "$LOG" 2>&1
say "   detailed_abstract -> $?"
say "=== CLUSTER DONE. abstract: $(ls $ODB/PECluster4.lef >/dev/null 2>&1 && echo yes || echo MISSING) ==="
