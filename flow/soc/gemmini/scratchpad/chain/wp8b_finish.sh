#!/bin/bash
# wp8: floorplan v4 (macro up to y 1053, 309 um channel) + fences_v4; synthesis reused. (wp6: + patch 0022 (move-in boundary queues), acc_write pins at the bottom of the left edge; (wp3 was: patch 0018 (pixel repeater response queue) + reader response on the right edge with the reader, TileLink
# crossbar and queues fenced beside the writer; full clean (the shell RTL changed); gated (2026-10-21)
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; D=$S/flow/_probe/Scratchpad_fake; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; R=$D/results/asap7/Scratchpad/base
LOG=$C/wp8b_result.log; 
say(){ echo "$(date +'%I:%M:%S %p') $*" | tee -a $LOG; }
mk(){ env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout $1 make DESIGN_CONFIG=$D/config.mk WORK_HOME=$D PYTHON_EXE=/usr/bin/python3 NUM_CORES=8 GPL_TIMING_DRIVEN=1 $2" >> $C/wp8b_run.log 2>&1; }
orun(){ env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "source $ORFS/env.sh >/dev/null 2>&1 && timeout $1 openroad -exit -no_init -no_splash $2"; }
err(){ grep -E 'ERROR|\] Error [12]|FENCE ERROR|no such variable' $C/wp8b_run.log | grep -v RSZ-2005 | tail -4 | tee -a $LOG; }
LOG=$C/wp8b_result.log
say "detailed placement again; stranded resizer buffers moved off the macro and the global-placement blockage removed first"
rm -f $R/3_5_* $R/3_place.odb $R/3_place.sdc
mk 3600 "$R/3_place.odb $R/3_place.sdc"; [ -f $R/3_place.odb ] && [ -f $R/3_place.sdc ] || { say "STOP: detailed placement failed"; err; exit 1; }
say "placed; slow-corner gate"
D=$D bash $C/place_check.sh >> $LOG 2>&1
say "GATE DONE; congestion estimate"
if [ -f $C/rudy.tcl ]; then { echo "read_db $R/3_place.odb"; echo "set TAG wp8b"; echo "set REGIONS {channel {0 734 936 1043} left_side {0 1053 110 1742} right_side {819 1053 936 1742}}"; cat $C/rudy.tcl; } > $C/wp8b_rudy_run.tcl; orun 3600 $C/wp8b_rudy_run.tcl > $C/wp8b_rudy.log 2>&1; grep -E '^RUDY' $C/wp8b_rudy.log | tee -a $LOG; fi
{ libs=$(cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && make DESIGN_CONFIG="$D/config.mk" print-SS_LIB_FILES 2>/dev/null | tail -1 | sed 's/^[^:]*: //')
  ACC=$(grep -E '^ACC_ABS *= *' $D/config.mk | tail -1 | sed 's/.*= *//')
  echo "source $ORFS/flow/platforms/asap7/liberty_suppressions.tcl"; for lf in $libs /home/sam/eda/srams_systole/mem_ext/mem_ext.lib $ACC/AccumulatorSubsystem_ss.lib; do echo "read_liberty $lf"; done
  echo "read_db $R/3_place.odb"; echo "read_sdc $R/3_place.sdc"; echo "source $ORFS/flow/platforms/asap7/setRC.tcl"; echo "estimate_parasitics -placement"; cat $C/wp2_analysis.tcl; } > $C/wp8b_analysis_run.tcl
orun 2400 $C/wp8b_analysis_run.tcl > $C/wp8b_analysis.log 2>&1
grep -E '^(FAILING|FAM)' $C/wp8b_analysis.log | head -10 | tee -a $LOG
sed -e '/^proc ps/,$d' $C/wp8b_analysis_run.tcl > $C/wp8b_causes_run.tcl; cat $C/wp3_rest2.tcl >> $C/wp8b_causes_run.tcl
orun 2400 $C/wp8b_causes_run.tcl > $C/wp8b_causes.log 2>&1
grep -E '^(FAILING|CAUSE)' $C/wp8b_causes.log | tee -a $LOG
grep -E "EVICT moved" $D/logs/asap7/Scratchpad/base/3_5_place_dp.log | tail -1 | tee -a $LOG
say "1 GHz census after a timing-repair pass (in memory)"
sed -e '/^proc ps/,$d' $C/wp8b_analysis_run.tcl > $C/wp8b_ghz_run.tcl; cat $C/repair_exp2.tcl >> $C/wp8b_ghz_run.tcl
orun 3600 $C/wp8b_ghz_run.tcl > $C/wp8b_ghz.log 2>&1
grep -E '^GHZ' $C/wp8b_ghz.log | head -12 | tee -a $LOG
say "WP8B DONE"
