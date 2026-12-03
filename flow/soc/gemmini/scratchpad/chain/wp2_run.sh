#!/bin/bash
# wp2: move-in output on the bottom edge between the SRAM write gaps + two channel fences; gated (2026-10-21)
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; D=$S/flow/_probe/Scratchpad_fake; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; R=$D/results/asap7/Scratchpad/base
LOG=$C/wp2_result.log; : > $LOG; : > $C/wp2_run.log
say(){ echo "$(date +'%I:%M:%S %p') $*" | tee -a $LOG; }
mk(){ env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout $1 make DESIGN_CONFIG=$D/config.mk WORK_HOME=$D PYTHON_EXE=/usr/bin/python3 NUM_CORES=8 GPL_TIMING_DRIVEN=1 $2" >> $C/wp2_run.log 2>&1; }
orun(){ env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "source $ORFS/env.sh >/dev/null 2>&1 && timeout $1 openroad -exit -no_init -no_splash $2"; }
err(){ grep -E 'ERROR|\] Error [12]|FENCE ERROR|no such variable' $C/wp2_run.log | grep -v RSZ-2005 | tail -4 | tee -a $LOG; }
say "WP2 START: floorplan + io placement"
mk 1800 $R/3_2_place_iop.odb; [ -f $R/3_2_place_iop.odb ] || { say "STOP: floorplan / io placement failed"; err; exit 1; }
say "floorplan ok; global placement with two channel fences"
mk 5400 $R/3_3_place_gp.odb; [ -f $R/3_3_place_gp.odb ] || { say "STOP: global placement failed"; err; exit 1; }
grep -E '^FENCE (mvin_rep|wr_chan)|^UNFENCE' $C/wp2_run.log | tail -3 | tee -a $LOG
for f in mvin_rep wr_chan; do grep -q "^FENCE $f.*: [1-9]" $C/wp2_run.log || { say "STOP: fence $f matched no cells"; exit 1; }; done
{ echo "read_db $R/3_3_place_gp.odb"; cat $C/wp2_where.tcl; } > $C/wp2_span_run.tcl
orun 600 $C/wp2_span_run.tcl > $C/wp2_span.log 2>&1
grep -E 'FLOPS' $C/wp2_span.log | tee -a $LOG
for g in write_dispatch_q mvin_scale_pixel_repeater; do
  read a b < <(grep "^$g FLOPS" $C/wp2_span.log | sed -E 's#.*y p5/p50/p95 = *([0-9.]+)/ *[0-9.]+/ *([0-9.]+).*#\1 \2#')
  if [ -z "$a" ] || ! awk -v a="$a" -v b="$b" 'BEGIN{exit !(a >= 700 && b <= 900)}'; then say "STOP: $g flops not in the channel (y p5-p95 $a-$b)"; exit 2; fi
done
say "both groups' flops in the channel; detailed placement"
mk 3600 "$R/3_place.odb $R/3_place.sdc"; [ -f $R/3_place.odb ] && [ -f $R/3_place.sdc ] || { say "STOP: detailed placement failed"; err; exit 1; }
say "placed; slow-corner gate"
D=$D bash $C/place_check.sh >> $LOG 2>&1
say "GATE DONE; congestion estimate"
if [ -f $C/rudy.tcl ]; then { echo "read_db $R/3_place.odb"; echo "set TAG wp2"; cat $C/rudy.tcl; } > $C/wp2_rudy_run.tcl; orun 3600 $C/wp2_rudy_run.tcl > $C/wp2_rudy.log 2>&1; grep -E '^RUDY' $C/wp2_rudy.log | tee -a $LOG; fi
say "WP2 DONE"
