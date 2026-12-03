#!/bin/bash
# 2026-10-22 overnight: rebuild the real AccumulatorSubsystem once, at the pins the Scratchpad shell was placed
# against (the fake abstract of probe wp15), on the current RTL (patch 0016's registered read request, macro
# unchanged by 0017-0024). New directory: the 10-06 build stays as it was. Same flow as that build except:
#   IO_CONSTRAINTS = one fixed place_pin per pin from the fake abstract (tools/lef_pins_to_place_pin.py);
#   DIE_AREA / CORE_AREA = the 10-06 build's (the fake abstract's 689.233 um square);
#   files.f = the current macro closure (chain/accsub_files_v2.f).
# Gates: placed typical worst at a 1000 ps clock >= -300 ps (before timing repair); after the clock tree with
# repair >= -100 ps; global and detailed route wait until the shell's route chain is past them (one big route at a
# time) and for 30 GB of available memory. Then two-corner timing and the per-corner timing models.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
OLD=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem
A=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_hr; R=$A/results/asap7/AccumulatorSubsystem/base
LOG=$C/accsub_hr.log; RUN=$C/accsub_hr_run.log; : > $LOG; : > $RUN
LEF=$S/flow/_probe/pin_loop/wp15/AccumulatorSubsystem_coarse.lef
say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
mk(){ env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout $1 make DESIGN_CONFIG=$A/config.mk WORK_HOME=$A PYTHON_EXE=/usr/bin/python3 NUM_CORES=12 $2" >> $RUN 2>&1; }
err(){ grep -E 'ERROR|\] Error [12]' $RUN | tail -4 | tee -a $LOG; }
shell_route_busy(){ ! grep -qE 'WP15 ROUTE DONE|STOP' $C/wp15_route.log && grep -qE 'global route|detailed route' $C/wp15_route.log && ! grep -q 'finishing' $C/wp15_route.log; }
sta(){ HRSTA_CFG=$A HRSTA_EXTRA_LIBS=/home/sam/eda/srams_systole/mem_0_bank_ext/mem_0_bank_ext.lib bash $C/hr_corner_sta.sh $A "$@"; }
say "ACCSUB HR BUILD START"
if [ ! -f $A/config.mk ]; then   # setup once: a rerun must not touch the inputs of finished stages
mkdir -p $A; cp $OLD/Makefile $A/; cp $C/accsub_files_v2.f $A/files.f
python3 $S/tools/lef_pins_to_place_pin.py $LEF AccumulatorSubsystem $A/io_pins.tcl | tee -a $LOG
grep -v -E '^export (IO_CONSTRAINTS|CORE_UTILIZATION|CORE_ASPECT_RATIO) ' $OLD/config.mk > $A/config.mk
cat >> $A/config.mk <<EOF
# ---- 2026-10-22 rebuild at the shell's pins (chain/accsub_hr_build.sh) ----
export IO_CONSTRAINTS = $A/io_pins.tcl
export DIE_AREA = 0 0 689.233 689.233
export CORE_AREA = 1.026 1.080 688.230 688.230
# per-corner library lists for chain/hr_corner_sta.sh only (not exported as CORNERS: the flow stays single-corner
# like the 10-06 build)
SS_LIB_FILES = \$(WC_\$(LIB_MODEL)_LIB_FILES)
TT_LIB_FILES = \$(TC_\$(LIB_MODEL)_LIB_FILES)
EOF
fi
grep -E 'IO_CONSTRAINTS|DIE_AREA|CORE_AREA|CORE_UTIL' $A/config.mk | tee -a $LOG
say "synthesis, floorplan, placement"
mk 14400 "$R/3_place.odb $R/3_place.sdc"; [ -f $R/3_place.odb ] && [ -f $R/3_place.sdc ] || { say "STOP: synthesis / floorplan / placement failed"; err; exit 1; }
grep -h 'lef pin plan' $A/logs/asap7/AccumulatorSubsystem/base/2_1_floorplan.log $A/logs/asap7/AccumulatorSubsystem/base/3_2_place_iop.log 2>/dev/null | tail -2 | tee -a $LOG
sta $R/3_place.odb $R/3_place.sdc placement accsub_hr_placed | tee -a $LOG
tt=$(grep -h '^HRSTA_RESULT' $C/accsub_hr_placed_sta_TT.log | awk '{print $3}')
[ -n "$tt" ] || { say "STOP: no typical timing after placement"; exit 1; }
[ "$tt" -ge -300 ] || { say "STOP: placed typical worst $tt ps at 1000 ps"; exit 2; }
say "placed (typical worst $tt ps before repair); clock tree with repair"
mk 14400 "$R/4_cts.odb $R/4_cts.sdc"; [ -f $R/4_cts.odb ] || { say "STOP: clock tree failed"; err; exit 1; }
sta $R/4_cts.odb $R/4_cts.sdc placement accsub_hr_cts | tee -a $LOG
tt=$(grep -h '^HRSTA_RESULT' $C/accsub_hr_cts_sta_TT.log | awk '{print $3}')
[ -n "$tt" ] && [ "$tt" -ge -100 ] || { say "STOP: typical worst ${tt:-none} ps at 1000 ps after the clock tree"; exit 2; }
while shell_route_busy || [ $(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) -lt 30 ]; do sleep 120; done
say "clock tree ok (typical worst $tt ps); global route"
mk 14400 $R/5_1_grt.odb; [ -f $R/5_1_grt.odb ] || { say "STOP: global route failed"; err; exit 1; }
while shell_route_busy || [ $(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) -lt 30 ]; do sleep 120; done
say "detailed route"
mk 43200 $R/5_route.odb; [ -f $R/5_route.odb ] || { say "STOP: detailed route failed"; err; exit 1; }
grep -E 'violations' $A/logs/asap7/AccumulatorSubsystem/base/5_2_route.log | tail -1 | tee -a $LOG
mk 10800 $R/6_final.odb; [ -f $R/6_final.odb ] || { say "STOP: finish failed"; err; exit 1; }
if [ -f $R/6_final.spef ]; then sta $R/6_final.odb $R/6_final.sdc spef:$R/6_final.spef accsub_hr_final | tee -a $LOG
else sta $R/6_final.odb $R/6_final.sdc placement accsub_hr_final | tee -a $LOG; fi
say "abstract and per-corner timing models"
mk 7200 generate_abstract; VT=SLVT bash $S/flow/common/write_corner_models.sh $R AccumulatorSubsystem >> $RUN 2>&1 && say "corner models written" || say "WARNING: corner models failed"
ls $R/AccumulatorSubsystem*.lib $R/AccumulatorSubsystem*.lef 2>/dev/null | tee -a $LOG
say "ACCSUB HR BUILD DONE"
