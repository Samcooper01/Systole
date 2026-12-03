#!/bin/bash
# 2026-11-17: dry test of the clock grouping and balance scripts on the fp5 floorplan database (nothing is placed)
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6; T=$P/clock/test
ODB_IN=$P/../fp5/results/asap7/ChipTop/base/2_4_floorplan_pdn.odb OTDIR=libs_onetree_e6 MINLIBS=0 OUT_ODB=$T/pre.odb TCL=clock/test/test_pre.tcl LOG=clock/test/test_pre.log bash $P/run_tt_sta.sh
grep -q "TEST PRE DONE" $T/test_pre.log || exit 1
ODB_IN=$T/pre.odb SDC_IN=$T/pre.odb.sdc OTDIR=libs_onetree_e6 OUT_ODB=$T/bal.odb BAL_NO_LEGALIZE=1 BAL_PASSES=2 TCL=clock/balance.tcl LOG=clock/test/test_bal.log bash $P/run_tt_sta.sh
