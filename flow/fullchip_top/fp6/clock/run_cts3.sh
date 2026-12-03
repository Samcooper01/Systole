#!/bin/bash
# 2026-11-17: fp6 clock tree stage, third form: clock grouping version 2 (clock/pre_cts_v2.tcl: register groups no
# wider than 300 um that cover no macro, every net above them hand-built from repeaters along free channels, the
# clock gates kept whole). As run_cts2.sh otherwise: no clock net repair. Both variables are given on the make command
# line; config.mk is not edited.
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6; R=$P/results/asap7/ChipTop/base
[ -s $R/3_place.odb ] && [ -s $R/3_place.sdc ] || { echo "cts STOP: no 3_place" >> $P/status.log; exit 1; }
rm -f $R/4_1_cts.odb
$P/mk.sh cts3 do-4_1_cts "CTS_ARGS=-sink_clustering_enable -no_insertion_delay" "PRE_CTS_TCL=$P/clock/pre_cts_v2.tcl"
[ -s $R/4_1_cts.odb ] || { echo "cts STOP: no clock tree database" >> $P/status.log; exit 1; }
