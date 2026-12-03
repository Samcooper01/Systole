#!/bin/bash
# Full ORFS run of the AccumulatorSubsystem macro, in three legs with a memory gate before each
# heavy one (2026-10-05): the detailed route peaks at 48 GB on this 62 GB machine and was killed by
# the kernel once (2026-09-27), and a gate that only checks at launch says nothing about the state
# three hours later. Each gate WAITS for MemAvailable instead of starting into the wall.
#   leg 1  synthesis .. clock tree     (under 10 GB)
#   leg 2  global route                (25 GB)        gate: GRT_NEED_MB, default 28000
#   leg 3  detailed route .. finish    (48 GB)        gate: DRT_NEED_MB, default 50000
S=/home/sam/Geetus2.0/Systole; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
D=${D:-$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem}; DN=AccumulatorSubsystem; R=$D/results/asap7/$DN/base
C=$S/flow/soc/gemmini/scratchpad/chain; GLOG=$C/accsub_build_gates.log
t0=$(date +%s)
run() { env -i PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin HOME="$HOME" USER=sam TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash \
  bash -c "cd '$ORFS/flow' && source '$ORFS/env.sh' >/dev/null 2>&1 && timeout $1 make DESIGN_CONFIG='$D/config.mk' WORK_HOME='$D' PYTHON_EXE=/usr/bin/python3 NUM_CORES=8 $2" >> $D/run.log 2>&1; }
wait_mem() { n=0; while :; do a=$(awk '/MemAvailable/ {print int($2/1024)}' /proc/meminfo); [ "$a" -ge "$1" ] && { echo "$(date +%m-%d_%H:%M) gate $2: ${a} MB available (need $1): go" >> $GLOG; return; }
  [ $((n % 15)) -eq 0 ] && echo "$(date +%m-%d_%H:%M) gate $2: ${a} MB available (need $1): waiting" >> $GLOG; n=$((n+1)); sleep 120; done; }
run 14400 cts
[ -f $R/4_cts.odb ] || { echo "$DN: FAILED before global route after $((($(date +%s)-t0)/60))m; see $D/run.log"; exit 1; }
wait_mem ${GRT_NEED_MB:-28000} global-route
run 28800 "$R/5_1_grt.odb"
[ -f $R/5_1_grt.odb ] || { echo "$DN: FAILED in global route after $((($(date +%s)-t0)/60))m; see $D/run.log"; exit 1; }
wait_mem ${DRT_NEED_MB:-47000} detailed-route
run 43200 ""
rc=$?; mins=$((($(date +%s)-t0)/60))
if [ -f "$R/6_final.odb" ]; then
  echo "${D#$S/flow/}" > /tmp/.cv_accsub.txt
  line=$($S/tools/reg2reg_sweep.sh /tmp/.cv_accsub.txt 2>/dev/null | tail -1); rm -f /tmp/.cv_accsub.txt
  drc=$(grep -c 'violation type' $D/reports/asap7/$DN/base/5_route_drc.rpt 2>/dev/null)
  echo "$DN: $line   drc=${drc:-?}  ${mins}m"
else
  echo "$DN: FAILED rc=$rc after ${mins}m; see $D/run.log"
fi
