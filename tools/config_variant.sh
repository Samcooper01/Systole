#!/bin/bash
# Rebuild a block with extra config lines appended, in its own directory, and report both corners.
#
# Usage: config_variant.sh <block dir> <tag> <config line> [more lines...]
# Example: config_variant.sh flow/soc/core/rocket/Rocket arith 'export SWAP_ARITH_OPERATORS = 1'
set -uo pipefail
D=${1:?block dir}; TAG=${2:?tag}; shift 2
S=/home/sam/Geetus2.0/Systole; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
NEED_GB=${NEED_GB:-18}
b=$(basename $D); DN=$(grep -oE '^export DESIGN_NAME *= *.*' $D/config.mk | sed 's/.*= *//')
dst=$S/flow/repair_retry/${b}_$TAG
rm -rf $dst; mkdir -p $dst
for f in $(ls $D | grep -vE '^(results|logs|reports|objects|run\.log|summary\.log|cts_sweep\.log|cts_trials|prev_route.*|.*\.lock|\.cts_last_sig)$'); do
  cp -a "$D/$f" "$dst/" 2>/dev/null
done
sed -i 's|^BLK_DIR := .*|BLK_DIR := $(dir $(lastword $(MAKEFILE_LIST)))|' $dst/config.mk
{ echo; echo "# variant: $TAG"; for l in "$@"; do echo "$l"; done; } >> $dst/config.mk
w=0; until [ "$(free -g | awk '/^Mem:/{print $7}')" -ge "$NEED_GB" ] || [ $w -ge 480 ]; do sleep 60; w=$((w+1)); done
t0=$(date +%s)
( env -i PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin HOME="$HOME" USER="${USER:-sam}" \
  TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash \
  bash -c "cd '$ORFS/flow' && source '$ORFS/env.sh' >/dev/null 2>&1 && \
           timeout ${TIMEOUT_S:-21600} make DESIGN_CONFIG='$dst/config.mk' WORK_HOME='$dst' \
           PYTHON_EXE=/usr/bin/python3 NUM_CORES=${NUM_CORES:-8}" ) >> $dst/run.log 2>&1
mins=$((($(date +%s)-t0)/60))
if [ ! -f "$dst/results/asap7/$DN/base/6_final.odb" ]; then
  echo "$b/$TAG: FAILED after ${mins}m; see $dst/run.log"
  grep -iE "^\[ERROR|^ERROR" $dst/run.log | tail -2; exit 1
fi
echo "repair_retry/${b}_$TAG" > /tmp/.cv_$b$TAG.txt
line=$($S/tools/reg2reg_sweep.sh /tmp/.cv_$b$TAG.txt 2>/dev/null | tail -1)
rm -f /tmp/.cv_$b$TAG.txt
drc=$(grep -c 'violation type' $dst/reports/asap7/$DN/base/5_route_drc.rpt 2>/dev/null)
echo "$b/$TAG: $line   drc=${drc:-?}  ${mins}m"
