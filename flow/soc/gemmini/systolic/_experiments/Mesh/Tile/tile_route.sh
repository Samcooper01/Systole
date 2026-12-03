#!/usr/bin/env bash
# Tile: cts -> route -> finish -> generate_abstract -> detailed_abstract, on the corrected
# on-track/correct-side pins. Reuses 3_place.odb. env scrub (snap bug) + 55GB memory guard.
set -uo pipefail
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
D=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/Mesh/Tile
DA=/home/sam/Geetus2.0/Systole/flow/common/detailed_abstract.tcl
PY=/usr/bin/python3
LOG=$D/tile_route.log; SUM=$D/tile_route_status.txt
ODB=$D/results/asap7/Tile/base
CEIL_KB=$((55*1024*1024))
: > "$LOG"; : > "$SUM"
say(){ echo "[$(date '+%F %T')] $*" | tee -a "$SUM"; }
runt(){ local t=$1 tmo=$2; say ">> make $t (timeout ${tmo}s)"
  ( env -i PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin HOME="$HOME" USER="${USER:-sam}" \
      TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash \
    bash -c "cd '$ORFS/flow' && source '$ORFS/env.sh' >/dev/null 2>&1 && \
      timeout --signal=TERM '$tmo' make DESIGN_CONFIG='$D/config.mk' WORK_HOME='$D' PYTHON_EXE='$PY' '$t'" \
  ) >> "$LOG" 2>&1; local rc=$?; say "   make $t -> exit $rc"; return $rc; }
( while :; do for p in $(pgrep -x openroad 2>/dev/null); do
    r=$(awk '/VmRSS/{print $2}' /proc/$p/status 2>/dev/null)
    [ -n "${r:-}" ] && [ "$r" -gt "$CEIL_KB" ] && { say "!! openroad $p ${r}KB>55GB kill"; kill -TERM "$p"; }
  done; sleep 20; done ) & GUARD=$!
trap 'kill $GUARD 2>/dev/null' EXIT

say "=== Tile FULL (corrected pins: on-track + inward pads) START ==="
# FULL: place first (pin geometry changed -> 3_2 must regenerate). Keep 2_* floorplan.
rm -f "$ODB"/3_*.odb "$ODB"/4_*.odb "$ODB"/5_*.odb "$ODB"/6_*.odb
runt place 7200 || { say "place FAILED"; exit 1; }
# GATE: 3_2 pins applied cleanly (0 PPL-0070) before the expensive route
ppl=$(grep -c PPL-0070 "$D/logs/asap7/Tile/base/3_2_place_iop.log" 2>/dev/null || echo 0)
say "   GATE 3_2: PPL-0070=$ppl (want 0)"; [ "$ppl" -gt 0 ] && { say "pins rejected - stop"; exit 1; }
runt cts 5400   || say "cts nonzero (continue)"
runt route 21600
if [ ! -f "$ODB/5_route.odb" ]; then
  say "=== ROUTE FAILED ==="; grep -E "DRT-0074|DRT-0255|GRT-0116|\[ERROR" "$LOG" | tail -12 | sed 's/^/    /'
  say "=== STOPPED (no route) ==="; exit 1
fi
say "=== ROUTE SUCCESS ==="
runt finish 5400 || say "finish nonzero (continue)"
runt generate_abstract 3600 || { say "generate_abstract FAILED"; exit 1; }
say ">> detailed_abstract (WORK=$D)"
( env -i PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin HOME="$HOME" USER="${USER:-sam}" \
    TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash WORK="$D" \
  bash -c "cd '$ORFS/flow' && source '$ORFS/env.sh' >/dev/null 2>&1 && openroad -exit '$DA'" \
) >> "$LOG" 2>&1; say "   detailed_abstract -> exit $?"
say "=== DONE. abstract: $(ls $ODB/Tile.lef >/dev/null 2>&1 && echo present || echo MISSING) ==="
grep -iE "grown|obstruction" "$LOG" | tail -3 | sed 's/^/    /'
say "=== Tile route-onward FINISHED ==="
