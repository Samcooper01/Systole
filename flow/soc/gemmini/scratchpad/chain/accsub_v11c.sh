#!/bin/bash
# 2026-10-30 12 PM: v11c = v11b (below) with the pins extended inward along their tracks and the keep-outs without the
# pins' own signal (chain/pin_ext_plan.py, chain/macro_keepouts_v2.tcl). v11b stalled at 672 route violations: the
# shell's wiring for neighbouring pins hugs the inside of the macro edge in front of the pins' inner ends. v11b's
# outputs are in AccumulatorSubsystem_v11/_v11b/.
# 2026-10-30 7:10 AM: v11b, the AccumulatorSubsystem routed around the frozen shell's metal (Sam: the shell is frozen,
# iterate the macro until it closes). v11 (v11a, kept in AccumulatorSubsystem_v11/_v11a/) closed its own timing at
# 1 GHz typical (+12.4 / +0.3 ps) and the shell re-timed against it at +22 / +2 ps, but its own metal in the 3 um edge
# band conflicts with 12,393 shell wire shapes (chain/shell_realv11a_drc.rpt). Same placement and clock tree (4_cts.odb);
# the global route gets the shell's Metal 2..7 shapes inside the footprint as obstructions (chain/macro_keepouts.tcl),
# then: the typical-corner repair, detailed route, finish, routed timing (accsub_v11_route.sh), the threshold-voltage
# hold swap (accsub_v11_vt_hold.sh), finals without the keep-outs, layout merge, export, the shell re-timed
# (accsub_v11_vt_export.sh), and the shell's routing checked against the real abstract (shell_realv11_drc.sh,
# pin_end_samenet.py).
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
A=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11; R=$A/results/asap7/AccumulatorSubsystem/base; L=$A/logs/asap7/AccumulatorSubsystem/base
LOG=$C/accsub_v11.log; RUN=$C/accsub_v11_run.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
[ -f $R/4_cts.odb ] && [ ! -e $R/5_1_grt.odb ] || { say "STOP: v11b needs the clock-tree database and no global route yet"; exit 1; }
[ -s $C/shell_keepouts_v2.txt ] && [ -s $C/pin_ext.txt ] || { say "STOP: no v2 keep-outs or pin extension plan"; exit 1; }
[ $(df --output=avail -BG $R | tail -1 | tr -dc 0-9) -ge 12 ] || { say "STOP: under 12 GB of disk free"; exit 1; }
say "ACCSUB V11C START: pins extended inward, global route with the frozen shell's metal (v2) as obstructions"
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout 14400 make DESIGN_CONFIG=$A/config.mk WORK_HOME=$A PYTHON_EXE=/usr/bin/python3 NUM_CORES=16 $R/5_1_grt.odb PRE_GLOBAL_ROUTE_TCL=$C/macro_keepouts_v2.tcl" >> $RUN 2>&1
grep -h -E 'SHELL KEEPOUTS|PIN EXTEND' $L/5_1_grt.log | tee -a $LOG
grep -q 'PIN EXTEND: [1-9][0-9]* pins extended .* 0 not found' $L/5_1_grt.log || { say "STOP: the pins were not extended"; exit 1; }
grep -q 'SHELL KEEPOUTS created [1-9]' $L/5_1_grt.log || { say "STOP: the keep-outs were not created"; exit 1; }
[ -f $R/5_1_grt.odb ] || { say "STOP: global route failed"; grep -E 'ERROR|GRT-0116' $RUN | tail -3 | tee -a $LOG; exit 1; }
STOP_AFTER_FINAL_STA=1 bash $C/accsub_v11_route.sh || { say "STOP: repair / route / finish stopped"; exit 1; }
[ -f $R/6_final.odb ] && [ -f $R/6_final.spef ] || { say "STOP: no routed final"; exit 1; }
bash $C/accsub_v11_vt_hold.sh
grep -q '^VT after swaps: hold worst .* 0 endpoints below -1 ps' $C/accsub_v11_vt_hold.log || { say "STOP: the macro's hold swap did not close"; exit 1; }
bash $C/accsub_v11_vt_export.sh || { say "STOP: export"; exit 1; }
grep -q 'REAL MACRO DIRECTORY READY' $C/prep_real_macro_v11.log || { say "STOP: no real macro directory"; exit 1; }
say "the shell's routing against the real v11c abstract"
DRC_BASELINE=0 bash $C/shell_realv11_drc.sh
(cd $S/tools && python3 $C/pin_end_samenet.py $C/shell_realv11_drc.rpt $C/shell_keepouts_v2.txt $S/flow/_probe/wp35e_s2/results/asap7/Scratchpad/base/6_final.def $R/6_final.def $S/rtl/patches/0027-mvout-req-registered/pre_partition/AccumulatorSubsystem.v $S/rtl/patches/0010-scratchpad-partition/AccumulatorSubsystem.v) 2>&1 | tee -a $LOG
python3 $C/abstract_vs_metal.py $C/shell_realv11_drc.rpt $R/6_final.def 2>&1 | tee -a $LOG
say "ACCSUB V11C DONE"
