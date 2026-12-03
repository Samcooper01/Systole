#!/bin/bash
# wp11 (patch 0024, the DMA engines at half rate): one placement seed, from the shared synthesis + floorplan in
# flow/_probe/Scratchpad_fake, in its own work directory so seeds run side by side. Same floorplan (v4), fences
# (fences_v4), hooks and gates as wp9; the constraints add the region's two-cycle paths (probe_hr.sdc).
# Usage: wp11_seed.sh <seed> [variant]. Variants (2026-10-22, after seeds 1 and 2 diverged, GPL-0307, with the fences
# overfull): phi = fences kept, MAX_PLACE_STEP_COEF 1.03 (the placer's own advice); nofence = no fences (half rate
# relaxes the paths the fences were drawn for). Times in 12-hour form.
SEED=$1; VAR=${2:-}
case "$VAR" in
  phi) EXTRA="MAX_PLACE_STEP_COEF=1.03";;
  nofence) EXTRA="PRE_GLOBAL_PLACE_TCL= POST_GLOBAL_PLACE_TCL=";;
  "") EXTRA="";;
  *) echo "unknown variant $VAR"; exit 1;;
esac
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; D0=$S/flow/_probe/Scratchpad_fake; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
PROBE=${PROBE:-wp11}; W=$S/flow/_probe/${PROBE}_s$SEED$VAR; R=$W/results/asap7/Scratchpad/base; TAG=${PROBE}_s$SEED$VAR
LOG=$C/${TAG}_result.log; RUN=$C/${TAG}_run.log; : > $LOG; : > $RUN
say(){ echo "$(date +'%I:%M:%S %p') $*" | tee -a $LOG; }
mk(){ env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout $1 make DESIGN_CONFIG=$D0/config.mk WORK_HOME=$W PYTHON_EXE=/usr/bin/python3 NUM_CORES=8 GPL_TIMING_DRIVEN=1 GPL_RANDOM_SEED=$SEED $EXTRA $2" >> $RUN 2>&1; }
orun(){ env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "source $ORFS/env.sh >/dev/null 2>&1 && timeout $1 openroad -exit -no_init -no_splash $2"; }
err(){ grep -E 'ERROR|\] Error [12]|FENCE ERROR|no such variable' $RUN | grep -v RSZ-2005 | tail -4 | tee -a $LOG; }
say "$TAG START: patch 0024 (half-rate DMA), global placement random seed $SEED, variant ${VAR:-base} ($EXTRA)"
rm -rf $W; mkdir -p $W
cp -a $D0/results $D0/logs $D0/reports $D0/objects $W/ 2>/dev/null
rm -f $R/3_3_* $R/3_4_* $R/3_5_* $R/3_place.odb $R/3_place.sdc
[ -f $R/3_2_place_iop.odb ] || { say "STOP: no io placement to start from"; exit 1; }
say "global placement with the fences"
mk 5400 $R/3_3_place_gp.odb; [ -f $R/3_3_place_gp.odb ] || { say "STOP: global placement failed"; err; exit 1; }
grep -E '^FENCE (zero_chan|mvin_rep|wr_chan|wrq_box|tl_chan|reader_r)|^UNFENCE' $RUN | tail -6 | tee -a $LOG
if [ "$VAR" = nofence ]; then grep -q '^FENCE ' $RUN && { say "STOP: fences were applied in the no-fence variant"; exit 1; }
else for f in mvin_rep wr_chan wrq_box tl_chan reader_r; do grep -q "^FENCE $f.*: [1-9]" $RUN || { say "STOP: fence $f matched no cells"; exit 1; }; done; fi
{ echo "read_db $R/3_3_place_gp.odb"; cat $C/wp9_where.tcl; } > $C/${TAG}_span_run.tcl
orun 600 $C/${TAG}_span_run.tcl > $C/${TAG}_span.log 2>&1
grep -E 'FLOPS' $C/${TAG}_span.log | tee -a $LOG
say "detailed placement"
mk 3600 "$R/3_place.odb $R/3_place.sdc"; [ -f $R/3_place.odb ] && [ -f $R/3_place.sdc ] || { say "STOP: detailed placement failed"; err; exit 1; }
grep -E "EVICT (moved|removed)" $W/logs/asap7/Scratchpad/base/3_5_place_dp.log | tail -2 | tee -a $LOG
grep -q 'set_multicycle_path' $R/3_place.sdc || { say "STOP: the placed constraints lost the half-rate multicycle paths"; exit 1; }
# the analyses read the placed database with the slow-corner libraries and the placed constraints
libs=$(cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && make DESIGN_CONFIG="$D0/config.mk" print-SS_LIB_FILES 2>/dev/null | tail -1 | sed 's/^[^:]*: //')
ACC=$(grep -E '^ACC_ABS *= *' $D0/config.mk | tail -1 | sed 's/.*= *//')
HEAD=$C/${TAG}_head.tcl
{ echo "source $ORFS/flow/platforms/asap7/liberty_suppressions.tcl"; for lf in $libs /home/sam/eda/srams_systole/mem_ext/mem_ext.lib $ACC/AccumulatorSubsystem_ss.lib; do echo "read_liberty $lf"; done
  echo "read_db $R/3_place.odb"; echo "read_sdc $R/3_place.sdc"; echo "source $ORFS/flow/platforms/asap7/setRC.tcl"; echo "estimate_parasitics -placement"; } > $HEAD
say "placed; slow-corner worst register-to-register paths (two-cycle paths inside the region)"
{ cat $HEAD; cat <<'TCL'
proc ps {s} { if {abs($s) < 1e-3} { return [format %.1f [expr {$s*1e12}]] } else { return [format %.1f $s] } }
set regs [all_registers]
foreach p [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 8 -endpoint_path_count 1] {
  puts "PLACE_R2R [ps [get_property $p slack]] [get_full_name [get_property $p startpoint]] -> [get_full_name [get_property $p endpoint]]" }
exit
TCL
} > $C/${TAG}_gate_run.tcl
orun 1800 $C/${TAG}_gate_run.tcl > $C/${TAG}_gate.log 2>&1
grep -E '^PLACE_R2R|HALF RATE REGION total' $C/${TAG}_gate.log | cut -c1-200 | tee -a $LOG
{ cat $HEAD; cat $C/wp2_analysis.tcl; } > $C/${TAG}_analysis_run.tcl
orun 2400 $C/${TAG}_analysis_run.tcl > $C/${TAG}_analysis.log 2>&1
grep -E '^(FAILING|FAM)' $C/${TAG}_analysis.log | head -10 | tee -a $LOG
say "1 GHz census after a timing-repair pass (in memory)"
{ cat $HEAD; cat $C/repair_exp2.tcl; } > $C/${TAG}_ghz_run.tcl
orun 3600 $C/${TAG}_ghz_run.tcl > $C/${TAG}_ghz.log 2>&1
grep -E '^GHZ' $C/${TAG}_ghz.log | head -14 | tee -a $LOG
say "$TAG DONE"
