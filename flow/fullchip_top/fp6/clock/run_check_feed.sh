#!/bin/bash
# 2026-11-17: dry check of clock grouping version 2 on the placed database (clock/check_feed.tcl); log clock/check_feed.log.
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6; R=$P/results/asap7/ChipTop/base
echo "check_feed START $(date '+%I:%M %p')" >> $P/status.log
CG_MODE=check ODB_IN=$R/3_place.odb SDC_IN=$R/3_place.sdc OTDIR=libs_onetree_e6 MINLIBS=0 TCL=clock/check_feed.tcl LOG=clock/check_feed.log bash $P/run_tt_sta.sh
echo "check_feed EXIT $(tail -1 $P/clock/check_feed.log) $(date '+%I:%M %p')" >> $P/status.log
