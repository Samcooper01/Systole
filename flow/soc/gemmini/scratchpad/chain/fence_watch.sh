#!/bin/bash
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; D=$S/flow/_probe/Scratchpad_fake; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; R=$D/results/asap7/Scratchpad/base
LOG=$C/fence_result.log; : > $LOG
say(){ echo "$(date +%H:%M:%S) $*" | tee -a $LOG; }
realerr(){ grep -E 'make\[[0-9]+\]: \*\*\*|\] Error [12]|FENCE ERROR|can.t read .* no such variable' $C/fence_run.log 2>/dev/null | grep -v RSZ-2005; }
for i in $(seq 1 240); do
  [ -f $R/3_3_place_gp.odb ] && break
  if [ -n "$(realerr)" ]; then say "GP FAILED"; realerr | tail -4 | tee -a $LOG; exit 1; fi
  sleep 20
done
[ -f $R/3_3_place_gp.odb ] || { say "GP timed out / no odb"; exit 1; }
say "GP done; checking fence placement"
{ echo "read_db $R/3_3_place_gp.odb"; cat $C/span_check.tcl; } > $C/span_run.tcl
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "source $ORFS/env.sh >/dev/null 2>&1 && timeout 600 openroad -exit -no_init -no_splash $C/span_run.tcl" > $C/span.log 2>&1
grep -E '^GRP|SPAN DONE' $C/span.log | tee -a $LOG
wy=$(grep '^GRP write_dispatch_q' $C/span.log | awk '{print $6}')
if [ -z "$wy" ] || awk -v y="$wy" 'BEGIN{exit !(y < 1400)}'; then
  say "STOP: write_dispatch_q did not move into the band (ymin=$wy); fence not effective"; exit 2; fi
say "fence took (write_dispatch_q ymin=$wy, in band); continuing to detailed place + gate"
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout 3600 make DESIGN_CONFIG=$D/config.mk WORK_HOME=$D PYTHON_EXE=/usr/bin/python3 NUM_CORES=8 GPL_TIMING_DRIVEN=1 $R/3_place.odb" >> $C/fence_run.log 2>&1
[ -f $R/3_place.odb ] || { say "detailed place failed"; tail -4 $C/fence_run.log | tee -a $LOG; exit 1; }
say "detailed place done; running slow-corner gate"
D=$D bash $C/place_check.sh >> $LOG 2>&1
say "GATE DONE"
