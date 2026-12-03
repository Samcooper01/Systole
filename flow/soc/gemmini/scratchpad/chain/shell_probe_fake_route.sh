#!/bin/bash
# Continue the fake-abstract probe past its placement verdict: clock tree (repair skipped by config), a
# memory gate (the macro's detailed route holds 48 GB), routing, and the register-to-register sweep with
# the child libraries. Routability of the channels and the shell's routed timing; NOT pin access (the
# fake abstract has no child metal at its edges).
S=/home/sam/Geetus2.0/Systole; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; C=$S/flow/soc/gemmini/scratchpad/chain; T=$S/flow/_probe/Scratchpad_fake
run() { env -i PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin HOME="$HOME" USER=sam TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash \
  bash -c "cd '$ORFS/flow' && source '$ORFS/env.sh' >/dev/null 2>&1 && timeout $1 make DESIGN_CONFIG='$T/config.mk' WORK_HOME='$T' PYTHON_EXE=/usr/bin/python3 NUM_CORES=8 $2" >> $T/run.log 2>&1; }
until grep -qE 'PROBE END|PROBE: ' $C/shell_probe_fake.log 2>/dev/null; do sleep 120; done
grep -q 'within limit' $C/shell_probe_fake.log || { echo "PROBE ROUTE: placement verdict not within limit; not routing"; exit 1; }
echo "PROBE ROUTE START $(date)"
run 14400 cts; [ -f $T/results/asap7/Scratchpad/base/4_cts.odb ] || { echo "PROBE ROUTE: clock tree failed"; exit 1; }
echo "PROBE clock tree done $(date)"
n=0; while :; do a=$(awk '/MemAvailable/ {print int($2/1024)}' /proc/meminfo); [ "$a" -ge 35000 ] && break; [ $((n % 15)) -eq 0 ] && echo "PROBE route gate: ${a} MB available, waiting $(date +%H:%M)"; n=$((n+1)); sleep 120; done
echo "PROBE route gate passed $(date)"
run 43200 ""
if [ -f $T/results/asap7/Scratchpad/base/6_final.odb ]; then
  echo "_probe/Scratchpad_fake" > /tmp/.cv_probe.txt; line=$($S/tools/reg2reg_sweep.sh /tmp/.cv_probe.txt 2>/dev/null | tail -1); rm -f /tmp/.cv_probe.txt
  drc=$(grep -c 'violation type' $T/reports/asap7/Scratchpad/base/5_route_drc.rpt 2>/dev/null)
  echo "PROBE RESULT (fake abstract): $line   drc=${drc:-?}"
else echo "PROBE ROUTE: did not finish; see $T/run.log"; grep -E 'ERROR|Error' $T/run.log | tail -3 | cut -c1-160; fi
echo "PROBE ROUTE END $(date)"
