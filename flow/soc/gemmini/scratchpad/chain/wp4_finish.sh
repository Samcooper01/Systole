#!/bin/bash
# wp4: patches 0019 and 0020, zero-writer fenced with the reader; (wp3 was: patch 0018 (pixel repeater response queue) + reader response on the right edge with the reader, TileLink
# crossbar and queues fenced beside the writer; full clean (the shell RTL changed); gated (2026-10-21)
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; D=$S/flow/_probe/Scratchpad_fake; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; R=$D/results/asap7/Scratchpad/base
LOG=$C/wp4_result.log; 
say(){ echo "$(date +'%I:%M:%S %p') $*" | tee -a $LOG; }
mk(){ env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout $1 make DESIGN_CONFIG=$D/config.mk WORK_HOME=$D PYTHON_EXE=/usr/bin/python3 NUM_CORES=8 GPL_TIMING_DRIVEN=1 $2" >> $C/wp4_run.log 2>&1; }
orun(){ env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "source $ORFS/env.sh >/dev/null 2>&1 && timeout $1 openroad -exit -no_init -no_splash $2"; }
err(){ grep -E 'ERROR|\] Error [12]|FENCE ERROR|no such variable' $C/wp4_run.log | grep -v RSZ-2005 | tail -4 | tee -a $LOG; }
LOG=$C/wp4_result.log
say "continuing: zero-writer module and repeater are in the reader strip (x 823-834); the stop counted its unfenced output queue"
mk 3600 "$R/3_place.odb $R/3_place.sdc"; [ -f $R/3_place.odb ] && [ -f $R/3_place.sdc ] || { say "STOP: detailed placement failed"; err; exit 1; }
say "placed; slow-corner gate"
D=$D bash $C/place_check.sh >> $LOG 2>&1
say "GATE DONE; congestion estimate"
if [ -f $C/rudy.tcl ]; then { echo "read_db $R/3_place.odb"; echo "set TAG wp4"; cat $C/rudy.tcl; } > $C/wp4_rudy_run.tcl; orun 3600 $C/wp4_rudy_run.tcl > $C/wp4_rudy.log 2>&1; grep -E '^RUDY' $C/wp4_rudy.log | tee -a $LOG; fi
{ libs=$(cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && make DESIGN_CONFIG="$D/config.mk" print-SS_LIB_FILES 2>/dev/null | tail -1 | sed 's/^[^:]*: //')
  ACC=$(grep -E '^ACC_ABS *= *' $D/config.mk | tail -1 | sed 's/.*= *//')
  echo "source $ORFS/flow/platforms/asap7/liberty_suppressions.tcl"; for lf in $libs /home/sam/eda/srams_systole/mem_ext/mem_ext.lib $ACC/AccumulatorSubsystem_ss.lib; do echo "read_liberty $lf"; done
  echo "read_db $R/3_place.odb"; echo "read_sdc $R/3_place.sdc"; echo "source $ORFS/flow/platforms/asap7/setRC.tcl"; echo "estimate_parasitics -placement"; cat $C/wp2_analysis.tcl; } > $C/wp4_analysis_run.tcl
orun 2400 $C/wp4_analysis_run.tcl > $C/wp4_analysis.log 2>&1
grep -E '^(FAILING|FAM)' $C/wp4_analysis.log | head -10 | tee -a $LOG
sed -e '/^proc ps/,$d' $C/wp4_analysis_run.tcl > $C/wp4_causes_run.tcl; cat $C/wp3_rest2.tcl >> $C/wp4_causes_run.tcl
orun 2400 $C/wp4_causes_run.tcl > $C/wp4_causes.log 2>&1
grep -E '^(FAILING|CAUSE)' $C/wp4_causes.log | tee -a $LOG
say "WP4 DONE"
