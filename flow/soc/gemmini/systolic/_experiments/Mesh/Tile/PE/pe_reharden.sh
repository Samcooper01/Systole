#!/usr/bin/env bash
# Re-harden the PE with aligned pins (place->route->abstract). PE is tiny (30.6um) so fast+light.
set -uo pipefail
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
D=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/Mesh/Tile/PE
DA=/home/sam/Geetus2.0/Systole/flow/common/detailed_abstract.tcl
LOG=$D/pe_reharden.log; SUM=$D/pe_reharden_status.txt
ODB=$D/results/asap7/PE_16384/base
: > "$LOG"; : > "$SUM"
say(){ echo "[$(date '+%F %T')] $*" | tee -a "$SUM"; }
runt(){ local t=$1 tmo=$2; say ">> make $t"
  ( env -i PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin HOME="$HOME" USER="${USER:-sam}" \
      TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash \
    bash -c "cd '$ORFS/flow' && source '$ORFS/env.sh' >/dev/null 2>&1 && \
      timeout $tmo make DESIGN_CONFIG='$D/config.mk' WORK_HOME='$D' PYTHON_EXE=/usr/bin/python3 '$t'" \
  ) >> "$LOG" 2>&1; local rc=$?; say "   $t -> $rc"; return $rc; }
say "=== PE re-harden (aligned pins) START ==="
rm -f "$ODB"/3_*.odb "$ODB"/4_*.odb "$ODB"/5_*.odb "$ODB"/6_*.odb
runt place 1800 || { say "place FAILED"; exit 1; }
ppl=$(grep -c PPL-0070 "$D/logs/asap7/PE_16384/base/3_2_place_iop.log" 2>/dev/null || echo 0)
say "   GATE 3_2 PPL-0070=$ppl"
runt cts 1800 || say "cts nonzero"
runt route 3600
if [ ! -f "$ODB/5_route.odb" ]; then say "ROUTE FAILED"; grep -E "DRT-0074|GRT-0116|ERROR" "$LOG"|tail -6|sed 's/^/    /'; exit 1; fi
say "=== ROUTE OK ==="
runt finish 1800 || say "finish nonzero"
runt generate_abstract 1800 || { say "gen_abstract FAILED"; exit 1; }
( env -i PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin HOME="$HOME" USER="${USER:-sam}" \
    TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 WORK="$D" \
  bash -c "cd '$ORFS/flow' && source '$ORFS/env.sh' >/dev/null 2>&1 && openroad -exit '$DA'" ) >> "$LOG" 2>&1
say "   detailed_abstract -> $?"
say "=== PE DONE. abstract: $(ls $ODB/PE_16384.lef >/dev/null 2>&1 && echo yes || echo MISSING) ==="
