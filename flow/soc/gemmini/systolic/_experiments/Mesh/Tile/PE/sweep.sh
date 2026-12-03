#!/usr/bin/env bash
# ============================================================================
# flow/PE/sweep.sh - clock-period sweep for one Systole PE (PE_16384).
#
# Runs the full ORFS RTL->GDS flow at several target clock periods to find the
# Fmax (maximum clock frequency) knee: the tightest period at which post-route
# timing still closes, and how area/power trade against frequency.
#
# Each period gets its own ORFS FLOW_VARIANT (clk<ps>), so outputs never clobber
# each other. Everything lands in this repo (WORK_HOME here); ORFS stays read-only.
# The period is injected via SYSTOLE_CLK_PS, which constraint.sdc reads.
#
# Usage (from flow/PE):   ./sweep.sh
# ============================================================================
set -uo pipefail

ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
HERE="$(cd "$(dirname "$0")" && pwd)"
DESIGN="$HERE/config.mk"
PYTHON=/usr/bin/python3

# Target periods in ps (brackets the ~1674 ps stressed floor seen earlier).
PERIODS=(1000 1250 1500 1750 2000)

SUMMARY="$HERE/sweep_summary.txt"
printf "%-10s %-11s %-10s %-15s %-10s %-10s %-7s %s\n" \
  period_ps target_GHz wns_ps period_min_ps fmax_MHz area_um2 util status > "$SUMMARY"

# shellcheck disable=SC1091
source "$ORFS/env.sh"
cd "$ORFS/flow"

for p in "${PERIODS[@]}"; do
  export SYSTOLE_CLK_PS="$p"
  V="clk${p}"
  echo "=================== sweep point: period ${p} ps (variant ${V}) ==================="
  make DESIGN_CONFIG="$DESIGN" WORK_HOME="$HERE" PYTHON_EXE="$PYTHON" FLOW_VARIANT="$V" finish \
       > "$HERE/logs_${V}.txt" 2>&1
  rc=$?

  RPT="$HERE/reports/asap7/PE_16384/${V}/6_finish.rpt"
  LOG="$HERE/logs/asap7/PE_16384/${V}/6_report.log"

  tgt_ghz=$(awk "BEGIN{printf \"%.3f\", 1000.0/${p}}")
  if [[ -f "$RPT" ]]; then
    wns=$(grep -m1 'wns max'           "$RPT" | awk '{print $3}')
    pmin=$(grep -m1 'core_clock period_min' "$RPT" | awk '{print $4}')
    fmax=$(grep -m1 'core_clock period_min' "$RPT" | awk '{print $7}')
    area=$(grep -m1 'Design area' "$LOG" 2>/dev/null | awk '{print $3}')
    util=$(grep -m1 'Design area' "$LOG" 2>/dev/null | awk '{print $5}')
    status=$(awk "BEGIN{print (${wns:-0} >= 0) ? \"MET\" : \"VIOLATED\"}")
  else
    wns=NA; pmin=NA; fmax=NA; area=NA; util=NA; status="FLOW_FAIL(rc=$rc)"
  fi

  printf "%-10s %-11s %-10s %-15s %-10s %-10s %-7s %s\n" \
    "$p" "$tgt_ghz" "${wns:-NA}" "${pmin:-NA}" "${fmax:-NA}" "${area:-NA}" "${util:-NA}" "$status" >> "$SUMMARY"
  echo "--- running summary ---"; cat "$SUMMARY"
done

echo
echo "=================== SWEEP COMPLETE ==================="
cat "$SUMMARY"
