#!/bin/bash
# fp6 finalize: filler one window per process (B T R L), then a placement check over all windows; the result is
# 5_3_fillcell.odb. Each step must print FINALIZE STEP DONE or the chain stops; 5_2_route.odb is never changed.
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6; R=$P/results/asap7/ChipTop/base
B=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/tools/install/OpenROAD_gcell/bin/openroad
IN=$R/5_2_route.odb
for w in B T R L; do
  OUT=$R/5_3_fill_$w.odb
  $P/mk.sh fill_$w run RUN_SCRIPT=$P/route/finalize_fill.tcl OPENROAD_EXE=$B FILL_IN=$IN FILL_OUT=$OUT DW_ONLY=$w
  if ! grep -q 'FINALIZE STEP DONE' $P/run_fill_$w.log || [ ! -s $OUT ]; then echo "fill STOP at window $w" >> $P/status.log; exit 1; fi
  [ "$IN" != "$R/5_2_route.odb" ] && rm -f $IN
  IN=$OUT
done
mv $IN $R/5_3_fillcell.odb; echo "fill OK: 5_3_fillcell.odb $(date '+%I:%M %p')" >> $P/status.log
$P/mk.sh fill_check run RUN_SCRIPT=$P/route/finalize_fill.tcl OPENROAD_EXE=$B FILL_IN=$R/5_3_fillcell.odb FILL_CHECK=1
echo "fill check $(grep -c 'FINALIZE CHECK PASSED' $P/run_fill_check.log) (1 = passed) $(date '+%I:%M %p')" >> $P/status.log
