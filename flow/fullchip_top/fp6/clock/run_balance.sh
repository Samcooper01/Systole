#!/bin/bash
# 2026-11-17: the clock balance on the fp6 clock-tree database, then typical-corner timing of the result.
# run_balance.sh [in.odb] [out.odb]; logs clock/balance.log and clock/tt_prop_bal.log; status in status.log.
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6; R=$P/results/asap7/ChipTop/base
IN=${1:-$R/4_1_cts.odb}; OUT=${2:-$R/4_1_cts_bal.odb}
echo "balance START $(date '+%I:%M %p')" >> $P/status.log
rm -f $OUT
ODB_IN=$IN SDC_IN=$R/3_place.sdc OTDIR=libs_onetree_e6 OUT_ODB=$OUT TCL=clock/balance.tcl LOG=clock/balance.log bash $P/run_tt_sta.sh
grep -q "BALANCE DONE" $P/clock/balance.log && [ -f $OUT ] || { echo "balance EXIT 1 $(date '+%I:%M %p')" >> $P/status.log; exit 1; }
echo "balance EXIT 0 $(date '+%I:%M %p')" >> $P/status.log
ODB_IN=$OUT SDC_IN=$R/3_place.sdc OTDIR=libs_onetree_e6 TCL=clock/tt_prop.tcl LOG=clock/tt_prop_bal.log bash $P/run_tt_sta.sh
echo "balance timing EXIT $(grep -c 'PROP DONE' $P/clock/tt_prop_bal.log) (1 = done) $(date '+%I:%M %p')" >> $P/status.log
