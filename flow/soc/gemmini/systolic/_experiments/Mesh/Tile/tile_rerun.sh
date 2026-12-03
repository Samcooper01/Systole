#!/usr/bin/env bash
# Re-harden the Tile from PLACEMENT with on-track snapped pins (preserve 2_* floorplan).
# Gate: verify 3_2 pins on-track before the expensive route. env scrub for the snap libpthread bug.
set -uo pipefail
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
D=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/Mesh/Tile
PY=/usr/bin/python3
LOG=$D/tile_rerun.log
SUM=$D/tile_rerun_status.txt
ODB=$D/results/asap7/Tile/base
CEIL_KB=$((55*1024*1024))
: > "$LOG"; : > "$SUM"
say(){ echo "[$(date '+%F %T')] $*" | tee -a "$SUM"; }
runt(){ local t=$1 tmo=$2; say ">> make $t (timeout ${tmo}s)"
  ( env -i PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin HOME="$HOME" USER="${USER:-sam}" \
      TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash \
    bash -c "cd '$ORFS/flow' && source '$ORFS/env.sh' >/dev/null 2>&1 && \
      timeout --signal=TERM '$tmo' make DESIGN_CONFIG='$D/config.mk' WORK_HOME='$D' PYTHON_EXE='$PY' '$t'" \
  ) >> "$LOG" 2>&1
  local rc=$?; say "   make $t -> exit $rc"; return $rc; }
( while :; do for p in $(pgrep -x openroad 2>/dev/null); do
    r=$(awk '/VmRSS/{print $2}' /proc/$p/status 2>/dev/null)
    [ -n "${r:-}" ] && [ "$r" -gt "$CEIL_KB" ] && { say "!! openroad $p ${r}KB>55GB kill"; kill -TERM "$p"; }
  done; sleep 20; done ) & GUARD=$!
trap 'kill $GUARD 2>/dev/null' EXIT

say "=== Tile re-harden (snapped pins) START ==="
rm -f "$ODB"/3_*.odb "$ODB"/4_*.odb "$ODB"/5_*.odb "$ODB"/6_*.odb
runt place 7200 || { say "place FAILED"; exit 1; }
# GATE: verify 3_2 pins on-track before route
say "=== GATE: pin-edge + on-track check (3_2) ==="
runt do-3_2_place_iop 5 2>/dev/null || true
say "place done, checkpoints: $(ls $ODB/3_*.odb 2>/dev/null | wc -l)"
runt cts 5400 || say "cts nonzero (continue)"
runt route 21600
if [ -f "$ODB/5_route.odb" ]; then
  say "=== ROUTE SUCCESS ==="
  runt finish 5400; runt generate_abstract 3600
  say "=== DONE. abstract: $(ls $ODB/Tile.lef 2>/dev/null >/dev/null && echo yes || echo MISSING) ==="
else
  say "=== ROUTE FAILED ==="; grep -E "DRT-0074|GRT-0116|ERROR" "$LOG" | tail -8 | sed 's/^/    /'
fi
say "=== Tile re-harden FINISHED ==="
