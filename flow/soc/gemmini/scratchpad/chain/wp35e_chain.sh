#!/bin/bash
# wp35e (2026-10-29 3:15 PM): wp35d with the v11 fake abstract (v10 plus every left- and right-edge Metal 4 pin 0.024 um
# tall about its centre). wp35d's route cleared the corner and the bottom band (pass 6: 497, from ~3,000) and reached 27
# by pass 17, then sat at 36: all on the left edge (x 208.0..208.2), Metal 4 Rect Only / shorts where router wires
# merged with the 0.072 um pins, and Metal 6 spacing beside them. Config config_wp35e.mk. From wp35d_chain.sh:
# wp35e (2026-10-29 8:30 AM): wp35b's placement with the v10 fake abstract swapped in (chain/swap_macro.tcl:
# accsub_fake_v11pins = v9 with every bottom pin 0.024 um wide about its centre) and detailed placement v7g (the v7f
# reader_resp_bits_data cone move run before the reader spread, so the spread evens the moved gates out). wp35c (v9,
# v7f) at pass 6: the corner column fell from 1,721 to ~100 but 1,115 appeared just east of it, and ~1,060 stayed
# inside the macro's bottom 0.3 um between its 0.072 um Metal 5 pins. Config config_wp35e.mk. From wp35c_chain.sh:
# wp35e (2026-10-29 4 AM): wp35b (wp34's placement, v9 macro swapped in) with detailed placement v7f = v7e plus the
# reader_resp_bits_data cone gates below the macro's bottom-right corner (x 780..898, y < 1128; 3,837 cells) mirrored
# east of it (x 905..1023). wp34b and wp35b both jammed ~1,730 wire-against-wire violations into the 5 um column beside
# that corner (wp33: 151); the right-edge pin shift (wp35b) did not change it. Config config_wp35e.mk. From wp35b_chain.sh:
# wp35e (2026-10-28 11:15 PM): wp34's placement (v8 pins, typical +80 ps at placement) with the accumulator macro swapped
# to the v9 fake abstract (chain/swap_macro_v9.tcl: bottom row x 14..651, right-edge pins up 30 um, off the corner where
# wp34b's route jammed), then v7e detailed placement and the rest as wp34b (clock tree without slow-corner repair after
# waiting for 25 GB, typical setup and hold repair, recheck). wp35 (fresh global placement on v9) failed placement at
# -69 ps: memory 2's read-enable gates landed on the far side of the memory from its write queue. Built from wp33_chain.sh:
# wp35e v7e (2026-10-28 8 AM): as wp32 (v7d), plus the rest of the response queue's control (write pointer, maybe_full,
# the half-rate phase flop, the empty/full gates and the buffers between them: 55 cells) in the same cluster beside the
# macro's ready pins (chain/pre_dp_v7e.tcl). wp32 closed every path but 2 at the clock tree stage: the read pointer ->
# acc_subsystem/n83 and n77 (-57, -52 ps typical), which ran 300 um down to those gates near the macro's corner and back.
# Extra placed gate: n83 and n77 at least +150 ps (placement timing over-predicted them by 124 ps on wp32: the macro's
# clock pin carries a 490 to 682 ps internal clock-tree arc that ideal clocks ignore). Copied from wp32_chain.sh:
# wp32 v7d (2026-10-27 11:50 PM): as wp31 (v7c), plus the response read-pointer's next-state cone (82 cells, 18
# flops) clustered beside the macro's ready pins (897,1425) before legalizing (chain/pre_dp_v7e.tcl); wp31 closed all
# but those 7 paths (-78 ps typical at the clock tree stage). Placed typical must be >= +20 ps (the clock tree stage
# cost 37 to 56 ps on wp30/wp35e). Copied from wp35e_chain.sh:
# wp35e v7c (2026-10-27 9:50 PM): resume from wp30's resized global placement (floorplan v7b, seed 2; copied into
# wp35e_s2) and redo detailed placement with chain/pre_dp_v7c.tcl, which spreads the reader's response side evenly over
# its box's width (wp30 packed the beat packer into the 90 um next to the macro's right edge; its detailed route
# slowed at 40,106 with 85% of violations there). The clock tree stage repair is setup_hold_tt.sh (100,000 passes).
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; P10=$S/rtl/patches/0010-scratchpad-partition
D=$S/flow/_probe/Scratchpad_fp6; N=$S/flow/_probe/accsub_fake_v11pins; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
R0=$D/results/asap7/Scratchpad/base; W=$S/flow/_probe/wp35e_s2; R=$W/results/asap7/Scratchpad/base; LG=$W/logs/asap7/Scratchpad/base
INST=reader,writer,zero_writer,zero_writer_pixel_repeater,mvin_scale_pixel_repeater,read_issue_q,write_dispatch_q_q,write_issue_q,dma_read_pipe,dma_read_pipe_1,dma_read_pipe_2,dma_read_pipe_3
LOG=$C/wp35e_chain.log; RUN=$C/wp35e_run.log; 
export HR_CLK_RC_LAYER=M7
say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
mk(){ local wh=$1; shift; env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout $1 make DESIGN_CONFIG=$D/config_wp35e.mk WORK_HOME=$wh PYTHON_EXE=/usr/bin/python3 NUM_CORES=16 GPL_TIMING_DRIVEN=1 GPL_RANDOM_SEED=2 MAX_PLACE_STEP_COEF=1.03 $2" >> $RUN 2>&1; }
err(){ grep -E 'ERROR|\] Error [12]|FENCE ERROR|no such variable' $RUN | grep -v RSZ-2005 | tail -4 | tee -a $LOG; }
for f in AccumulatorSubsystem_coarse.lef 6_final.gds AccumulatorSubsystem_ss.lib AccumulatorSubsystem_tt.lib AccumulatorSubsystem_ff.lib macro_budget.sdc; do
  [ -s $N/$f ] || { say "STOP: the macro directory lacks $f"; exit 1; }; done
(cd $S/tools && python3 check_boundary_signature.py $N/boundary_signature.txt $P10/AccumulatorSubsystem.v) | tee -a $LOG
[ ${PIPESTATUS[0]} -eq 0 ] || { say "STOP: the macro directory does not belong to the current macro netlist"; exit 1; }
say "WP35E RESUME at detailed placement (v7e: reader response side spread, the response queue's control beside the ready pins)"
[ -f $R/3_4_place_resized.odb ] || { say "STOP: no resized global placement to resume from"; exit 1; }
printf 'read_db %s\nset m [[ord::get_db_block] findInst acc_subsystem]\nputs "MACRO MASTER LIB [[[$m getMaster] getLib] getName]"\nexit\n' $R/3_4_place_resized.odb > $C/wp35e_libcheck.tcl
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME bash -c "source $ORFS/env.sh >/dev/null 2>&1 && openroad -exit -no_init -no_splash $C/wp35e_libcheck.tcl" 2>&1 | grep '^MACRO MASTER' | tee -a $LOG
grep -q 'MACRO MASTER LIB AccumulatorSubsystem_v11' $LOG || { say "STOP: the resized placement does not carry the v9 macro"; exit 1; }
grep -q 'pre_dp_v7g.tcl' $D/config_wp35e.mk || { say "STOP: config.mk does not use pre_dp_v7e.tcl"; exit 1; }
rm -f $R/3_5_place_dp.odb $R/3_place.odb $R/3_place.sdc $R/4_* $R/5_* $R/6_* $R/route.guide $R/hold_tt.log $R/hold_tt_run.tcl $LG/3_5_* $LG/4_* $LG/5_* $LG/6_*
touch $R/3_4_place_resized.odb
say "detailed placement (v7e)"
mk $W 3600 "$R/3_place.odb $R/3_place.sdc DETAIL_PLACEMENT_ARGS='-max_displacement {80 80}'"; [ -f $R/3_place.odb ] && [ -f $R/3_place.sdc ] || { say "STOP: detailed placement failed"; err; exit 1; }
grep -E 'READER SPREAD|EVICT moved|READY CONE|QUEUE CONTROL|DATA CONE' $LG/3_5_place_dp.log | tee -a $LOG
grep -q 'DATA CONE moved [1-9]' $LG/3_5_place_dp.log || { say "STOP: the data cone was not moved"; exit 1; }
grep -q 'QUEUE CONTROL moved [1-9]' $LG/3_5_place_dp.log || { say "STOP: the queue control was not moved"; exit 1; }
grep -q 'QUEUE CONTROL member _223942_ 1' $LG/3_5_place_dp.log || { say "STOP: the empty/full AO21 is not in the cluster"; exit 1; }
grep -q 'READY CONE moved [1-9]' $LG/3_5_place_dp.log || { say "STOP: the ready cone was not moved"; exit 1; }
grep -q 'READER SPREAD moved [1-9]' $LG/3_5_place_dp.log || { say "STOP: the reader spread did not run"; exit 1; }
bash $C/reader_strip.sh $R/3_place.odb | tee -a $LOG
mx=$(grep -h '^READER STRIP MAX' $LOG | tail -1 | awk '{print $4}')
[ -n "$mx" ] && [ "$mx" -le 32 ] || { say "STOP: reader strip still ${mx:-unknown}% dense in its densest 10 um column (wp30: 54)"; exit 1; }
grep -q 'set_multicycle_path' $R/3_place.sdc || { say "STOP: the placed constraints lost the half-rate multicycle paths"; exit 1; }
bash $C/hr_corner_sta.sh $W $R/3_place.odb $R/3_place.sdc placement wp35e_placed | tee -a $LOG
tt=$(grep -h '^HRSTA_RESULT' $C/wp35e_placed_sta_TT.log | awk '{print $3}')
[ -n "$tt" ] && [ "$tt" -ge 20 ] || { say "STOP: placed typical worst ${tt:-none} ps at 1000 ps (v7d gate: at least +20 ps, the clock tree stage cost 37 to 56 ps on wp30 and wp31)"; exit 2; }
# the two wp32 failures, by name (placement timing over-predicts them; see the header)
T=$C/wp35e_placed_pins_TT.tcl; L0=$(grep -n '^proc ps' $C/wp35e_placed_sta_TT.tcl | cut -d: -f1)
head -$((L0-1)) $C/wp35e_placed_sta_TT.tcl > $T
echo 'foreach p {n83 n77} { set ps [find_timing_paths -to [get_pins acc_subsystem/$p] -sort_by_slack -group_path_count 1]; puts [format "PINSLACK %s %.0f" $p [get_property [lindex $ps 0] slack]] }; exit' >> $T
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME bash -c "source $ORFS/env.sh >/dev/null 2>&1 && timeout 3600 openroad -exit -no_init -no_splash $T" 2>&1 | grep '^PINSLACK' | tee -a $LOG
for p in n83 n77; do v=$(grep -h "^PINSLACK $p " $LOG | tail -1 | awk '{print $3}')
  [ -n "$v" ] && [ "$v" -ge 150 ] || { say "STOP: placed typical slack at acc_subsystem/$p ${v:-none} ps (gate: at least +150 ps)"; exit 2; }; done
# ---- 3. clock tree (wp17 recipe)
while [ $(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) -lt 25 ]; do sleep 120; done
say "clock tree: clock on M7 / routed from M6, no trunk, measured balance, no slow-corner repair (wp34b)"
mk $W 14400 "$R/4_cts.odb SKIP_CTS_REPAIR_TIMING=1 HR_CG_NO_TRUNK=1 HR_CLK_RC_LAYER=M7 MIN_CLK_ROUTING_LAYER=M6 HR_CB_NO_REPAIR=1 PRE_CTS_TCL=$C/cts_pre_v6.tcl POST_CTS_TCL=$C/clock_balance_v6.tcl CTS_ARGS='-sink_clustering_enable -repair_clock_nets -no_insertion_delay'"
[ -f $R/4_cts.odb ] || { say "STOP: clock tree failed"; err; exit 1; }
grep -E 'CLOCK RC|CLOCK BALANCE final|RSZ-0032' $LG/4_1_cts.log | tail -3 | tee -a $LOG
bash $C/hr_corner_sta.sh $W $R/4_cts.odb $R/4_cts.sdc placement wp35e_cts | tee -a $LOG
# ---- 4. typical-corner hold repair
say "typical-corner setup then hold repair"
bash $C/setup_hold_tt.sh $W $R/4_cts.odb $R/4_cts.sdc $R/4_cts_tthold.odb | tee -a $LOG
[ -f $R/4_cts_tthold.odb ] || { say "STOP: typical hold repair failed"; exit 1; }
# ---- 5. the recheck
say "clock-tree stage recheck, both corners, every endpoint"
bash $C/hr_corner_sta.sh $W $R/4_cts_tthold.odb $R/4_cts.sdc placement wp35e_final | tee -a $LOG
say "WP35E CLOCK-TREE STAGE DONE"
