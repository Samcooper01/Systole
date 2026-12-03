#!/bin/bash
# wp35 (2026-10-28 9:50 PM): wp34 with the macro's pins moved off its bottom-right corner (abstract accsub_fake_v9pins,
# config_wp35.mk): the bottom row ends at x 650.952 as on wp33 (wp34: 662.952) and every right-edge Metal 4 pin moves up
# 30 um (lowest now 32 um above the corner). wp34b's detailed route fell to 2,323 by pass 9 (wp33: 3,185) with the
# bottom band cut ~70%, but 1,654 violations sat in the 5 um column beside the corner where reader_resp_bits_data
# wires turn into the lowest right-edge pins. The clock tree stage skips its slow-corner repair (wp34b) and waits for
# 25 GB of free memory first. Copied from wp34_chain.sh:
# wp35 (2026-10-28 1:30 PM): wp33 (floorplan v7b, v7e detailed placement) on a fake accumulator abstract whose 4,422
# bottom-edge Metal 5 pins are spread from a 0.096 um pitch (x 226..651) to 0.144 um (x 26..663), with the 0.024 um
# obstruction slivers between them removed (chain/spread_bottom_pins.py, macro dir accsub_fake_v9pins; libraries and
# boundary signature unchanged). wp33's detailed route stalled at 3,185 violations (pass 9), 92% of them in the band
# under that edge; the side edges (0.144 um pitch) were clean. Runs from the floorplan (new pins seen by global
# placement); stops after the shell route: the real macro is regenerated once with these pins only if the shell closes.
# wp35 v7e (2026-10-28 8 AM): as wp32 (v7d), plus the rest of the response queue's control (write pointer, maybe_full,
# the half-rate phase flop, the empty/full gates and the buffers between them: 55 cells) in the same cluster beside the
# macro's ready pins (chain/pre_dp_v7e.tcl). wp32 closed every path but 2 at the clock tree stage: the read pointer ->
# acc_subsystem/n83 and n77 (-57, -52 ps typical), which ran 300 um down to those gates near the macro's corner and back.
# Extra placed gate: n83 and n77 at least +150 ps (placement timing over-predicted them by 124 ps on wp32: the macro's
# clock pin carries a 490 to 682 ps internal clock-tree arc that ideal clocks ignore). Copied from wp32_chain.sh:
# wp32 v7d (2026-10-27 11:50 PM): as wp31 (v7c), plus the response read-pointer's next-state cone (82 cells, 18
# flops) clustered beside the macro's ready pins (897,1425) before legalizing (chain/pre_dp_v7e.tcl); wp31 closed all
# but those 7 paths (-78 ps typical at the clock tree stage). Placed typical must be >= +20 ps (the clock tree stage
# cost 37 to 56 ps on wp30/wp35). Copied from wp35_chain.sh:
# wp35 v7c (2026-10-27 9:50 PM): resume from wp30's resized global placement (floorplan v7b, seed 2; copied into
# wp35_s2) and redo detailed placement with chain/pre_dp_v7c.tcl, which spreads the reader's response side evenly over
# its box's width (wp30 packed the beat packer into the 90 um next to the macro's right edge; its detailed route
# slowed at 40,106 with 85% of violations there). The clock tree stage repair is setup_hold_tt.sh (100,000 passes).
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; P10=$S/rtl/patches/0010-scratchpad-partition
D=$S/flow/_probe/Scratchpad_fp6; N=$S/flow/_probe/accsub_fake_v9pins; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
R0=$D/results/asap7/Scratchpad/base; W=$S/flow/_probe/wp35_s2; R=$W/results/asap7/Scratchpad/base; LG=$W/logs/asap7/Scratchpad/base
INST=reader,writer,zero_writer,zero_writer_pixel_repeater,mvin_scale_pixel_repeater,read_issue_q,write_dispatch_q_q,write_issue_q,dma_read_pipe,dma_read_pipe_1,dma_read_pipe_2,dma_read_pipe_3
LOG=$C/wp35_chain.log; RUN=$C/wp35_run.log; 
export HR_CLK_RC_LAYER=M7
say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
mk(){ local wh=$1; shift; env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout $1 make DESIGN_CONFIG=$D/config_wp35.mk WORK_HOME=$wh PYTHON_EXE=/usr/bin/python3 NUM_CORES=16 GPL_TIMING_DRIVEN=1 GPL_RANDOM_SEED=2 MAX_PLACE_STEP_COEF=1.03 $2" >> $RUN 2>&1; }
err(){ grep -E 'ERROR|\] Error [12]|FENCE ERROR|no such variable' $RUN | grep -v RSZ-2005 | tail -4 | tee -a $LOG; }
for f in AccumulatorSubsystem_coarse.lef 6_final.gds AccumulatorSubsystem_ss.lib AccumulatorSubsystem_tt.lib AccumulatorSubsystem_ff.lib macro_budget.sdc; do
  [ -s $N/$f ] || { say "STOP: the macro directory lacks $f"; exit 1; }; done
(cd $S/tools && python3 check_boundary_signature.py $N/boundary_signature.txt $P10/AccumulatorSubsystem.v) | tee -a $LOG
[ ${PIPESTATUS[0]} -eq 0 ] || { say "STOP: the macro directory does not belong to the current macro netlist"; exit 1; }
say "WP35 START at the floorplan (fake abstract accsub_fake_v9pins: bottom pins at 0.144 um)"
grep -q 'pre_dp_v7e.tcl' $D/config_wp35.mk && grep -q 'fences_v7b.tcl' $D/config_wp35.mk || { say "STOP: config.mk is not set for v7b fences and v7e detailed placement"; exit 1; }
grep -q '^ACC_ABS = .*accsub_fake_v9pins' $D/config_wp35.mk || { say "STOP: config.mk does not use the spread-pin abstract"; exit 1; }
[ -f $R/1_synth.odb ] || { say "STOP: no synthesis result"; exit 1; }
rm -f $R/2_* $R/3_* $R/4_* $R/5_* $R/6_* $LG/2_* $LG/3_* $LG/4_* $LG/5_* $LG/6_*
say "floorplan and die pin placement"
mk $W 7200 $R/3_2_place_iop.odb; [ -f $R/3_2_place_iop.odb ] || { say "STOP: floorplan or pin placement failed"; err; exit 1; }
# the macro in the database must carry the spread pins (leftmost bottom pin near x 208 + 26.3)
printf 'read_db %s\nset b [ord::get_db_block]; set u [expr {double([[ord::get_db_tech] getDbUnitsPerMicron])}]; set m [$b findInst acc_subsystem]; set mb [$m getBBox]; set lo 1e9; set n 0\nforeach it [$m getITerms] { if {[$it getSigType] ne "SIGNAL"} continue; set bb [$it getBBox]; if {[$bb yMin] - [$mb yMin] < 1000} { incr n; if {[$bb xMin] < $lo} { set lo [$bb xMin] } } }\nset rl 1e9; foreach it [$m getITerms] { if {[$it getSigType] ne "SIGNAL"} continue; set bb [$it getBBox]; if {[$mb xMax] - [$bb xMax] < 1000 && [$bb yMin] < $rl} { set rl [$bb yMin] } }\nputs [format "MACRO BOTTOM PINS %%d leftmost x %%.1f; lowest right-edge pin y %%.1f" $n [expr {$lo/$u}] [expr {$rl/$u}]]\nexit\n' $R/3_2_place_iop.odb > $C/wp35_pincheck.tcl
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME bash -c "source $ORFS/env.sh >/dev/null 2>&1 && openroad -exit -no_init -no_splash $C/wp35_pincheck.tcl" 2>&1 | grep '^MACRO BOTTOM' | tee -a $LOG
lx=$(grep -h '^MACRO BOTTOM PINS' $LOG | tail -1 | awk '{print int($7)}')
ry=$(grep -h '^MACRO BOTTOM PINS' $LOG | tail -1 | awk '{print int($NF)}')
[ -n "$ry" ] && [ "$ry" -ge 1155 ] || { say "STOP: the macro's right-edge pins were not moved up (lowest y ${ry:-unknown}, want about 1160)"; exit 1; }
[ -n "$lx" ] && [ "$lx" -lt 230 ] || { say "STOP: the macro's bottom pins are not where v9 puts them (leftmost x ${lx:-unknown}, want about 222)"; exit 1; }
say "global placement, seed 2 (v7b fences)"
mk $W 5400 $R/3_3_place_gp.odb; [ -f $R/3_3_place_gp.odb ] || { say "STOP: global placement failed"; err; exit 1; }
for f in mvin_rep wr_chan wrq_box tl_chan reader_core reader_r; do grep -q "^FENCE $f.*: [1-9]" $RUN || { say "STOP: fence $f matched no cells"; exit 1; }; done
say "detailed placement (v7e)"
mk $W 3600 "$R/3_place.odb $R/3_place.sdc DETAIL_PLACEMENT_ARGS='-max_displacement {80 80}'"; [ -f $R/3_place.odb ] && [ -f $R/3_place.sdc ] || { say "STOP: detailed placement failed"; err; exit 1; }
grep -E 'READER SPREAD|EVICT moved|READY CONE|QUEUE CONTROL' $LG/3_5_place_dp.log | tee -a $LOG
grep -q 'QUEUE CONTROL moved [1-9]' $LG/3_5_place_dp.log || { say "STOP: the queue control was not moved"; exit 1; }
grep -q 'QUEUE CONTROL member _223942_ 1' $LG/3_5_place_dp.log || { say "STOP: the empty/full AO21 is not in the cluster"; exit 1; }
grep -q 'READY CONE moved [1-9]' $LG/3_5_place_dp.log || { say "STOP: the ready cone was not moved"; exit 1; }
grep -q 'READER SPREAD moved [1-9]' $LG/3_5_place_dp.log || { say "STOP: the reader spread did not run"; exit 1; }
bash $C/reader_strip.sh $R/3_place.odb | tee -a $LOG
mx=$(grep -h '^READER STRIP MAX' $LOG | tail -1 | awk '{print $4}')
[ -n "$mx" ] && [ "$mx" -le 32 ] || { say "STOP: reader strip still ${mx:-unknown}% dense in its densest 10 um column (wp30: 54)"; exit 1; }
grep -q 'set_multicycle_path' $R/3_place.sdc || { say "STOP: the placed constraints lost the half-rate multicycle paths"; exit 1; }
bash $C/hr_corner_sta.sh $W $R/3_place.odb $R/3_place.sdc placement wp35_placed | tee -a $LOG
tt=$(grep -h '^HRSTA_RESULT' $C/wp35_placed_sta_TT.log | awk '{print $3}')
[ -n "$tt" ] && [ "$tt" -ge 20 ] || { say "STOP: placed typical worst ${tt:-none} ps at 1000 ps (v7d gate: at least +20 ps, the clock tree stage cost 37 to 56 ps on wp30 and wp31)"; exit 2; }
# the two wp32 failures, by name (placement timing over-predicts them; see the header)
T=$C/wp35_placed_pins_TT.tcl; L0=$(grep -n '^proc ps' $C/wp35_placed_sta_TT.tcl | cut -d: -f1)
head -$((L0-1)) $C/wp35_placed_sta_TT.tcl > $T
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
bash $C/hr_corner_sta.sh $W $R/4_cts.odb $R/4_cts.sdc placement wp35_cts | tee -a $LOG
# ---- 4. typical-corner hold repair
say "typical-corner setup then hold repair"
bash $C/setup_hold_tt.sh $W $R/4_cts.odb $R/4_cts.sdc $R/4_cts_tthold.odb | tee -a $LOG
[ -f $R/4_cts_tthold.odb ] || { say "STOP: typical hold repair failed"; exit 1; }
# ---- 5. the recheck
say "clock-tree stage recheck, both corners, every endpoint"
bash $C/hr_corner_sta.sh $W $R/4_cts_tthold.odb $R/4_cts.sdc placement wp35_final | tee -a $LOG
say "WP35 CLOCK-TREE STAGE DONE"
