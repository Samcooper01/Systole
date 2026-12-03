#!/bin/bash
# 2026-10-29 10:15 PM: the AccumulatorSubsystem rebuilt with the v11 pins (Sam: once the shell is closed at 1 GHz typical,
# iterate on the macro until it is closed). The shell (wp35e, routed, threshold-voltage hold swaps) closed at 1 GHz
# typical against the fake v11 abstract; this build puts the real macro's pins exactly there.
# Directory AccumulatorSubsystem_v11 = the 0025 build's config, constraints, budgets and bank placement, its synthesis
# (copied and touched into stage order; chain/macro_same.py: same netlist), and io_pins.tcl generated from the v11
# abstract (names mapped back to this netlist). Pins are 0.024 um wide and the export does not grow them.
# Gates: pins where the plan puts them and minimum width (after placement); placed typical >= -300 ps register to
# register; clock tree typical >= -100 ps; memory before the routes; then finish, the macro's own routed timing, the
# abstract and corner models, and prep_real_macro_v11.sh (rename to the shell's names, positions checked against v11).
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
A=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11; R=$A/results/asap7/AccumulatorSubsystem/base; L=$A/logs/asap7/AccumulatorSubsystem/base
LOG=$C/accsub_v11.log; RUN=$C/accsub_v11_run.log
say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
mk(){ env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout $1 make DESIGN_CONFIG=$A/config.mk WORK_HOME=$A PYTHON_EXE=/usr/bin/python3 NUM_CORES=${3:-16} $2" >> $RUN 2>&1; }
err(){ grep -E 'ERROR|\] Error [12]|No rule' $RUN | tail -4 | tee -a $LOG; }
sta(){ HRSTA_CFG=$A HRSTA_EXTRA_LIBS=/home/sam/eda/srams_systole/mem_0_bank_ext/mem_0_bank_ext.lib bash $C/hr_corner_sta.sh $A "$@"; }
memgate(){ while [ $(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) -lt $1 ]; do sleep 120; done; }
OLD=$S/rtl/patches/0027-mvout-req-registered/pre_partition/AccumulatorSubsystem.v
python3 $C/macro_same.py $OLD $S/rtl/patches/0010-scratchpad-partition/AccumulatorSubsystem.v | grep -q 'MACRO SAME' || { say "STOP: the current macro netlist differs from the one synthesized"; exit 1; }
[ -f $R/1_synth.odb ] && [ -s $A/io_pins.tcl ] || { say "STOP: no synthesis or no pin plan"; exit 1; }
: > $RUN
say "ACCSUB V11 START: floorplan and placement (0025 synthesis, v11 pins)"
mk 14400 "$R/3_place.odb $R/3_place.sdc"; [ -f $R/3_place.odb ] && [ -f $R/3_place.sdc ] || { say "STOP: floorplan / placement failed"; err; exit 1; }
# every signal pin at its plan position (half a track) and the layer's minimum width
cat > $C/accsub_v11_pincheck.tcl <<EOF
read_db $R/3_place.odb
set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
array set plan {}
set f [open $A/io_pins.tcl]; while {[gets \$f l] >= 0} { if {[regexp {pin_name \{(\S+)\} -layer (\S+) -location \{(\S+) (\S+)\}} \$l -> n ly x y]} { set plan(\$n) [list \$ly \$x \$y] } }; close \$f
set n 0; set far 0; set wide 0; set miss 0
foreach bt [[ord::get_db_block] getBTerms] {
  if {[\$bt getSigType] ne "SIGNAL"} continue
  incr n
  if {![info exists plan([\$bt getName])]} { incr miss; continue }
  lassign \$plan([\$bt getName]) ly x y
  foreach bp [\$bt getBPins] { foreach b [\$bp getBoxes] {
    set cx [expr {([\$b xMin] + [\$b xMax]) / 2.0 / \$dbu}]; set cy [expr {([\$b yMin] + [\$b yMax]) / 2.0 / \$dbu}]
    if {abs(\$cx - \$x) > 0.025 || abs(\$cy - \$y) > 0.025 || [[\$b getTechLayer] getName] ne \$ly} { incr far }
    if {min([\$b getDX], [\$b getDY]) > [[\$b getTechLayer] getWidth]} { incr wide }
  } }
}
puts "PINCHECK \$n signal pins: \$miss not in the plan, \$far away from the plan, \$wide wider than the layer minimum"
exit
EOF
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME bash -c "source $ORFS/env.sh >/dev/null 2>&1 && openroad -exit -no_init -no_splash $C/accsub_v11_pincheck.tcl" 2>&1 | grep '^PINCHECK' | tee -a $LOG
grep -q 'PINCHECK 11482 signal pins: 0 not in the plan, 0 away from the plan, 0 wider' $LOG || { say "STOP: the placed pins do not match the v11 plan"; exit 1; }
sta $R/3_place.odb $R/3_place.sdc placement accv11_placed | tee -a $LOG
tt=$(grep -h '^HRSTA_RESULT' $C/accv11_placed_sta_TT.log | awk '{print $3}')
[ -n "$tt" ] && [ "$tt" -ge -300 ] || { say "STOP: placed typical worst ${tt:-none} ps at 1000 ps (register to register, before repair)"; exit 2; }
say "placed (typical worst $tt ps register to register); clock tree"
mk 14400 "$R/4_cts.odb $R/4_cts.sdc"; [ -f $R/4_cts.odb ] || { say "STOP: clock tree failed"; err; exit 1; }
sta $R/4_cts.odb $R/4_cts.sdc placement accv11_cts | tee -a $LOG
tt=$(grep -h '^HRSTA_RESULT' $C/accv11_cts_sta_TT.log | awk '{print $3}')
[ -n "$tt" ] && [ "$tt" -ge -100 ] || { say "STOP: typical worst ${tt:-none} ps at 1000 ps after the clock tree"; exit 2; }
memgate 30; say "clock tree ok (typical worst $tt ps); global route"
mk 14400 $R/5_1_grt.odb; [ -f $R/5_1_grt.odb ] || { say "STOP: global route failed"; err; exit 1; }
memgate 52; say "detailed route ($(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) GB available)"
mk 43200 $R/5_route.odb 8; [ -f $R/5_route.odb ] || { say "STOP: detailed route failed"; err; exit 1; }
grep -E 'violations' $L/5_2_route.log | tail -1 | tee -a $LOG
mk 28800 finish; [ -f $R/6_final.odb ] && [ -f $R/6_final.gds ] || { say "STOP: finish failed"; err; exit 1; }
if [ -f $R/6_final.spef ]; then sta $R/6_final.odb $R/6_final.sdc spef:$R/6_final.spef accv11_final | tee -a $LOG
else sta $R/6_final.odb $R/6_final.sdc placement accv11_final | tee -a $LOG; fi
say "abstract and per-corner timing models"
mk 28800 generate_abstract; VT=SLVT bash $S/flow/common/write_corner_models.sh $R AccumulatorSubsystem >> $RUN 2>&1 && say "corner models written" || say "WARNING: corner models failed"
say "ACCSUB V11 BUILD DONE; export for the shell"
bash $C/prep_real_macro_v11.sh || { say "STOP: export / rename / v11 shape check failed"; exit 1; }
say "ACCSUB V11 EXPORTED"
