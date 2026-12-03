#!/bin/bash
# Re-harden blocks with the post-global-route timing repair switched back ON.
#
# Why: twelve blocks carry `SKIP_INCREMENTAL_REPAIR = 1` although they contain no macros at all.
# The flag's justification is macro-specific: at the array rungs a child macro's internal clock
# insertion is not balanced against the parent's clock tree, so thousands of macro-boundary paths
# look hold-violating and the repair hits its buffer cap (RSZ-0060). A flat block has no macro
# boundary and no such paths, so the flag only costs it the one optimisation pass that runs after
# real routing parasitics are known. It shows in the netlist: Rocket misses its target by 507 ps
# with INVx1, OR3x2 and AO221x1 cells sitting on its critical path, which is what an un-resized
# path looks like.
#
# Each retry is built in its own directory so the existing result stays intact and comparable.
# Usage: repair_retry.sh <block path under flow/> [more...]
set -uo pipefail
S=/home/sam/Geetus2.0/Systole
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
NEED_GB=${NEED_GB:-30}
OUT=$S/flow/repair_retry
mkdir -p $OUT

wait_for_memory() {
  local w=0
  until [ "$(free -g | awk '/^Mem:/{print $7}')" -ge "$NEED_GB" ] || [ $w -ge 720 ]; do
    [ $((w % 20)) -eq 0 ] && echo "[$(date '+%T')] waiting for $NEED_GB GB, have $(free -g | awk '/^Mem:/{print $7}')"
    sleep 60; w=$((w+1))
  done
}

for rel in "$@"; do
  b=$(basename "$rel"); src=$S/flow/$rel; dst=$OUT/$b
  [ -f "$src/config.mk" ] || { echo "$b: no config at $src"; continue; }
  rm -rf $dst; mkdir -p $dst
  # Copy the block's own inputs, not its results: this is a rebuild, not a re-report.
  for f in $(ls $src | grep -vE '^(results|logs|reports|objects|run\.log|summary\.log|.*\.lock)$'); do
    cp -a "$src/$f" "$dst/" 2>/dev/null
  done
  # Keep any relative file list working from the new location.
  sed -i 's|^BLK_DIR := .*|BLK_DIR := $(dir $(lastword $(MAKEFILE_LIST)))|' $dst/config.mk
  if [ -f "$src/files.f" ]; then cp -a "$src/files.f" "$dst/files.f"; fi
  # The change under test.
  sed -i '/^export SKIP_INCREMENTAL_REPAIR/d' $dst/config.mk
  cat >> $dst/config.mk <<CFG

# Post-global-route timing repair left ON. The block has no macros, so the macro-boundary
# hold-violation storm that the skip exists for cannot occur here; switching it off only removed
# the optimisation pass that runs once real routing parasitics are known.
CFG
  dn=$(grep -oE '^export DESIGN_NAME *= *.*' $dst/config.mk | sed 's/.*= *//')

  wait_for_memory
  echo "[$(date '+%F %T')] $b: building with incremental repair enabled"
  t0=$(date +%s)
  ( env -i PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin HOME="$HOME" USER="${USER:-sam}" \
    TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash \
    bash -c "cd '$ORFS/flow' && source '$ORFS/env.sh' >/dev/null 2>&1 && \
             timeout 21600 make DESIGN_CONFIG='$dst/config.mk' WORK_HOME='$dst' \
             PYTHON_EXE=/usr/bin/python3 NUM_CORES=8" ) >> $dst/run.log 2>&1
  rc=$?
  mins=$((($(date +%s)-t0)/60))
  if [ ! -f "$dst/results/asap7/$dn/base/6_final.odb" ]; then
    echo "[$(date '+%F %T')] $b: FAILED after ${mins}m (rc=$rc); see $dst/run.log"; continue
  fi
  # Measure the RETRY, not the canonical block: reg2reg_sweep takes paths relative to flow/.
  echo "repair_retry/$b" > /tmp/.rr_$b.txt
  res=$($S/tools/reg2reg_sweep.sh /tmp/.rr_$b.txt 2>/dev/null | tail -1)
  rm -f /tmp/.rr_$b.txt
  drc=$(grep -c 'violation type' $dst/reports/asap7/$dn/base/5_route_drc.rpt 2>/dev/null)
  was=$(grep -oE 'reg2reg_tt_fmax_mhz [0-9.]+' $src/reports/asap7/$dn/base/reg2reg.txt 2>/dev/null | cut -d' ' -f2)
  echo "[$(date '+%F %T')] $b: ${mins}m, ${drc:-?} violations, was ${was:--} MHz typical -> $res"
done
