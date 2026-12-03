#!/bin/bash
# fp6 finalize, 11-20 rerun: window L only (B, T, R are in 5_3_fill_R.odb), then the placement check over all windows.
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6; R=$P/results/asap7/ChipTop/base
B=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/tools/install/OpenROAD_gcell/bin/openroad
$P/mk.sh fill_L2 run RUN_SCRIPT=$P/route/finalize_fill.tcl OPENROAD_EXE=$B FILL_IN=$R/5_3_fill_R.odb FILL_OUT=$R/5_3_fill_L.odb DW_ONLY=L
if ! grep -q 'FINALIZE STEP DONE' $P/run_fill_L2.log || [ ! -s $R/5_3_fill_L.odb ]; then echo "fill STOP at window L (rerun)" >> $P/status.log; exit 1; fi
mv $R/5_3_fill_L.odb $R/5_3_fillcell.odb; rm -f $R/5_3_fill_R.odb; echo "fill OK: 5_3_fillcell.odb $(date '+%I:%M %p')" >> $P/status.log
$P/mk.sh fill_check run RUN_SCRIPT=$P/route/finalize_fill.tcl OPENROAD_EXE=$B FILL_IN=$R/5_3_fillcell.odb FILL_CHECK=1
echo "fill check $(grep -c 'FINALIZE CHECK PASSED' $P/run_fill_check.log) (1 = passed) $(date '+%I:%M %p')" >> $P/status.log
