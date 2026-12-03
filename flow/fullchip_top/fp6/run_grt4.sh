#!/bin/bash
# 2026-11-17, chip top (fp6): global route of the balanced clock tree database with the five pin-access abstract fixes (pa/fix_masters.tcl) and the rail via cuts hidden (route/strip_db.tcl; the run before this one ran out of memory on them). The balanced database is copied straight
# to 4_cts.odb (do-4_cts would copy the unbalanced one). Antenna repair is skipped; routing layers come from clock/pre_grt.tcl.
# Global routing cells are 40 track pitches (stock 15; measured grid memory on the macros-only database: about 87 GB at 15, 21.7 at 30, 12.2 at 40, 5.4 at 60) through the patched binary (route/openroad_gcell_pitches.patch): the stock grid needs about 40 GB.
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6; R=$P/results/asap7/ChipTop/base
[ -s $R/4_1_cts_bal_pafix_nov1.odb ] && [ -s $R/4_cts.sdc ] || { echo "grt STOP: no balanced database or constraints" >> $P/status.log; exit 1; }
cp $R/4_1_cts_bal_pafix_nov1.odb $R/4_cts.odb
rm -f $R/5_1_grt.odb $R/5_1_grt-failed.odb
$P/mk.sh grt do-5_1_grt SKIP_ANTENNA_REPAIR=1 OPENROAD_EXE=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/tools/install/OpenROAD_gcell/bin/openroad GCELL_PITCHES_IN_TILE=${GCELL_PITCHES:-40}
[ -s $R/5_1_grt.odb ] || { echo "grt STOP: no global route database" >> $P/status.log; exit 1; }
