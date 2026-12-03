#!/usr/bin/env bash
# Harden the Mesh (16 Tile macros + interconnect) to a routed macro + abstract.
# Clean env (snap scrub), GRT-0116 self-heal, 50 GB memory guard.
set -uo pipefail
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
D=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/Mesh
PY=/usr/bin/python3
SUM=$D/mesh_status.txt
LOG=$D/mesh_run.log
ODB=$D/results/asap7/Mesh/base
CEIL_KB=$((55*1024*1024))
: > "$SUM"; : > "$LOG"
stamp(){ date '+%F %T'; }
say(){ echo "[$(stamp)] $*" | tee -a "$SUM"; }
runt(){ local t=$1 tmo=$2
  say ">> make $t (timeout ${tmo}s)"
  ( env -i PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin HOME="$HOME" USER="${USER:-sam}" \
        TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash \
      bash -c "cd '$ORFS/flow' && source '$ORFS/env.sh' >/dev/null 2>&1 && \
        timeout --signal=TERM '$tmo' make DESIGN_CONFIG='$D/config.mk' WORK_HOME='$D' PYTHON_EXE='$PY' '$t'" \
  ) >> "$LOG" 2>&1
  local rc=$?; say "   make $t -> exit $rc"; return $rc
}
set_util(){ sed -i -E "s/(CORE_UTILIZATION  = )[0-9]+/\1$1/" "$D/config.mk"
  rm -f "$ODB"/2_*.odb "$ODB"/3_*.odb "$ODB"/4_*.odb; say "   util -> $1 (cleared placement)"; }
( while :; do for p in $(pgrep -x openroad 2>/dev/null); do
    r=$(awk '/VmRSS/{print $2}' /proc/$p/status 2>/dev/null)
    [ -n "${r:-}" ] && [ "$r" -gt "$CEIL_KB" ] && { say "!! openroad $p ${r}KB>55GB - kill"; kill -TERM "$p"; }
  done; sleep 20; done ) & GUARD=$!
trap 'kill $GUARD 2>/dev/null' EXIT

say "=== Mesh harden START ==="
runt synth 5400      || { say "synth failed"; exit 1; }
runt floorplan 3600  || { say "floorplan failed"; exit 1; }
runt place 7200      || { say "place failed"; exit 1; }
runt cts 5400        || say "cts nonzero (continue)"
utils=(40 35 30); a=0
while :; do
  runt route 21600
  [ -f "$ODB/5_route.odb" ] && { say "ROUTE SUCCESS (attempt $((a+1)))"; break; }
  if grep -q "GRT-0116" "$LOG" 2>/dev/null && [ $a -lt ${#utils[@]} ]; then
    say "GRT-0116 - lower util ${utils[$a]}, re-place"; set_util "${utils[$a]}"
    runt floorplan 3600 && runt place 7200 && runt cts 5400; a=$((a+1))
  else say "route unresolved - stop"; break; fi
done
if [ -f "$ODB/5_route.odb" ]; then
  runt finish 5400; runt generate_abstract 3600
  say "=== DONE. abstract: $(ls $ODB/Mesh.lef 2>/dev/null && echo yes || echo MISSING) ==="
else say "=== ENDED WITHOUT ROUTE ==="; tail -12 "$LOG" | sed 's/^/    /'; fi
say "=== Mesh harden FINISHED ==="
