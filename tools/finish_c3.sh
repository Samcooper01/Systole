#!/bin/bash
# Bake a chosen hand-built clock tree into a block's config and run it through to a finished layout.
#
# The clock tree parameters are written into config.mk rather than passed as environment variables,
# because every stage after this one reloads the design from its own config and a setting that
# lives only in a shell would silently revert. Usage: finish_c3.sh <block dir> <pitch um> <leaf>
set -uo pipefail
D=${1:?usage: finish_c3.sh <block dir> <repeater pitch um> <macro pins per leaf>}
P=${2:?pitch}; L=${3:?leaf}
S=/home/sam/Geetus2.0/Systole
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
DN=$(grep -oE '^export DESIGN_NAME *= *.*' "$D/config.mk" | sed 's/.*= *//')

# Replace any previous clock-tree block in the config, then append the chosen one.
sed -i '/^# --- hand-built clock tree/,/^# --- end hand-built clock tree/d' $D/config.mk
cat >> $D/config.mk <<CFG

# --- hand-built clock tree ---
# Clock-tree synthesis cannot build a multi-level tree here: this rung has no flip-flops of its
# own, so its 16 child macros all land in the macro sink bucket, the register bucket is empty, and
# the macro path is never entered (every -macro_clustering_* option is accepted and ignored). Its
# H-tree then stops after one level because bisecting 16 sinks gives 8 per sub-region and the stop
# threshold is 15, with no command-line way to change it. The result was two nets of fanout 8
# across a 1.7mm die, chopped into repeater chains by the resizer, and 559.6 ps of routed skew out
# of a 1501.6 ps period. See docs/pd-sticking-points.md entry 32.
export PRE_CTS_TCL = $S/flow/common/pre_cts_htree.tcl
export HTREE_PITCH_UM = $P
export HTREE_LEAF = $L
# --- end hand-built clock tree ---
CFG

R=$D/results/asap7/$DN/base
rm -f $R/4_*.odb $R/4_*.sdc $R/5_*.odb $R/5_*.sdc $R/6_*.odb $R/6_*.sdc
orfs(){ ( env -i PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin HOME="$HOME" USER="${USER:-sam}" \
  TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash \
  bash -c "cd '$ORFS/flow' && source '$ORFS/env.sh' >/dev/null 2>&1 && \
           timeout 21600 make DESIGN_CONFIG='$D/config.mk' WORK_HOME='$D' PYTHON_EXE=/usr/bin/python3 '$1'" \
  ) >> $D/run.log 2>&1; }

for st in cts route finish; do
  # Routing is the only stage here that needs real memory; do not start it into a full machine.
  if [ "$st" = route ]; then
    free_gb=$(free -g | awk '/^Mem:/{print $7}')
    while [ "${free_gb:-0}" -lt 20 ]; do
      echo "[$(date '+%T')] waiting for memory: ${free_gb}GB available, need 20GB" | tee -a $D/summary.log
      sleep 300; free_gb=$(free -g | awk '/^Mem:/{print $7}')
    done
  fi
  t0=$(date +%s)
  orfs $st || { echo "[$(date '+%T')] $st FAILED" | tee -a $D/summary.log; exit 1; }
  echo "[$(date '+%F %T')] $st done in $((($(date +%s)-t0)/60)) min" | tee -a $D/summary.log
done

echo "=== result ==="
grep -oE 'period_min = [0-9.]+ fmax = [0-9.]+' $D/reports/asap7/$DN/base/6_finish.rpt | tail -1
awk '/report_clock_skew/{p=1} p&&/latency|setup skew/{print} p&&/setup skew/{exit}' $D/reports/asap7/$DN/base/6_finish.rpt
echo "drc: $(grep -c 'violation type' $D/reports/asap7/$DN/base/5_route_drc.rpt 2>/dev/null) violations"
