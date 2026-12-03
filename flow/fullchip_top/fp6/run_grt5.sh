#!/bin/bash
# 2026-11-17, chip top (fp6): global route attempt 5. Balanced clock tree database with the pin-access abstract fixes and
# the rail via cuts hidden (4_1_cts_bal_pafix_nov1.odb), patched binary at 40 track pitches per routing cell, and the lean
# script route/grt_lean.tcl (no timing work inside the routing session). Memory of the tool is sampled every 20 s into
# run_grt_mem.log.
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6; R=$P/results/asap7/ChipTop/base
[ -s $R/4_1_cts_bal_pafix_nov1.odb ] && [ -s $R/4_cts.sdc ] || { echo "grt STOP: no balanced database or constraints" >> $P/status.log; exit 1; }
cp $R/4_1_cts_bal_pafix_nov1.odb $R/4_cts.odb
rm -f $R/5_1_grt.odb $R/5_1_grt-failed.odb $R/4_cts_pa.odb
( while sleep 20; do echo "$(date '+%I:%M:%S %p') $(ps -C openroad -o rss= | awk '{s+=$1} END {printf "%.1f GB", s/1048576}') | $(tail -1 $P/run_grt.log | cut -c1-90)"; done ) > $P/run_grt_mem.log 2>&1 &
SP=$!
$P/mk.sh grt run RUN_SCRIPT=$P/route/grt_lean.tcl OPENROAD_EXE=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/tools/install/OpenROAD_gcell/bin/openroad GCELL_PITCHES_IN_TILE=${GCELL_PITCHES:-40}
kill $SP
[ -s $R/5_1_grt.odb ] || { echo "grt STOP: no global route database" >> $P/status.log; exit 1; }
