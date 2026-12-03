#!/bin/bash
# 2026-11-17: fp6 clock tree stage, second form: as clock/run_cts.sh but WITHOUT the tool's clock net repair
# (-repair_clock_nets). In the first run clock tree synthesis itself built every tree in under half a minute, then the
# repair phase (one clock net at a time on one thread, about 29,500 nets) printed nothing for 37 minutes. The trees the
# tool builds already carry repeaters along their long wires (path depth 17 on the port net, 15 on the trunk, 102 on
# the main register net), and every branch buffer of clock/pre_cts.tcl sits beside its macro's clock pin, so the
# repair has little left to do here. CTS_ARGS is given on the make command line; config.mk is not edited.
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6; R=$P/results/asap7/ChipTop/base
[ -s $R/3_place.odb ] && [ -s $R/3_place.sdc ] || { echo "cts STOP: no 3_place" >> $P/status.log; exit 1; }
rm -f $R/4_1_cts.odb
$P/mk.sh cts do-4_1_cts "CTS_ARGS=-sink_clustering_enable -no_insertion_delay"
[ -s $R/4_1_cts.odb ] || { echo "cts STOP: no clock tree database" >> $P/status.log; exit 1; }
