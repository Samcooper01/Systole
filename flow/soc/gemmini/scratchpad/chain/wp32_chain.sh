#!/bin/bash
# wp32 v7d (2026-10-27 11:50 PM): as wp31 (v7c), plus the response read-pointer's next-state cone (82 cells, 18
# flops) clustered beside the macro's ready pins (897,1425) before legalizing (chain/pre_dp_v7d.tcl); wp31 closed all
# but those 7 paths (-78 ps typical at the clock tree stage). Placed typical must be >= +20 ps (the clock tree stage
# cost 37 to 56 ps on wp30/wp32). Copied from wp32_chain.sh:
# wp32 v7c (2026-10-27 9:50 PM): resume from wp30's resized global placement (floorplan v7b, seed 2; copied into
# wp32_s2) and redo detailed placement with chain/pre_dp_v7c.tcl, which spreads the reader's response side evenly over
# its box's width (wp30 packed the beat packer into the 90 um next to the macro's right edge; its detailed route
# slowed at 40,106 with 85% of violations there). The clock tree stage repair is setup_hold_tt.sh (100,000 passes).
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; P10=$S/rtl/patches/0010-scratchpad-partition
D=$S/flow/_probe/Scratchpad_fp6; N=$S/flow/_probe/accsub_real_0025; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
R0=$D/results/asap7/Scratchpad/base; W=$S/flow/_probe/wp32_s2; R=$W/results/asap7/Scratchpad/base; LG=$W/logs/asap7/Scratchpad/base
INST=reader,writer,zero_writer,zero_writer_pixel_repeater,mvin_scale_pixel_repeater,read_issue_q,write_dispatch_q_q,write_issue_q,dma_read_pipe,dma_read_pipe_1,dma_read_pipe_2,dma_read_pipe_3
LOG=$C/wp32_chain.log; RUN=$C/wp32_run.log; 
export HR_CLK_RC_LAYER=M7
say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
mk(){ local wh=$1; shift; env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout $1 make DESIGN_CONFIG=$D/config.mk WORK_HOME=$wh PYTHON_EXE=/usr/bin/python3 NUM_CORES=16 GPL_TIMING_DRIVEN=1 GPL_RANDOM_SEED=2 MAX_PLACE_STEP_COEF=1.03 $2" >> $RUN 2>&1; }
err(){ grep -E 'ERROR|\] Error [12]|FENCE ERROR|no such variable' $RUN | grep -v RSZ-2005 | tail -4 | tee -a $LOG; }
for f in AccumulatorSubsystem_coarse.lef 6_final.gds AccumulatorSubsystem_ss.lib AccumulatorSubsystem_tt.lib AccumulatorSubsystem_ff.lib macro_budget.sdc; do
  [ -s $N/$f ] || { say "STOP: the macro directory lacks $f"; exit 1; }; done
(cd $S/tools && python3 check_boundary_signature.py $N/boundary_signature.txt $P10/AccumulatorSubsystem.v) | tee -a $LOG
[ ${PIPESTATUS[0]} -eq 0 ] || { say "STOP: the macro directory does not belong to the current macro netlist"; exit 1; }
say "WP32 RESUME at detailed placement (v7d: reader response side spread, read-pointer cone beside the ready pins)"
[ -f $R/3_4_place_resized.odb ] || { say "STOP: no resized global placement to resume from"; exit 1; }
grep -q 'pre_dp_v7d.tcl' $D/config.mk || { say "STOP: config.mk does not use pre_dp_v7d.tcl"; exit 1; }
rm -f $R/3_5_place_dp.odb $R/3_place.odb $R/3_place.sdc $R/4_* $R/5_* $R/6_* $R/route.guide $R/hold_tt.log $R/hold_tt_run.tcl $LG/3_5_* $LG/4_* $LG/5_* $LG/6_*
touch $R/3_4_place_resized.odb
say "detailed placement (v7d)"
mk $W 3600 "$R/3_place.odb $R/3_place.sdc DETAIL_PLACEMENT_ARGS='-max_displacement {80 80}'"; [ -f $R/3_place.odb ] && [ -f $R/3_place.sdc ] || { say "STOP: detailed placement failed"; err; exit 1; }
grep -E 'READER SPREAD|EVICT moved|READY CONE' $LG/3_5_place_dp.log | tee -a $LOG
grep -q 'READY CONE moved [1-9]' $LG/3_5_place_dp.log || { say "STOP: the ready cone was not moved"; exit 1; }
grep -q 'READER SPREAD moved [1-9]' $LG/3_5_place_dp.log || { say "STOP: the reader spread did not run"; exit 1; }
bash $C/reader_strip.sh $R/3_place.odb | tee -a $LOG
mx=$(grep -h '^READER STRIP MAX' $LOG | tail -1 | awk '{print $4}')
[ -n "$mx" ] && [ "$mx" -le 32 ] || { say "STOP: reader strip still ${mx:-unknown}% dense in its densest 10 um column (wp30: 54)"; exit 1; }
grep -q 'set_multicycle_path' $R/3_place.sdc || { say "STOP: the placed constraints lost the half-rate multicycle paths"; exit 1; }
bash $C/hr_corner_sta.sh $W $R/3_place.odb $R/3_place.sdc placement wp32_placed | tee -a $LOG
tt=$(grep -h '^HRSTA_RESULT' $C/wp32_placed_sta_TT.log | awk '{print $3}')
[ -n "$tt" ] && [ "$tt" -ge 20 ] || { say "STOP: placed typical worst ${tt:-none} ps at 1000 ps (v7d gate: at least +20 ps, the clock tree stage cost 37 to 56 ps on wp30 and wp31)"; exit 2; }
# ---- 3. clock tree (wp17 recipe)
say "clock tree: clock on M7 / routed from M6, no trunk, measured balance, slow-corner repair"
mk $W 14400 "$R/4_cts.odb SKIP_CTS_REPAIR_TIMING=1 HR_CG_NO_TRUNK=1 HR_CLK_RC_LAYER=M7 MIN_CLK_ROUTING_LAYER=M6 PRE_CTS_TCL=$C/cts_pre_v6.tcl POST_CTS_TCL=$C/clock_balance_v6.tcl CTS_ARGS='-sink_clustering_enable -repair_clock_nets -no_insertion_delay'"
[ -f $R/4_cts.odb ] || { say "STOP: clock tree failed"; err; exit 1; }
grep -E 'CLOCK RC|CLOCK BALANCE final|RSZ-0032' $LG/4_1_cts.log | tail -3 | tee -a $LOG
bash $C/hr_corner_sta.sh $W $R/4_cts.odb $R/4_cts.sdc placement wp32_cts | tee -a $LOG
# ---- 4. typical-corner hold repair
say "typical-corner setup then hold repair"
bash $C/setup_hold_tt.sh $W $R/4_cts.odb $R/4_cts.sdc $R/4_cts_tthold.odb | tee -a $LOG
[ -f $R/4_cts_tthold.odb ] || { say "STOP: typical hold repair failed"; exit 1; }
# ---- 5. the recheck
say "clock-tree stage recheck, both corners, every endpoint"
bash $C/hr_corner_sta.sh $W $R/4_cts_tthold.odb $R/4_cts.sdc placement wp32_final | tee -a $LOG
say "WP32 CLOCK-TREE STAGE DONE"
