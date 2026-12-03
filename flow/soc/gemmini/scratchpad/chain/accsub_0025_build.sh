#!/bin/bash
# 2026-10-23: the AccumulatorSubsystem rebuilt once with patch 0025 (registered boundary) and per-pin budgets
# (constraints.sdc = block.sdc + macro_budget.sdc). Stage argument: synth (now, Sam 5:40 PM: "start the macro synthesis
# now"; synthesis does not depend on pin positions) or rest (after the pin spread: floorplan to abstract).
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
A=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_0025; R=$A/results/asap7/AccumulatorSubsystem/base; L=$A/logs/asap7/AccumulatorSubsystem/base
LOG=$C/accsub_0025.log; RUN=$C/accsub_0025_run.log
say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
mk(){ env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout $1 make DESIGN_CONFIG=$A/config.mk WORK_HOME=$A PYTHON_EXE=/usr/bin/python3 NUM_CORES=8 $2" >> $RUN 2>&1; }
# every name-dependent input must belong to the netlist in the partition (tools/check_boundary_signature.py).
# SIG_NETLIST (2026-10-24): the netlist the build was made from, when the partition has since renumbered its ports
# (the route stage after 0027 / 0028: checked against the 0027 pre-partition snapshot, which chain/macro_same.py
# finds identical to the current macro apart from port names)
SIGV=${SIG_NETLIST:-$S/rtl/patches/0010-scratchpad-partition/AccumulatorSubsystem.v}
(cd $S/tools && python3 check_boundary_signature.py $A/boundary_signature.txt $SIGV) | tee -a $LOG
[ ${PIPESTATUS[0]} -eq 0 ] || { say "STOP: the boundary inputs do not belong to the current macro netlist"; exit 1; }
case ${1:-synth} in
  synth)
    : > $RUN; say "ACCSUB 0025 SYNTH START"
    mk 14400 "$R/1_synth.odb $R/1_synth.sdc"
    [ -f $R/1_synth.odb ] && [ -f $R/1_synth.sdc ] || { say "STOP: synthesis failed"; grep -E 'ERROR|Error' $RUN | tail -4 | tee -a $LOG; exit 1; }
    n=$(grep -c -- '-max -add_delay \[get_ports' $R/1_synth.sdc); say "synthesized; per-pin input budgets carried into 1_synth.sdc: $n"
    grep -E 'Chip area|cells$' $A/reports/asap7/AccumulatorSubsystem/base/synth_stat.txt 2>/dev/null | tail -2 | tee -a $LOG
    say "ACCSUB 0025 SYNTH DONE";;
  rest)
    # (pins: flow/_probe/pin_loop/wp19 map, left and right edges at 0.144 um, bottom 0.096; bank placement: the 10-22
    # rebuild's mirror of the 10-06 placement; the clock tree as before, so the macro's internal latency stays near the
    # 852 ps the budgets assume)
    [ -f $R/1_synth.odb ] && [ -s $A/io_pins.tcl ] && [ -s $A/macro_place.tcl ] || { say "STOP: synthesis, pins or bank placement missing"; exit 1; }
    sta(){ HRSTA_CFG=$A HRSTA_EXTRA_LIBS=/home/sam/eda/srams_systole/mem_0_bank_ext/mem_0_bank_ext.lib bash $C/hr_corner_sta.sh $A "$@"; }
    shell_busy(){ pgrep -f 'detailed_route.tcl|global_route.tcl' >/dev/null; }
    memgate(){ while shell_busy || [ $(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) -lt $1 ]; do sleep 120; done; }
    # RESUME_CTS=1 (2026-10-23 7:45 PM): the placement is kept. The 0026 partition rewrote the macro's RTL files
    # with identical content at 6:54 PM, so make saw newer sources and resynthesized; the stage outputs are touched
    # back into stage order (synthesis < floorplan < placement) and the build continues from the clock tree.
    if [ "${RESUME_CTS:-0}" = 1 ]; then
      [ -f $R/3_place.odb ] || { say "STOP: no placement to resume from"; exit 1; }
      for f in $R/1_* $L/1_*; do touch $f; done; sleep 2
      for f in $R/2_* $L/2_*; do touch $f; done; sleep 2
      for f in $R/3_* $L/3_*; do touch $f; done; sleep 2
      say "resumed from the 7:02 PM placement (stage outputs touched into order); clock tree with repair"
    else
    say "ACCSUB 0025 REST START: floorplan, placement"
    mk 14400 "$R/3_place.odb $R/3_place.sdc"; [ -f $R/3_place.odb ] && [ -f $R/3_place.sdc ] || { say "STOP: floorplan / placement failed"; grep -E 'ERROR|Error' $RUN | tail -4 | tee -a $LOG; exit 1; }
    sta $R/3_place.odb $R/3_place.sdc placement acc0025_placed | tee -a $LOG
    tt=$(grep -h '^HRSTA_RESULT' $C/acc0025_placed_sta_TT.log | awk '{print $3}')
    [ -n "$tt" ] && [ "$tt" -ge -300 ] || { say "STOP: placed typical worst ${tt:-none} ps at 1000 ps (register to register, before repair)"; exit 2; }
    say "placed (typical worst $tt ps register to register); clock tree with repair"
    fi
    mk 14400 "$R/4_cts.odb $R/4_cts.sdc"; [ -f $R/4_cts.odb ] || { say "STOP: clock tree failed"; grep -E 'ERROR|Error' $RUN | tail -4 | tee -a $LOG; exit 1; }
    sta $R/4_cts.odb $R/4_cts.sdc placement acc0025_cts | tee -a $LOG
    tt=$(grep -h '^HRSTA_RESULT' $C/acc0025_cts_sta_TT.log | awk '{print $3}')
    [ -n "$tt" ] && [ "$tt" -ge -100 ] || { say "STOP: typical worst ${tt:-none} ps at 1000 ps after the clock tree"; exit 2; }
    memgate 30; say "clock tree ok (typical worst $tt ps); global route"
    mk 14400 $R/5_1_grt.odb; [ -f $R/5_1_grt.odb ] || { say "STOP: global route failed"; grep -E 'ERROR|Error|GRT-0116' $RUN | tail -4 | tee -a $LOG; exit 1; }
    memgate 52; say "detailed route ($(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) GB available)"
    mk 43200 $R/5_route.odb; [ -f $R/5_route.odb ] || { say "STOP: detailed route failed"; grep -E 'ERROR|Error' $RUN | tail -4 | tee -a $LOG; exit 1; }
    grep -E 'violations' $A/logs/asap7/AccumulatorSubsystem/base/5_2_route.log | tail -1 | tee -a $LOG
    mk 28800 finish; [ -f $R/6_final.odb ] && [ -f $R/6_final.gds ] || { say "STOP: finish failed"; grep -E "ERROR|Error|No rule" $RUN | tail -3 | tee -a $LOG; exit 1; }
    if [ -f $R/6_final.spef ]; then sta $R/6_final.odb $R/6_final.sdc spef:$R/6_final.spef acc0025_final | tee -a $LOG
    else sta $R/6_final.odb $R/6_final.sdc placement acc0025_final | tee -a $LOG; fi
    say "abstract and per-corner timing models"
    mk 28800 generate_abstract; VT=SLVT bash $S/flow/common/write_corner_models.sh $R AccumulatorSubsystem >> $RUN 2>&1 && say "corner models written" || say "WARNING: corner models failed"
    say "ACCSUB 0025 BUILD DONE";;
  route)
    # 2026-10-24: detailed route again from the global route, after chain/macro_pins_min_width.tcl set every signal pin
    # to the layer's minimum width (the first route stalled at 11,810 violations, all at the 72 nm pins)
    [ -f $R/5_1_grt.odb ] && [ -f $R/5_1_grt.wide_pins.odb ] || { say "STOP: no global route, or no wide-pin backup (pins not fixed)"; exit 1; }
    sta(){ HRSTA_CFG=$A HRSTA_EXTRA_LIBS=/home/sam/eda/srams_systole/mem_0_bank_ext/mem_0_bank_ext.lib bash $C/hr_corner_sta.sh $A "$@"; }
    shell_busy(){ pgrep -f 'detailed_route.tcl|global_route.tcl' >/dev/null; }
    memgate(){ while shell_busy || [ $(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) -lt $1 ]; do sleep 120; done; }
    memgate 52; say "detailed route ($(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) GB available)"
    mk 43200 $R/5_route.odb; [ -f $R/5_route.odb ] || { say "STOP: detailed route failed"; grep -E 'ERROR|Error' $RUN | tail -4 | tee -a $LOG; exit 1; }
    grep -E 'violations' $A/logs/asap7/AccumulatorSubsystem/base/5_2_route.log | tail -1 | tee -a $LOG
    mk 28800 finish; [ -f $R/6_final.odb ] && [ -f $R/6_final.gds ] || { say "STOP: finish failed"; grep -E "ERROR|Error|No rule" $RUN | tail -3 | tee -a $LOG; exit 1; }
    if [ -f $R/6_final.spef ]; then sta $R/6_final.odb $R/6_final.sdc spef:$R/6_final.spef acc0025_final | tee -a $LOG
    else sta $R/6_final.odb $R/6_final.sdc placement acc0025_final | tee -a $LOG; fi
    say "abstract and per-corner timing models"
    mk 28800 generate_abstract; VT=SLVT bash $S/flow/common/write_corner_models.sh $R AccumulatorSubsystem >> $RUN 2>&1 && say "corner models written" || say "WARNING: corner models failed"
    say "ACCSUB 0025 BUILD DONE";;
  *) echo "unknown stage $1"; exit 1;;
esac
