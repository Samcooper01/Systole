#!/bin/bash
# The 128x128 Mesh: four 64x64 macros, built on cluster_int64_v5 (840 MHz slow, 1084 MHz typical).
#
# Two things differ from every earlier attempt at this rung.
#
# The clock is hand-built. Clock-tree synthesis cannot build a multi-level tree for a rung that is
# pure macro (docs/pd-sticking-points.md entry 32), and here it failed hardest: all 64 of its clock
# buffers ended up stacked at x=1703.2, the only legal sites it could find, giving a 10,869 ps
# transition against a 160 ps limit and 2474 ps of skew. The H-tree places buffers on real row
# segments and marks them TIMING so synthesis leaves them alone.
#
# The router runs on 8 threads, not 32. Memory here scales with DIE AREA, not cell count: this is
# only 4 macros and about 104k standard cells, but the die is 3488um square, whose site grid is
# 4.2x the 64x64's, and detailed placement and clock tree both peaked at 36.7 GB. The detailed
# router keeps per-worker region data, so fewer workers is the one lever that lowers its peak.
# There is now 64 GB of swap behind that, so a spike costs time rather than the job.
set -uo pipefail
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
D=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/mesh_int128_v2
R=$D/results/asap7/MeshInt128/base; RPT=$D/reports/asap7/MeshInt128/base
LOG=$D/summary.log; : > "$LOG"
say(){ echo "[$(date '+%F %T')] $*" | tee -a "$LOG"; }
orfs(){ local st=$1 to=$2 nc=${3:-}
  ( env -i PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin HOME="$HOME" USER="${USER:-sam}" \
    TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash \
    bash -c "cd '$ORFS/flow' && source '$ORFS/env.sh' >/dev/null 2>&1 && \
             timeout $to make DESIGN_CONFIG='$D/config.mk' WORK_HOME='$D' PYTHON_EXE=/usr/bin/python3 \
             ${nc:+NUM_CORES=$nc} '$st'" ) >> "$D/run.log" 2>&1; }

# The child abstract and its timing models changed, so nothing downstream of synthesis is valid.
#
# Move the previous routed database aside instead of deleting it. This script deleting $R/5_*.odb
# on startup is what destroyed the only measured 128x128 result of 2026-09-20: that build's route
# had finished at 8 violations and been measured at 916.7 MHz typical, and the next run erased it
# before anything had been kept. A result that took 82 minutes to produce should not be removed by
# the act of starting the next experiment.
PREV=$D/prev_route_$(date +%m%d_%H%M)
if [ -f "$R/5_2_route.odb" ] || [ -f "$R/6_final.odb" ]; then
  mkdir -p $PREV
  for f in $R/5_2_route.odb $R/6_final.odb $R/6_final.spef $R/6_final.sdc; do
    [ -f "$f" ] && mv "$f" $PREV/
  done
  cp -a $D/reports/asap7/MeshInt128/base/. $PREV/ 2>/dev/null
  echo "[$(date '+%F %T')] previous build moved to $PREV" | tee -a "$LOG"
fi
rm -f $R/1_*.odb $R/1_*.sdc $R/2_*.odb $R/2_*.sdc $R/3_*.odb $R/3_*.sdc \
      $R/4_*.odb $R/4_*.sdc $R/5_*.odb $R/5_*.sdc $R/6_*.odb $R/6_*.sdc
say "=== Mesh 128x128 on cluster_int64_v5, hand-built clock, clock on M5-M8 ==="

for st in synth floorplan; do
  t0=$(date +%s); orfs $st 7200 || { say "$st FAILED"; exit 1; }
  say "$st done in $((($(date +%s)-t0)/60)) min"
done
say "macros placed: $(grep -cE 'MPL-0035] Macro .* placed' $D/logs/asap7/MeshInt128/base/2_2_floorplan_macro.log 2>/dev/null) (expect 4)"

# Pin-access gate, BEFORE committing to placement and a multi-hour route.
#
# This is not belt and braces. Skipping it on the first attempt at this build hid four unreachable
# clock pins that would have failed the route hours in: the block's own edge blockage comes back as
# an abstract obstruction over the very via-up zone it protects, and whether the per-pin carve
# leaves a usable window through it is luck. The automatic clock tree happened to leave a 0.09um
# hole and passed; the hand-built one left none and all four clock pins failed. A geometric check
# answers that in seconds.
C3LEF=$(grep -oE '^C3_ABS = .*' $D/config.mk | sed 's/.*= *//')/PEClusterInt64_coarse.lef
G=$(bash /home/sam/Geetus2.0/Systole/flow/common/pin_gate.sh $D MeshInt128 "$C3LEF" PEClusterInt64 2>&1 | grep "check_pin_access")
say "pin gate: $G"
case "$G" in
  *"; 0 NOT accessible") ;;
  *) say "PIN GATE FAILED: a macro pin the router cannot reach. Stopping before the route."; exit 1 ;;
esac

for st in place cts; do
  t0=$(date +%s); orfs $st 14400 || { say "$st FAILED"; exit 1; }
  say "$st done in $((($(date +%s)-t0)/60)) min"
done
say "clock: $(grep -E 'htree:' $D/logs/asap7/MeshInt128/base/4_1_cts.log 2>/dev/null | tail -1)"
say "skew after cts: $(awk '/report_clock_skew/{p=1} p&&/setup skew/{print $1; exit}' $RPT/4_cts_final.rpt 2>/dev/null) ps"

# Routing is the one stage that can still exhaust the machine. Wait for real headroom rather than
# starting into a full box; swap makes a spike survivable, not free.
W=0; until [ "$(free -g | awk '/^Mem:/{print $7}')" -ge 25 ] || [ $W -ge 240 ]; do
  [ $((W % 10)) -eq 0 ] && say "memory gate: $(free -g | awk '/^Mem:/{print $7}')g available, want 25g"
  sleep 60; W=$((W+1))
done

t0=$(date +%s); orfs route 86400 8 || say "route returned nonzero"
[ -f $R/5_route.odb ] || { say "ROUTE FAILED"; exit 1; }
say "route done in $((($(date +%s)-t0)/60)) min, $(grep -c 'violation type' $RPT/5_route_drc.rpt 2>/dev/null) violations"

t0=$(date +%s); orfs finish 14400 || say "finish returned nonzero"
say "finish done in $((($(date +%s)-t0)/60)) min"
say "FMAX any-path: $(grep -oE 'period_min = [0-9.]+ fmax = [0-9.]+' $RPT/6_finish.rpt 2>/dev/null | tail -1)"
say "skew routed: $(awk '/report_clock_skew/{p=1} p&&/setup skew/{print $1; exit}' $RPT/6_finish.rpt 2>/dev/null) ps"
say "=== Mesh DONE ==="
