#!/bin/bash
# Harden one block, in place, in its own directory.
#
# Takes the directory itself rather than a name, so it works on a canonical block directory under
# flow/soc (the one that mirrors the RTL hierarchy) and on a scratch retry directory alike. The
# environment is wiped before the flow runs: a stale variable from the calling shell silently
# changes the build, and that has cost real debugging time.
#
# A stage gets four hours unless STAGE_TIMEOUT says otherwise. The earlier one-hour limit killed
# LoopConv mid-route while its violation count was still falling (30607 -> 1024), which reads as a
# design failure and is not one. The big blocks routed for 25 minutes at a loose target, and the
# 900 ps ask multiplies that several times over.
#
# Usage: flow/common/harden_block.sh <block directory> [stage ...]
set -uo pipefail
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
D=$(cd "$1" && pwd); shift
STAGES=${*:-"synth floorplan place cts route finish"}
DES=$(grep -oE '^export DESIGN_NAME *= *.*' $D/config.mk | sed 's/.*= *//')

# One run per directory. Two flows sharing a WORK_HOME write the same stage logs and databases and
# delete each other's temporaries; the visible symptom is a stage dying on
# "mv: cannot stat .../5_2_route.tmp.log", which looks like a routing failure and is not one.
exec 9>"$D/.harden.lock"
if ! flock -n 9; then
  echo "harden_block: $DES is already building in $D; refusing to start a second run"
  exit 3
fi
LOG=$D/summary.log; : > "$LOG"
say(){ echo "[$(date '+%F %T')] $*" | tee -a "$LOG"; }
orfs(){ ( env -i PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin HOME="$HOME" USER="${USER:-sam}" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash \
  bash -c "cd '$ORFS/flow' && source '$ORFS/env.sh' >/dev/null 2>&1 && timeout $2 make DESIGN_CONFIG='$D/config.mk' WORK_HOME='$D' PYTHON_EXE=/usr/bin/python3 '$1'" ) >> "$D/run.log" 2>&1; }
say "=== $DES in $(basename $D) ==="
for st in $STAGES; do
  orfs $st ${STAGE_TIMEOUT:-14400} || { say "$st nonzero"; [ "$st" = finish ] || { grep -iE "error" $D/run.log | tail -3 | sed 's/^/   /' | tee -a "$LOG"; exit 1; }; }
done
R=$D/reports/asap7/$DES/base/6_finish.rpt
say "$DES: $(grep -oE 'period_min = [0-9.]+ fmax = [0-9.]+' $R 2>/dev/null | tail -1) ; DRC $(grep -c 'violation type' $D/reports/asap7/$DES/base/5_route_drc.rpt 2>/dev/null)"
say "=== DONE ==="
