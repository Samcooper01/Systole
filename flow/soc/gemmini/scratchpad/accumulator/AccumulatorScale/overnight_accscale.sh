#!/usr/bin/env bash
# ============================================================================
# Overnight, unattended build of the AccumulatorScale MACRO (spread baseline).
# Goal: a clean routed macro + abstract (.lef/.lib) for the Scratchpad partition.
#
# Self-healing: if global route ends congested (GRT-0116), lower utilization and
# re-place, up to a few attempts. A 50 GB memory guard protects detailed route
# (kills the run rather than let global route blow the ceiling). All progress is
# timestamped into overnight_status.txt so it can be read in the morning.
# ============================================================================
set -uo pipefail

ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
D=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/accumulator/AccumulatorScale
PY=/usr/bin/python3
LOG=$D/overnight_run.log
SUM=$D/overnight_status.txt
ODB=$D/results/asap7/AccumulatorScale/base
CEIL_KB=$((50*1024*1024))
MEMFLAG=$D/.mem_abort

: > "$SUM"; : > "$LOG"; rm -f "$MEMFLAG"
stamp(){ date '+%F %T'; }
say(){ echo "[$(stamp)] $*" | tee -a "$SUM"; }

# run one ORFS make target in a clean env, under a timeout
runt(){
  local t=$1 tmo=$2
  say ">> make $t (timeout ${tmo}s)"
  ( cd "$ORFS/flow" && source "$ORFS/env.sh" >/dev/null 2>&1 && \
    timeout --signal=TERM "$tmo" make \
      DESIGN_CONFIG="$D/config.mk" WORK_HOME="$D" PYTHON_EXE="$PY" "$t" ) >> "$LOG" 2>&1
  local rc=$?; say "   make $t -> exit $rc"; return $rc
}

# set CORE_UTILIZATION in config.mk
set_util(){ sed -i -E "s/(CORE_UTILIZATION = )[0-9]+/\1$1/" "$D/config.mk"; say "   set CORE_UTILIZATION = $1"; }

# background memory guard: kill openroad if it approaches the 50 GB ceiling
guard(){
  while true; do
    for pid in $(pgrep -x openroad 2>/dev/null); do
      local rss; rss=$(awk '/VmRSS/{print $2}' /proc/$pid/status 2>/dev/null)
      if [ -n "${rss:-}" ] && [ "$rss" -gt "$CEIL_KB" ]; then
        say "!! openroad pid $pid RSS ${rss}KB > 50GB ceiling - killing (protect detailed route)"
        touch "$MEMFLAG"; kill -TERM "$pid" 2>/dev/null
      fi
    done
    sleep 20
  done
}
guard & GUARD=$!
trap 'kill $GUARD 2>/dev/null' EXIT

say "=== AccumulatorScale overnight macro build START (util=$(grep -oE 'CORE_UTILIZATION = [0-9]+' $D/config.mk | grep -oE '[0-9]+')) ==="

runt synth 3600      || { say "synth failed - aborting"; exit 1; }
runt floorplan 1800  || { say "floorplan failed - aborting"; exit 1; }
runt place 5400      || { say "place failed - aborting"; exit 1; }
runt cts 5400        || say "cts returned nonzero (continuing to route)"

# route with congestion self-heal
UTILS=(16 12 10)
attempt=0
while : ; do
  runt route 21600
  if [ -f "$ODB/5_route.odb" ]; then
    say "ROUTE SUCCESS (5_route.odb present) on attempt $((attempt+1))"; break
  fi
  if [ -f "$MEMFLAG" ]; then
    say "route aborted by MEMORY guard - NOT retrying (lower util would worsen memory). STOP."; break
  fi
  if grep -q "GRT-0116" "$LOG" 2>/dev/null && [ $attempt -lt ${#UTILS[@]} ]; then
    say "route hit GRT-0116 congestion - lowering util to ${UTILS[$attempt]} and re-placing"
    set_util "${UTILS[$attempt]}"
    runt floorplan 1800 && runt place 5400 && runt cts 5400
    attempt=$((attempt+1))
  else
    say "route failed and no more self-heal options (attempt $((attempt+1))). STOP."; break
  fi
done

if [ -f "$ODB/5_route.odb" ]; then
  runt finish 5400
  runt generate_abstract 3600
  say "=== DONE. finish + abstract attempted. Outputs in results/asap7/AccumulatorScale/base ==="
  ls "$ODB"/6_*.odb "$ODB"/../../../*/base/*.lef 2>/dev/null | sed 's|.*/|  out: |' | tee -a "$SUM"
else
  say "=== ENDED WITHOUT A ROUTED DESIGN. See overnight_run.log tail for cause. ==="
  tail -15 "$LOG" | sed 's/^/    /' | tee -a "$SUM"
fi
say "=== AccumulatorScale overnight build FINISHED ==="
