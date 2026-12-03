#!/bin/bash
# write path faces the SRAMs (pin map wp1) + channel fence; gated at every stage (2026-10-21)
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; D=$S/flow/_probe/Scratchpad_fake; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; R=$D/results/asap7/Scratchpad/base
LOG=$C/wp1_result.log; : > $LOG; : > $C/wp1_run.log
say(){ echo "$(date +%H:%M:%S) $*" | tee -a $LOG; }
mk(){ env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout $1 make DESIGN_CONFIG=$D/config.mk WORK_HOME=$D PYTHON_EXE=/usr/bin/python3 NUM_CORES=8 GPL_TIMING_DRIVEN=1 $2" >> $C/wp1_run.log 2>&1; }
err(){ grep -E 'ERROR|\] Error [12]|FENCE ERROR|no such variable' $C/wp1_run.log | grep -v RSZ-2005 | tail -4 | tee -a $LOG; }
say "WP1 START: floorplan + io placement"
mk 1800 $R/3_2_place_iop.odb; [ -f $R/3_2_place_iop.odb ] || { say "STOP: floorplan / io placement failed"; err; exit 1; }
say "floorplan ok; global placement with the channel fence"
mk 5400 $R/3_3_place_gp.odb; [ -f $R/3_3_place_gp.odb ] || { say "STOP: global placement failed"; err; exit 1; }
grep -E '^FENCE wr_chan|^UNFENCE' $C/wp1_run.log | tail -2 | tee -a $LOG
grep -q '^FENCE wr_chan.*: [1-9]' $C/wp1_run.log || { say "STOP: the fence matched no cells"; exit 1; }
# check the queue's own flops and logic, not the resizer's buffers (they sit along nets to distant loads)
{ echo "read_db $R/3_3_place_gp.odb"; cat $C/wp1_where.tcl; } > $C/wp1_span_run.tcl
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "source $ORFS/env.sh >/dev/null 2>&1 && timeout 600 openroad -exit -no_init -no_splash $C/wp1_span_run.tcl" > $C/wp1_span.log 2>&1
grep -E 'FLOPS' $C/wp1_span.log | tee -a $LOG
read p5 p95 < <(grep '^write_dispatch_q FLOPS' $C/wp1_span.log | sed -E 's#.*y p5/p50/p95 = *([0-9.]+)/ *[0-9.]+/ *([0-9.]+).*#\1 \2#')
ymin=$p5; ymax=$p95
if [ -z "$ymin" ] || ! awk -v a="$ymin" -v b="$ymax" 'BEGIN{exit !(a >= 700 && b <= 900)}'; then say "STOP: write_dispatch_q flops not in the channel (y p5-p95 $ymin-$ymax)"; exit 2; fi
say "write_dispatch_q in the channel (y $ymin-$ymax); detailed placement"
mk 3600 "$R/3_place.odb $R/3_place.sdc"; [ -f $R/3_place.odb ] && [ -f $R/3_place.sdc ] || { say "STOP: detailed placement failed"; err; exit 1; }
say "placed; slow-corner gate"
D=$D bash $C/place_check.sh >> $LOG 2>&1
say "GATE DONE"
