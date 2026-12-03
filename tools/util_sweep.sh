#!/bin/bash
# Rebuild a block at several core utilizations and report both corners.
#
# Why utilization: a block whose period is wire-heavy gets faster when the die shrinks, because
# every net gets shorter. A block whose period is cell-heavy does not, and the denser placement
# only buys congestion. Which one a block is cannot be read off its reports, so measure it.
#
# Rocket is the case this was written for: it needs 1.9 percent to reach 1 GHz typical, its clock
# contributes only 48 ps of skew that no clock-tree setting would move (six trials, three of them
# bit-identical to the default), and it sits at 50 percent utilization with zero violations, so
# there is room to go denser.
#
# Usage: util_sweep.sh <block dir> <util> [more utils...]
set -uo pipefail
D=${1:?usage: util_sweep.sh <block dir> <util> [util...]}; shift
S=/home/sam/Geetus2.0/Systole; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
NEED_GB=${NEED_GB:-25}
b=$(basename $D); DN=$(grep -oE '^export DESIGN_NAME *= *.*' $D/config.mk | sed 's/.*= *//')
printf "%-28s %10s %10s %10s %s\n" "trial" "slow" "typical" "violations" "minutes"
for u in "$@"; do
  dst=$S/flow/repair_retry/${b}_u$u
  rm -rf $dst; mkdir -p $dst
  for f in $(ls $D | grep -vE '^(results|logs|reports|objects|run\.log|summary\.log|cts_sweep\.log|cts_trials|.*\.lock)$'); do
    cp -a "$D/$f" "$dst/" 2>/dev/null
  done
  sed -i 's|^BLK_DIR := .*|BLK_DIR := $(dir $(lastword $(MAKEFILE_LIST)))|' $dst/config.mk
  sed -i "s|^export CORE_UTILIZATION .*|export CORE_UTILIZATION  = $u|" $dst/config.mk
  grep -q "^export CORE_UTILIZATION" $dst/config.mk || echo "export CORE_UTILIZATION  = $u" >> $dst/config.mk
  w=0; until [ "$(free -g | awk '/^Mem:/{print $7}')" -ge "$NEED_GB" ] || [ $w -ge 480 ]; do sleep 60; w=$((w+1)); done
  t0=$(date +%s)
  ( env -i PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin HOME="$HOME" USER="${USER:-sam}" \
    TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash \
    bash -c "cd '$ORFS/flow' && source '$ORFS/env.sh' >/dev/null 2>&1 && \
             timeout 21600 make DESIGN_CONFIG='$dst/config.mk' WORK_HOME='$dst' \
             PYTHON_EXE=/usr/bin/python3 NUM_CORES=8" ) >> $dst/run.log 2>&1
  mins=$((($(date +%s)-t0)/60))
  if [ ! -f "$dst/results/asap7/$DN/base/6_final.odb" ]; then
    printf "%-28s %10s %10s %10s %s\n" "util $u" "FAILED" "-" "-" "$mins"; continue
  fi
  echo "repair_retry/${b}_u$u" > /tmp/.us_$b.txt
  line=$($S/tools/reg2reg_sweep.sh /tmp/.us_$b.txt 2>/dev/null | tail -1)
  rm -f /tmp/.us_$b.txt
  drc=$(grep -c 'violation type' $dst/reports/asap7/$DN/base/5_route_drc.rpt 2>/dev/null)
  printf "%-28s %s   drc=%s  %sm\n" "util $u" "$line" "${drc:-?}" "$mins"
done
