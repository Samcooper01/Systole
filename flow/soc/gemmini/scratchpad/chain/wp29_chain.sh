#!/bin/bash
# wp29 (2026-10-27 2 PM): floorplan v7 = v6 with the DMA reader's fence grown up into the channel right of the
# accumulator macro (chain/fences_v7.tcl), detailed placement with evict_from_macros.tcl only (no corner squeeze).
# Resumes from wp29's pin placement (3_2_place_iop.odb, same floorplan); global placement seed 2. Otherwise wp29.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; P10=$S/rtl/patches/0010-scratchpad-partition
D=$S/flow/_probe/Scratchpad_fp6; N=$S/flow/_probe/accsub_real_0025; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
R0=$D/results/asap7/Scratchpad/base; W=$S/flow/_probe/wp29_s2; R=$W/results/asap7/Scratchpad/base; LG=$W/logs/asap7/Scratchpad/base
INST=reader,writer,zero_writer,zero_writer_pixel_repeater,mvin_scale_pixel_repeater,read_issue_q,write_dispatch_q_q,write_issue_q,dma_read_pipe,dma_read_pipe_1,dma_read_pipe_2,dma_read_pipe_3
LOG=$C/wp29_chain.log; RUN=$C/wp29_run.log; 
export HR_CLK_RC_LAYER=M7
say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
mk(){ local wh=$1; shift; env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout $1 make DESIGN_CONFIG=$D/config.mk WORK_HOME=$wh PYTHON_EXE=/usr/bin/python3 NUM_CORES=16 GPL_TIMING_DRIVEN=1 GPL_RANDOM_SEED=2 MAX_PLACE_STEP_COEF=1.03 $2" >> $RUN 2>&1; }
err(){ grep -E 'ERROR|\] Error [12]|FENCE ERROR|no such variable' $RUN | grep -v RSZ-2005 | tail -4 | tee -a $LOG; }
for f in AccumulatorSubsystem_coarse.lef 6_final.gds AccumulatorSubsystem_ss.lib AccumulatorSubsystem_tt.lib AccumulatorSubsystem_ff.lib macro_budget.sdc; do
  [ -s $N/$f ] || { say "STOP: the macro directory lacks $f"; exit 1; }; done
(cd $S/tools && python3 check_boundary_signature.py $N/boundary_signature.txt $P10/AccumulatorSubsystem.v) | tee -a $LOG
[ ${PIPESTATUS[0]} -eq 0 ] || { say "STOP: the macro directory does not belong to the current macro netlist"; exit 1; }
say "WP29 START at global placement (v7: the reader fence grown to y 1500, beside its 2,394 macro pins)"
grep -q 'fences_v7.tcl' $D/config.mk && grep -q 'PRE_DETAIL_PLACE_TCL.*evict_from_macros.tcl' $D/config.mk || { say "STOP: config.mk is not set for v7"; exit 1; }
[ -f $R/3_2_place_iop.odb ] || { say "STOP: no pin placement to resume from"; exit 1; }
say "placement, seed 2 (v7)"
mk $W 5400 $R/3_3_place_gp.odb; [ -f $R/3_3_place_gp.odb ] || { say "STOP: global placement failed"; err; exit 1; }
for f in mvin_rep wr_chan wrq_box tl_chan reader_r; do grep -q "^FENCE $f.*: [1-9]" $RUN || { say "STOP: fence $f matched no cells"; exit 1; }; done
mk $W 3600 "$R/3_place.odb $R/3_place.sdc DETAIL_PLACEMENT_ARGS='-max_displacement {80 80}'"; [ -f $R/3_place.odb ] && [ -f $R/3_place.sdc ] || { say "STOP: detailed placement failed"; err; exit 1; }
grep -q 'set_multicycle_path' $R/3_place.sdc || { say "STOP: the placed constraints lost the half-rate multicycle paths"; exit 1; }
bash $C/hr_corner_sta.sh $W $R/3_place.odb $R/3_place.sdc placement wp29_placed | tee -a $LOG
tt=$(grep -h '^HRSTA_RESULT' $C/wp29_placed_sta_TT.log | awk '{print $3}')
[ -n "$tt" ] && [ "$tt" -ge -500 ] || { say "STOP: placed typical worst ${tt:-none} ps at 1000 ps before any repair (the clock tree stage repair recovers a few hundred ps; below -500 it will not close)"; exit 2; }
# ---- 3. clock tree (wp17 recipe)
say "clock tree: clock on M7 / routed from M6, no trunk, measured balance, slow-corner repair"
mk $W 14400 "$R/4_cts.odb SKIP_CTS_REPAIR_TIMING=1 HR_CG_NO_TRUNK=1 HR_CLK_RC_LAYER=M7 MIN_CLK_ROUTING_LAYER=M6 PRE_CTS_TCL=$C/cts_pre_v6.tcl POST_CTS_TCL=$C/clock_balance_v6.tcl CTS_ARGS='-sink_clustering_enable -repair_clock_nets -no_insertion_delay'"
[ -f $R/4_cts.odb ] || { say "STOP: clock tree failed"; err; exit 1; }
grep -E 'CLOCK RC|CLOCK BALANCE final|RSZ-0032' $LG/4_1_cts.log | tail -3 | tee -a $LOG
bash $C/hr_corner_sta.sh $W $R/4_cts.odb $R/4_cts.sdc placement wp29_cts | tee -a $LOG
# ---- 4. typical-corner hold repair
say "typical-corner hold repair"
bash $C/hold_tt.sh $W $R/4_cts.odb $R/4_cts.sdc $R/4_cts_tthold.odb | tee -a $LOG
[ -f $R/4_cts_tthold.odb ] || { say "STOP: typical hold repair failed"; exit 1; }
# ---- 5. the recheck
say "clock-tree stage recheck, both corners, every endpoint"
bash $C/hr_corner_sta.sh $W $R/4_cts_tthold.odb $R/4_cts.sdc placement wp29_final | tee -a $LOG
say "WP29 CLOCK-TREE STAGE DONE"
