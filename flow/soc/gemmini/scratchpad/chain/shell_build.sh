#!/bin/bash
S=/home/sam/Geetus2.0/Systole; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
C=$S/flow/soc/gemmini/scratchpad/chain; D=$S/flow/soc/gemmini/scratchpad/Scratchpad
t0=$(date +%s)
# Sam, 2026-10-06 night: nothing that is guaranteed to fail. The shell runs only when the marker says its
# RTL and abstract have passed the fake-abstract probe (chain/overnight_writer.sh creates it).
[ -f $C/SHELL_GO ] || { echo "Scratchpad/shell: HELD (no $C/SHELL_GO marker: the writer patch is not verified yet)"; exit 3; }
ENVRUN() { env -i PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin HOME="$HOME" USER=sam TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash \
  bash -c "cd '$ORFS/flow' && source '$ORFS/env.sh' >/dev/null 2>&1 && timeout $1 make DESIGN_CONFIG='$D/config.mk' WORK_HOME='$D' PYTHON_EXE=/usr/bin/python3 NUM_CORES=8 $2"; }
# pin-access gate (ladder rule 8, now for every macro): floorplan and placement first, then check every
# accumulator-macro pin with the router itself, and stop before clock-tree synthesis if any pin has no access.
ACC_ABS=$(grep -E '^ACC_ABS *= *' $D/config.mk | tail -1 | sed 's/.*= *//'); ACC_LEF=$ACC_ABS/AccumulatorSubsystem_coarse.lef; [ -f "$ACC_LEF" ] || ACC_LEF=""
ENVRUN 7200 floorplan >> $D/run.log 2>&1
[ -f $D/results/asap7/Scratchpad/base/2_floorplan.odb ] || { echo "Scratchpad/shell: FLOORPLAN FAILED; see $D/run.log"; exit 1; }
# the router's reader needs every block pin placed (it crashed on the bare floorplan) and the standard
# cells legal (unlegalized overlaps gave 290 false refusals after io placement, 2026-09-27), so the
# gate runs after detailed placement: the stages global route needs anyway, so it costs nothing extra
ENVRUN 21600 place >> $D/run.log 2>&1
[ -f $D/results/asap7/Scratchpad/base/3_place.odb ] || { echo "Scratchpad/shell: PLACEMENT FAILED; see $D/run.log"; exit 1; }
# placement timing gate (Sam, 2026-10-06): no routing before the placed database proves the block can reach
# the target. Slow-corner reg-to-reg with the child libraries; stop if beyond PLACE_MAX_NEG_PS below zero.
bash $C/place_check.sh > $C/place_check_out.txt 2>&1; prc=$?; cat $C/place_check_out.txt | grep -E 'VERDICT|PLACE_R2R' | head -3
[ $prc -eq 0 ] || { echo "Scratchpad/shell: STOPPED AT THE PLACEMENT GATE: $(grep VERDICT $C/place_check_out.txt)"; exit 2; }
if [ -n "$ACC_LEF" ]; then
  # geometric checker (seconds; advisory: it was calibrated on Metal 5 cluster pins and over-flags Metal 4 edge pins)
  bash $S/flow/common/pin_gate.sh $D Scratchpad "$ACC_LEF" AccumulatorSubsystem > $C/shell_pin_gate.txt 2>&1
  echo "geometric pin check: $(tail -1 $C/shell_pin_gate.txt | cut -c1-120)"
  # the router's own pin-access pass on the floorplan (the command that refused the macro pins at the
  # start of global route on 2026-09-26): minutes to an hour, and it is the ground truth. It runs inside
  # the ORFS environment (make run) with the same load_design prelude global_route.tcl uses; a plain
  # openroad call on the bare database crashed in the via encoder on 2026-09-27. Stop before placement
  # on the first refused pin, and on any run that does not print its OK line (a crash is not a pass).
  ENVRUN 7200 "RUN_SCRIPT=$S/flow/common/pa_gate.tcl RUN_LOG_NAME_STEM=pa_gate run" > $C/shell_router_pa.log 2>&1; rc=$?
  if grep -q 'DRT-0073' $C/shell_router_pa.log; then echo "Scratchpad/shell: ROUTER PIN GATE FAILED: $(grep -m1 DRT-0073 $C/shell_router_pa.log | cut -c1-120)"; exit 1; fi
  if ! grep -q 'ROUTER PIN ACCESS OK' $C/shell_router_pa.log; then echo "Scratchpad/shell: ROUTER PIN GATE DID NOT COMPLETE (rc=$rc): $(grep -m1 -iE 'error|signal' $C/shell_router_pa.log | cut -c1-120)"; exit 1; fi
  echo "router pin gate: rc=$rc 0 refused pins, $(grep -oE 'Complete [0-9]+ pins' $C/shell_router_pa.log | tail -1)"
fi
# clock tree first (under 15 GB), then a memory gate before the routes: the shell's route is estimated at
# 20 to 30 GB and another session's flow may be routing at the same time (coordination 2026-10-05)
ENVRUN 14400 cts >> $D/run.log 2>&1
[ -f $D/results/asap7/Scratchpad/base/4_cts.odb ] || { echo "Scratchpad/shell: CLOCK TREE FAILED; see $D/run.log"; exit 1; }
GL=$C/shell_build_gates.log; n=0; while :; do a=$(awk '/MemAvailable/ {print int($2/1024)}' /proc/meminfo); [ "$a" -ge "${ROUTE_NEED_MB:-35000}" ] && { echo "$(date +%m-%d_%H:%M) shell route gate: ${a} MB available: go" >> $GL; break; }; [ $((n % 15)) -eq 0 ] && echo "$(date +%m-%d_%H:%M) shell route gate: ${a} MB available (need ${ROUTE_NEED_MB:-35000}): waiting" >> $GL; n=$((n+1)); sleep 120; done
ENVRUN 43200 "" >> $D/run.log 2>&1
rc=$?; mins=$((($(date +%s)-t0)/60))
if [ -f "$D/results/asap7/Scratchpad/base/6_final.odb" ]; then
  echo "soc/gemmini/scratchpad/Scratchpad" > /tmp/.cv_shell.txt
  line=$($S/tools/reg2reg_sweep.sh /tmp/.cv_shell.txt 2>/dev/null | tail -1); rm -f /tmp/.cv_shell.txt
  drc=$(grep -c 'violation type' $D/reports/asap7/Scratchpad/base/5_route_drc.rpt 2>/dev/null)
  echo "Scratchpad/shell: $line   drc=${drc:-?}  ${mins}m"
else
  echo "Scratchpad/shell: FAILED rc=$rc after ${mins}m; see $D/run.log"
fi
