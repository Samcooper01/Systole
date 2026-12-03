#!/bin/bash
# Finish the 128x128 from where it already is: its placement and clock tree are current and its
# clock tree is balanced (3 branch points, legs 1702.6 vs 1702.7 um). Nothing is deleted, so a
# global route that already exists is reused and the run picks up at detailed routing.
#
# Run this from YOUR OWN terminal, not through Claude Code. Claude Code's memory watchdog stops
# background shells IT started when the system looks low, and this job peaks at about 57 GB on a
# 62 GB machine, which is close enough to that threshold that it has been stopped twice. A process
# you start yourself is not its to stop, and Claude can still watch the logs and measure the result.
#
#   cd /home/sam/Geetus2.0/Systole && ./tools/finish_mesh.sh
#
# About 50 minutes if the global route is reused, about an hour if it has to be redone.
set -uo pipefail
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
D=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/mesh_int128_v2
R=$D/results/asap7/MeshInt128/base; RPT=$D/reports/asap7/MeshInt128/base
LOG=$D/summary.log
say(){ echo "[$(date '+%F %T')] $*" | tee -a "$LOG"; }
orfs(){ ( env -i PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin HOME="$HOME" USER="${USER:-sam}" \
  TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash \
  bash -c "cd '$ORFS/flow' && source '$ORFS/env.sh' >/dev/null 2>&1 && \
           timeout 86400 make DESIGN_CONFIG='$D/config.mk' WORK_HOME='$D' PYTHON_EXE=/usr/bin/python3 \
           NUM_CORES=${NUM_CORES:-8} '$1'" ) >> "$D/run.log" 2>&1; }

[ -f "$R/4_cts.odb" ] || { say "no clock tree at $R/4_cts.odb; run run.sh instead"; exit 1; }
say "=== finishing the Mesh from its existing clock tree, ${NUM_CORES:-8} router threads ==="
say "clock: $(grep -E 'htree: [0-9]+ branch points' $D/logs/asap7/MeshInt128/base/4_1_cts.log | tail -1)"

t0=$(date +%s); orfs route || say "route returned nonzero"
[ -f "$R/5_2_route.odb" ] || { say "ROUTE DID NOT WRITE ITS DATABASE"; exit 1; }
say "route done in $((($(date +%s)-t0)/60)) min, $(grep -c 'violation type' $RPT/5_route_drc.rpt 2>/dev/null) violations"

t0=$(date +%s); orfs finish || say "finish returned nonzero"
say "finish done in $((($(date +%s)-t0)/60)) min"
say "skew routed: $(awk '/report_clock_skew/{p=1} p&&/setup skew/{print $1; exit}' $RPT/6_finish.rpt 2>/dev/null) ps"
say "=== Mesh DONE - ask Claude to measure both corners ==="
