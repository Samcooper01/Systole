#!/bin/bash
# wp28 v6d (2026-10-27 9 AM): resume from wp28's resized global placement (3_4_place_resized.odb, v6 fences, seed 2) and
# redo detailed placement with chain/pre_dp_v6d.tcl, which squeezes the cells under the macro's bottom-right corner
# down by up to 28 um (v6c's blockage was deleted by evict_from_macros.tcl, so v6c replayed wp27). Then as wp28.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; P10=$S/rtl/patches/0010-scratchpad-partition
D=$S/flow/_probe/Scratchpad_fp6; N=$S/flow/_probe/accsub_real_0025; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
R0=$D/results/asap7/Scratchpad/base; W=$S/flow/_probe/wp28_s2; R=$W/results/asap7/Scratchpad/base; LG=$W/logs/asap7/Scratchpad/base
INST=reader,writer,zero_writer,zero_writer_pixel_repeater,mvin_scale_pixel_repeater,read_issue_q,write_dispatch_q_q,write_issue_q,dma_read_pipe,dma_read_pipe_1,dma_read_pipe_2,dma_read_pipe_3
LOG=$C/wp28_chain.log; RUN=$C/wp28_run.log; 
export HR_CLK_RC_LAYER=M7
say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
mk(){ local wh=$1; shift; env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout $1 make DESIGN_CONFIG=$D/config.mk WORK_HOME=$wh PYTHON_EXE=/usr/bin/python3 NUM_CORES=16 GPL_TIMING_DRIVEN=1 GPL_RANDOM_SEED=2 MAX_PLACE_STEP_COEF=1.03 $2" >> $RUN 2>&1; }
err(){ grep -E 'ERROR|\] Error [12]|FENCE ERROR|no such variable' $RUN | grep -v RSZ-2005 | tail -4 | tee -a $LOG; }
for f in AccumulatorSubsystem_coarse.lef 6_final.gds AccumulatorSubsystem_ss.lib AccumulatorSubsystem_tt.lib AccumulatorSubsystem_ff.lib macro_budget.sdc; do
  [ -s $N/$f ] || { say "STOP: the macro directory lacks $f"; exit 1; }; done
(cd $S/tools && python3 check_boundary_signature.py $N/boundary_signature.txt $P10/AccumulatorSubsystem.v) | tee -a $LOG
[ ${PIPESTATUS[0]} -eq 0 ] || { say "STOP: the macro directory does not belong to the current macro netlist"; exit 1; }
say "WP28 RESUME at detailed placement (v6d: the corner under the macro's bottom-right squeezed down before legalizing)"
[ -f $R/3_4_place_resized.odb ] || { say "STOP: no resized global placement to resume from"; exit 1; }
grep -q 'pre_dp_v6d.tcl' $D/config.mk || { say "STOP: config.mk does not use pre_dp_v6d.tcl"; exit 1; }
rm -f $R/3_5_place_dp.odb $R/3_place.odb $R/3_place.sdc $R/4_* $R/5_* $R/6_* $R/route.guide $R/hold_tt.log $R/hold_tt_run.tcl $LG/3_5_* $LG/4_* $LG/5_* $LG/6_*
touch $R/3_4_place_resized.odb
say "detailed placement (v6d)"
mk $W 3600 "$R/3_place.odb $R/3_place.sdc DETAIL_PLACEMENT_ARGS='-max_displacement {80 80}'"; [ -f $R/3_place.odb ] && [ -f $R/3_place.sdc ] || { say "STOP: detailed placement failed"; err; exit 1; }
grep -E 'CORNER SQUEEZE|EVICT moved' $LG/3_5_place_dp.log | tee -a $LOG
grep -q 'CORNER SQUEEZE moved [1-9]' $LG/3_5_place_dp.log || { say "STOP: the corner squeeze did not run"; exit 1; }
bash $C/corner_count.sh $R/3_place.odb | tee -a $LOG
nc=$(grep -h '^CORNER COUNT' $LOG | tail -1 | awk '{print $3}')
[ -n "$nc" ] && [ "$nc" -le 1000 ] || { say "STOP: ${nc:-unknown} movable cells still in the corner box after detailed placement"; exit 1; }
grep -q 'set_multicycle_path' $R/3_place.sdc || { say "STOP: the placed constraints lost the half-rate multicycle paths"; exit 1; }
bash $C/hr_corner_sta.sh $W $R/3_place.odb $R/3_place.sdc placement wp28_placed | tee -a $LOG
tt=$(grep -h '^HRSTA_RESULT' $C/wp28_placed_sta_TT.log | awk '{print $3}')
[ -n "$tt" ] && [ "$tt" -ge -500 ] || { say "STOP: placed typical worst ${tt:-none} ps at 1000 ps before any repair (the clock tree stage repair recovers a few hundred ps; below -500 it will not close)"; exit 2; }
# ---- 3. clock tree (wp17 recipe)
say "clock tree: clock on M7 / routed from M6, no trunk, measured balance, slow-corner repair"
mk $W 14400 "$R/4_cts.odb SKIP_CTS_REPAIR_TIMING=1 HR_CG_NO_TRUNK=1 HR_CLK_RC_LAYER=M7 MIN_CLK_ROUTING_LAYER=M6 PRE_CTS_TCL=$C/cts_pre_v6.tcl POST_CTS_TCL=$C/clock_balance_v6.tcl CTS_ARGS='-sink_clustering_enable -repair_clock_nets -no_insertion_delay'"
[ -f $R/4_cts.odb ] || { say "STOP: clock tree failed"; err; exit 1; }
grep -E 'CLOCK RC|CLOCK BALANCE final|RSZ-0032' $LG/4_1_cts.log | tail -3 | tee -a $LOG
bash $C/hr_corner_sta.sh $W $R/4_cts.odb $R/4_cts.sdc placement wp28_cts | tee -a $LOG
# ---- 4. typical-corner hold repair
say "typical-corner hold repair"
bash $C/hold_tt.sh $W $R/4_cts.odb $R/4_cts.sdc $R/4_cts_tthold.odb | tee -a $LOG
[ -f $R/4_cts_tthold.odb ] || { say "STOP: typical hold repair failed"; exit 1; }
# ---- 5. the recheck
say "clock-tree stage recheck, both corners, every endpoint"
bash $C/hr_corner_sta.sh $W $R/4_cts_tthold.odb $R/4_cts.sdc placement wp28_final | tee -a $LOG
say "WP28 CLOCK-TREE STAGE DONE"
