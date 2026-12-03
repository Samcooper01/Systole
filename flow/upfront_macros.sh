#!/usr/bin/env bash
# ============================================================================
# Upfront macro batch: prepare the abstracts the top integration needs.
#  1) generate_abstract on Tile, Rocket, VectorBackend (already at 6_final)  -- quick
#  2) harden AccumulatorMem from scratch (spread baseline, GRT-0116 self-heal) -- full
# Robust: per-target timeouts, failures do not abort the batch, timestamped summary,
# 50 GB memory guard. Read flow/upfront_status.txt for progress.
# ============================================================================
set -uo pipefail
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
PY=/usr/bin/python3
SUM=/home/sam/Geetus2.0/Systole/flow/upfront_status.txt
CEIL_KB=$((50*1024*1024))
: > "$SUM"
stamp(){ date '+%F %T'; }
say(){ echo "[$(stamp)] $*" | tee -a "$SUM"; }

runt(){ # dir target timeout
  local d=$1 t=$2 tmo=$3
  say ">> $(basename $d): make $t (timeout ${tmo}s)"
  # SCRUBBED env: this session inherited VS Code snap vars (LOCPATH, GTK/GIO paths)
  # that make openroad load /snap/core20/.../libpthread.so.0 -> undefined __libc_pthread_init,
  # which kills the 6_report / abstract steps. env -i with a clean PATH avoids the snap libs;
  # env.sh then layers the ORFS tools on top.
  ( env -i PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin \
        HOME="$HOME" USER="${USER:-sam}" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash \
      bash -c "cd '$ORFS/flow' && source '$ORFS/env.sh' >/dev/null 2>&1 && \
        timeout --signal=TERM '$tmo' make DESIGN_CONFIG='$d/config.mk' WORK_HOME='$d' PYTHON_EXE='$PY' '$t'" \
  ) >> "$d/upfront.log" 2>&1
  local rc=$?; say "   $(basename $d) $t -> exit $rc"; return $rc
}

set_util(){ sed -i -E "s/(CORE_UTILIZATION = )[0-9]+/\1$2/" "$1/config.mk"; say "   $(basename $1) util -> $2"; }

harden(){ # dir  (full flow, spread self-heal, then abstract)
  local d=$1 dn; dn=$(basename "$d")
  local base; base=$(ls -d $d/results/asap7/*/base 2>/dev/null|head -1)
  runt "$d" synth 5400     || { say "$dn synth failed - skip"; return 1; }
  base=$(ls -d $d/results/asap7/*/base 2>/dev/null|head -1)
  runt "$d" floorplan 1800 || { say "$dn floorplan failed - skip"; return 1; }
  runt "$d" place 7200     || { say "$dn place failed - skip"; return 1; }
  runt "$d" cts 5400       || say "$dn cts nonzero (continue)"
  local utils=(16 12 10) a=0
  while : ; do
    runt "$d" route 21600
    [ -f "$base/5_route.odb" ] && { say "$dn ROUTE SUCCESS (attempt $((a+1)))"; break; }
    if grep -q "GRT-0116" "$d/upfront.log" 2>/dev/null && [ $a -lt ${#utils[@]} ]; then
      say "$dn GRT-0116 - lower util ${utils[$a]}, re-place"
      set_util "$d" "${utils[$a]}"; runt "$d" floorplan 1800 && runt "$d" place 7200 && runt "$d" cts 5400
      a=$((a+1))
    else say "$dn route unresolved - stop"; break; fi
  done
  [ -f "$base/5_route.odb" ] && { runt "$d" finish 5400; runt "$d" generate_abstract 3600; }
}

# background memory guard
( while : ; do
    for pid in $(pgrep -x openroad 2>/dev/null); do
      rss=$(awk '/VmRSS/{print $2}' /proc/$pid/status 2>/dev/null)
      [ -n "${rss:-}" ] && [ "$rss" -gt "$CEIL_KB" ] && { say "!! openroad $pid RSS ${rss}KB>50GB - kill"; kill -TERM "$pid"; }
    done; sleep 20
  done ) & GUARD=$!
trap 'kill $GUARD 2>/dev/null' EXIT

say "=== UPFRONT MACRO BATCH START ==="

# 1) quick abstracts on already-finished blocks
for d in \
  /home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/Mesh/Tile \
  /home/sam/Geetus2.0/Systole/flow/soc/core/RocketTile/Rocket \
  /home/sam/Geetus2.0/Systole/flow/soc/core/vector/VectorBackend ; do
  runt "$d" generate_abstract 3600
  ls $d/results/asap7/*/base/*.lef >/dev/null 2>&1 && say "   $(basename $d) abstract OK" || say "   $(basename $d) abstract MISSING"
done

# 2) harden the new AccumulatorMem macro
harden /home/sam/Geetus2.0/Systole/flow/soc/gemmini/accumulator/AccumulatorMem

say "=== UPFRONT MACRO BATCH DONE ==="
