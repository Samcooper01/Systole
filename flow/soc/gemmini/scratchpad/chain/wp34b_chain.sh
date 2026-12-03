#!/bin/bash
# wp34b (2026-10-28 5 PM): wp34's clock tree stage again from its own placement (3_place.odb kept), without the
# slow-corner repair inside it (HR_CB_NO_REPAIR=1 in clock_balance_v6.tcl). wp34's new global placement left the
# reader beat packer at -564 ps slow corner (7,269 endpoints; typical +80 ps), and that repair ground on 13,609
# endpoints with no gain (-356 ps for 300 iterations, ~4 a minute), on course for the 4-hour stage limit. The
# typical-corner setup and hold repair (setup_hold_tt.sh) and the recheck follow as before. Built from wp34_chain.sh.
# wp34 (2026-10-28 1:30 PM): wp33 (floorplan v7b, v7e detailed placement) on a fake accumulator abstract whose 4,422
# bottom-edge Metal 5 pins are spread from a 0.096 um pitch (x 226..651) to 0.144 um (x 26..663), with the 0.024 um
# obstruction slivers between them removed (chain/spread_bottom_pins.py, macro dir accsub_fake_v8pins; libraries and
# boundary signature unchanged). wp33's detailed route stalled at 3,185 violations (pass 9), 92% of them in the band
# under that edge; the side edges (0.144 um pitch) were clean. Runs from the floorplan (new pins seen by global
# placement); stops after the shell route: the real macro is regenerated once with these pins only if the shell closes.
# wp34 v7e (2026-10-28 8 AM): as wp32 (v7d), plus the rest of the response queue's control (write pointer, maybe_full,
# the half-rate phase flop, the empty/full gates and the buffers between them: 55 cells) in the same cluster beside the
# macro's ready pins (chain/pre_dp_v7e.tcl). wp32 closed every path but 2 at the clock tree stage: the read pointer ->
# acc_subsystem/n83 and n77 (-57, -52 ps typical), which ran 300 um down to those gates near the macro's corner and back.
# Extra placed gate: n83 and n77 at least +150 ps (placement timing over-predicted them by 124 ps on wp32: the macro's
# clock pin carries a 490 to 682 ps internal clock-tree arc that ideal clocks ignore). Copied from wp32_chain.sh:
# wp32 v7d (2026-10-27 11:50 PM): as wp31 (v7c), plus the response read-pointer's next-state cone (82 cells, 18
# flops) clustered beside the macro's ready pins (897,1425) before legalizing (chain/pre_dp_v7e.tcl); wp31 closed all
# but those 7 paths (-78 ps typical at the clock tree stage). Placed typical must be >= +20 ps (the clock tree stage
# cost 37 to 56 ps on wp30/wp34). Copied from wp34_chain.sh:
# wp34 v7c (2026-10-27 9:50 PM): resume from wp30's resized global placement (floorplan v7b, seed 2; copied into
# wp34_s2) and redo detailed placement with chain/pre_dp_v7c.tcl, which spreads the reader's response side evenly over
# its box's width (wp30 packed the beat packer into the 90 um next to the macro's right edge; its detailed route
# slowed at 40,106 with 85% of violations there). The clock tree stage repair is setup_hold_tt.sh (100,000 passes).
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; P10=$S/rtl/patches/0010-scratchpad-partition
D=$S/flow/_probe/Scratchpad_fp6; N=$S/flow/_probe/accsub_fake_v8pins; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
R0=$D/results/asap7/Scratchpad/base; W=$S/flow/_probe/wp34_s2; R=$W/results/asap7/Scratchpad/base; LG=$W/logs/asap7/Scratchpad/base
INST=reader,writer,zero_writer,zero_writer_pixel_repeater,mvin_scale_pixel_repeater,read_issue_q,write_dispatch_q_q,write_issue_q,dma_read_pipe,dma_read_pipe_1,dma_read_pipe_2,dma_read_pipe_3
LOG=$C/wp34_chain.log; RUN=$C/wp34_run.log; 
export HR_CLK_RC_LAYER=M7
say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
mk(){ local wh=$1; shift; env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout $1 make DESIGN_CONFIG=$D/config.mk WORK_HOME=$wh PYTHON_EXE=/usr/bin/python3 NUM_CORES=16 GPL_TIMING_DRIVEN=1 GPL_RANDOM_SEED=2 MAX_PLACE_STEP_COEF=1.03 $2" >> $RUN 2>&1; }
err(){ grep -E 'ERROR|\] Error [12]|FENCE ERROR|no such variable' $RUN | grep -v RSZ-2005 | tail -4 | tee -a $LOG; }
for f in AccumulatorSubsystem_coarse.lef 6_final.gds AccumulatorSubsystem_ss.lib AccumulatorSubsystem_tt.lib AccumulatorSubsystem_ff.lib macro_budget.sdc; do
  [ -s $N/$f ] || { say "STOP: the macro directory lacks $f"; exit 1; }; done
(cd $S/tools && python3 check_boundary_signature.py $N/boundary_signature.txt $P10/AccumulatorSubsystem.v) | tee -a $LOG
[ ${PIPESTATUS[0]} -eq 0 ] || { say "STOP: the macro directory does not belong to the current macro netlist"; exit 1; }
say "WP34B RESUME at the clock tree (no slow-corner repair inside the stage)"
[ -f $R/3_place.odb ] && [ -f $R/3_place.sdc ] || { say "STOP: no detailed placement to resume from"; exit 1; }
rm -f $R/4_* $R/5_* $R/6_* $R/route.guide $LG/4_* $LG/5_* $LG/6_*
# ---- 3. clock tree (wp17 recipe)
say "clock tree: clock on M7 / routed from M6, no trunk, measured balance, slow-corner repair"
mk $W 14400 "$R/4_cts.odb SKIP_CTS_REPAIR_TIMING=1 HR_CG_NO_TRUNK=1 HR_CLK_RC_LAYER=M7 MIN_CLK_ROUTING_LAYER=M6 HR_CB_NO_REPAIR=1 PRE_CTS_TCL=$C/cts_pre_v6.tcl POST_CTS_TCL=$C/clock_balance_v6.tcl CTS_ARGS='-sink_clustering_enable -repair_clock_nets -no_insertion_delay'"
[ -f $R/4_cts.odb ] || { say "STOP: clock tree failed"; err; exit 1; }
grep -E 'CLOCK RC|CLOCK BALANCE final|RSZ-0032' $LG/4_1_cts.log | tail -3 | tee -a $LOG
bash $C/hr_corner_sta.sh $W $R/4_cts.odb $R/4_cts.sdc placement wp34_cts | tee -a $LOG
# ---- 4. typical-corner hold repair
say "typical-corner setup then hold repair"
bash $C/setup_hold_tt.sh $W $R/4_cts.odb $R/4_cts.sdc $R/4_cts_tthold.odb | tee -a $LOG
[ -f $R/4_cts_tthold.odb ] || { say "STOP: typical hold repair failed"; exit 1; }
# ---- 5. the recheck
say "clock-tree stage recheck, both corners, every endpoint"
bash $C/hr_corner_sta.sh $W $R/4_cts_tthold.odb $R/4_cts.sdc placement wp34_final | tee -a $LOG
say "WP34 CLOCK-TREE STAGE DONE"
