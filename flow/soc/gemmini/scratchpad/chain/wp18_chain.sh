#!/bin/bash
# wp18 (2026-10-23): the Scratchpad shell's clock-tree stage rechecked against the accumulator macro's BUDGETED model,
# after patch 0025 (the macro's handshakes registered at its boundary). Sam: "fix the timing model, rebuild the macro
# with the constraints, add a hold repair pass, then recheck the clock tree stage". This is the recheck; the macro
# rebuild follows only if it is clean.
#   1. the shell from the 0025 partition: half-rate transform, its data-pin list, synthesis + floorplan + io placement
#   2. placement seed 2 (fences, MAX_PLACE_STEP_COEF 1.03, as wp16), placed register-to-register gate
#   3. clock tree as wp17 (clock modeled on M7, routed from M6, no trunk, measured balance, repair at the slow corner)
#   4. hold repair at the typical corner (chain/hold_tt.sh)
#   5. two-corner timing, every endpoint (chain/hr_corner_sta.sh)
# The fake macro is flow/_probe/accsub_fake_abs_v4: the wp16 pin plan on the new boundary names, budgeted timing models
# (tools/macro_budget.py, converged in chain/budget/iterate.sh). Launch with systemd-run --user (memory-capped).
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; P10=$S/rtl/patches/0010-scratchpad-partition
D=$S/flow/_probe/Scratchpad_fake; N=$S/flow/_probe/accsub_fake_abs_v4; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
R0=$D/results/asap7/Scratchpad/base; W=$S/flow/_probe/wp18_s2; R=$W/results/asap7/Scratchpad/base; LG=$W/logs/asap7/Scratchpad/base
INST=reader,writer,zero_writer,zero_writer_pixel_repeater,mvin_scale_pixel_repeater,read_issue_q,write_dispatch_q_q,write_issue_q,dma_read_pipe,dma_read_pipe_1,dma_read_pipe_2,dma_read_pipe_3
LOG=$C/wp18_chain.log; RUN=$C/wp18_run.log; : > $LOG; : > $RUN
export HR_CLK_RC_LAYER=M7
say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
mk(){ local wh=$1; shift; env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout $1 make DESIGN_CONFIG=$D/config.mk WORK_HOME=$wh PYTHON_EXE=/usr/bin/python3 NUM_CORES=16 GPL_TIMING_DRIVEN=1 GPL_RANDOM_SEED=2 MAX_PLACE_STEP_COEF=1.03 $2" >> $RUN 2>&1; }
err(){ grep -E 'ERROR|\] Error [12]|FENCE ERROR|no such variable' $RUN | grep -v RSZ-2005 | tail -4 | tee -a $LOG; }
for f in AccumulatorSubsystem_coarse.lef 6_final.gds AccumulatorSubsystem_ss.lib AccumulatorSubsystem_tt.lib AccumulatorSubsystem_ff.lib macro_budget.sdc; do
  [ -s $N/$f ] || { say "STOP: the budgeted fake lacks $f"; exit 1; }; done
say "WP18 START: shell from the 0025 partition on the budgeted fake macro (accsub_fake_abs_v4)"
# ---- 1. shell RTL and constraints
[ -f $D/config.mk.pre_wp18 ] || cp -p $D/config.mk $D/config.mk.pre_wp18
sed -i "s#^ACC_ABS = .*#ACC_ABS = $N#" $D/config.mk; grep -q "^ACC_ABS = $N" $D/config.mk || { say "STOP: ACC_ABS not set"; exit 1; }
rm -rf $S/rtl/patches/0024-dma-half-rate/shell_rtl
python3 $S/rtl/patches/half_rate/hr_region.py --filelist $C/shell_files_v2.f --parent Scratchpad --enable hr_ce --instances $INST \
  --out-dir $S/rtl/patches/0024-dma-half-rate/shell_rtl --out-filelist $C/shell_files_hr.f --manifest $S/rtl/patches/0024-dma-half-rate/shell_region.txt 2>&1 | grep -v '^note:' | tee -a $LOG
[ ${PIPESTATUS[0]} -eq 0 ] || { say "STOP: the region transform refused"; exit 1; }
cp $C/shell_files_hr.f $D/files.f
python3 $S/rtl/patches/half_rate/hr_macro_pins.py $P10/AccumulatorSubsystem.v $D/hr_macro_data_pins.txt | tee -a $LOG
[ $(grep -c . $D/hr_macro_data_pins.txt) -gt 500 ] || { say "STOP: the macro data-pin list is short"; exit 1; }
say "synthesis + floorplan + io placement (full clean: the shell RTL changed)"
rm -rf $D/results $D/logs $D/reports $D/objects
mk $D 7200 $R0/3_2_place_iop.odb; [ -f $R0/3_2_place_iop.odb ] || { say "STOP: synthesis / floorplan / io placement failed"; err; exit 1; }
L0=$D/logs/asap7/Scratchpad/base/1_synth.log
grep -q "macro data pins: [0-9]* ports, [1-9]" $L0 && grep -q "bank write registers: [1-9]" $L0 || { say "STOP: a half-rate exception was not applied"; exit 1; }
grep -c "enable hr_ce_" $S/rtl/patches/0024-dma-half-rate/shell_region.txt | grep -qx 12 || { say "STOP: not every region instance has its own enable"; exit 1; }
# ---- 2. placement
say "placement, seed 2"
rm -rf $W; mkdir -p $W; cp -a $D/results $D/logs $D/reports $D/objects $W/
mk $W 5400 $R/3_3_place_gp.odb; [ -f $R/3_3_place_gp.odb ] || { say "STOP: global placement failed"; err; exit 1; }
for f in mvin_rep wr_chan wrq_box tl_chan reader_r; do grep -q "^FENCE $f.*: [1-9]" $RUN || { say "STOP: fence $f matched no cells"; exit 1; }; done
mk $W 3600 "$R/3_place.odb $R/3_place.sdc"; [ -f $R/3_place.odb ] && [ -f $R/3_place.sdc ] || { say "STOP: detailed placement failed"; err; exit 1; }
grep -q 'set_multicycle_path' $R/3_place.sdc || { say "STOP: the placed constraints lost the half-rate multicycle paths"; exit 1; }
bash $C/hr_corner_sta.sh $W $R/3_place.odb $R/3_place.sdc placement wp18_placed | tee -a $LOG
tt=$(grep -h '^HRSTA_RESULT' $C/wp18_placed_sta_TT.log | awk '{print $3}')
[ -n "$tt" ] && [ "$tt" -ge -500 ] || { say "STOP: placed typical worst ${tt:-none} ps at 1000 ps before any repair (the clock tree stage repair recovers a few hundred ps; below -500 it will not close)"; exit 2; }
# ---- 3. clock tree (wp17 recipe)
say "clock tree: clock on M7 / routed from M6, no trunk, measured balance, slow-corner repair"
mk $W 14400 "$R/4_cts.odb SKIP_CTS_REPAIR_TIMING=1 HR_CG_NO_TRUNK=1 HR_CLK_RC_LAYER=M7 MIN_CLK_ROUTING_LAYER=M6 PRE_CTS_TCL=$C/cts_pre.tcl POST_CTS_TCL=$C/clock_balance.tcl CTS_ARGS='-sink_clustering_enable -repair_clock_nets -no_insertion_delay'"
[ -f $R/4_cts.odb ] || { say "STOP: clock tree failed"; err; exit 1; }
grep -E 'CLOCK RC|CLOCK BALANCE final|RSZ-0032' $LG/4_1_cts.log | tail -3 | tee -a $LOG
bash $C/hr_corner_sta.sh $W $R/4_cts.odb $R/4_cts.sdc placement wp18_cts | tee -a $LOG
# ---- 4. typical-corner hold repair
say "typical-corner hold repair"
bash $C/hold_tt.sh $W $R/4_cts.odb $R/4_cts.sdc $R/4_cts_tthold.odb | tee -a $LOG
[ -f $R/4_cts_tthold.odb ] || { say "STOP: typical hold repair failed"; exit 1; }
# ---- 5. the recheck
say "clock-tree stage recheck, both corners, every endpoint"
bash $C/hr_corner_sta.sh $W $R/4_cts_tthold.odb $R/4_cts.sdc placement wp18_final | tee -a $LOG
say "WP18 DONE"
