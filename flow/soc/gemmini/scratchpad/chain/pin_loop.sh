#!/bin/bash
# Macro pin derivation loop (Sam, 2026-10-19: "iterate on changing the pins until the top closes, then
# regenerate the macro under those conditions"). The parent here is the Scratchpad shell, the macro the
# AccumulatorSubsystem as a FAKE abstract (real size and timing model with patch 0016's registered
# request-ready, pins wherever the map says).
#   round 0  every pin at the macro's centre (no pin plan), wirelength-driven global placement only:
#            shows where the shell's logic wants to be
#   round r  pins from the previous round's derivation (tools/derive_macro_pins.py, damped by ALPHA
#            after round 1), timing-driven placement with port paths false-pathed (probe_regonly.sdc),
#            the slow-corner placement gate (chain/place_check.sh), the next derivation
# Stops: pins settled + gate passed (PASS: next = the fake shell through clock tree and route, then
# the macro rebuild to these pins); pins settled + gate failed (pins are not the problem: fences next);
# MAX_ROUNDS reached. Everything per round is kept in flow/_probe/pin_loop/r<N>/.
S=/home/sam/Geetus2.0/Systole; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; C=$S/flow/soc/gemmini/scratchpad/chain
T=$S/flow/_probe/Scratchpad_fake; F=$S/flow/_probe/accsub_fake_abs_v3; P10=$S/rtl/patches/0010-scratchpad-partition
R=$T/results/asap7/Scratchpad/base; W=$S/flow/_probe/pin_loop; LOG=$C/pin_loop.log
MAX_ROUNDS=${MAX_ROUNDS:-5}; ALPHA=${ALPHA:-0.5}; START=${START_ROUND:-0}
say(){ echo "$(date +%m-%d_%H:%M) $*" | tee -a $LOG; }
wait_mem(){ while [ $(awk '/MemAvailable/ {print int($2/1024)}' /proc/meminfo) -lt $1 ]; do sleep 120; done; }
run(){ env -i PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin HOME="$HOME" USER=sam TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash \
  bash -c "cd '$ORFS/flow' && source '$ORFS/env.sh' >/dev/null 2>&1 && timeout $1 make DESIGN_CONFIG='$T/config.mk' WORK_HOME='$T' PYTHON_EXE=/usr/bin/python3 NUM_CORES=8 $2" >> $T/run.log 2>&1; }
dump(){ env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 PLACED_ODB=$1 MACRO_INST=acc_subsystem OUT=$2 \
  bash -c "source '$ORFS/env.sh' >/dev/null 2>&1 && openroad -exit -no_init -no_splash $S/flow/common/dump_macro_pin_partners.tcl" > /dev/null 2>&1; }
mkdir -p $W
say "PIN LOOP START (rounds $START..$((MAX_ROUNDS)), alpha $ALPHA)"
for r in $(seq $START $MAX_ROUNDS); do
  D=$W/r$r; mkdir -p $D
  if [ $r -eq 0 ]; then
    awk '{l=$1" C"; if ($3=="hs") l=l" hs"; print l}' $S/flow/common/accsub_pin_edges.txt > $D/map_in.txt
  else
    cp $W/r$((r-1))/map_out.txt $D/map_in.txt
  fi
  python3 $S/tools/fake_abstract.py $F/AccumulatorSubsystem_coarse_1015.lef $F/AccumulatorSubsystem_coarse.lef 1.0 $P10/AccumulatorSubsystem_bb.v $D/map_in.txt > $D/fake.log 2>&1 || { say "STOP r$r: fake abstract failed"; tail -3 $D/fake.log | tee -a $LOG; exit 1; }
  cp $F/AccumulatorSubsystem_coarse.lef $D/
  if [ $r -eq 0 ]; then rm -rf $T/results $T/logs $T/reports $T/objects; else rm -f $R/2_* $R/3_*; fi
  : > $T/run.log; wait_mem 16000
  t0=$(date +%s)
  if [ $r -eq 0 ]; then
    run 10800 "GPL_TIMING_DRIVEN=0 $R/3_3_place_gp.odb"
    [ -f $R/3_3_place_gp.odb ] || { say "STOP r0: global placement failed"; grep -iE 'error' $T/run.log | tail -3 | tee -a $LOG; exit 1; }
    say "r0 (pins at the centre): global placement done in $((($(date +%s)-t0)/60)) min"
  else
    mode=timing-driven; run 14400 "GPL_TIMING_DRIVEN=1 place"
    if [ ! -f $R/3_place.odb ]; then
      say "r$r: timing-driven placement failed ($(grep -iE 'error|signal|Segmentation' $T/run.log | tail -1 | cut -c1-120)); retrying wirelength-driven"
      cp $T/run.log $D/run_timing_driven_failed.log; rm -f $R/3_*; : > $T/run.log; mode=wirelength-driven; run 14400 "GPL_TIMING_DRIVEN=0 place"
    fi
    [ -f $R/3_place.odb ] || { say "STOP r$r: placement failed"; grep -iE 'error' $T/run.log | tail -3 | tee -a $LOG; exit 1; }
    cells=$(grep -hoE 'Instance count:? *[0-9]+|instances *: *[0-9]+' $T/logs/asap7/Scratchpad/base/3_4_place_resized.log 2>/dev/null | tail -1)
    say "r$r: placement ($mode) done in $((($(date +%s)-t0)/60)) min ${cells:+($cells)}"
    D=$T bash $C/place_check.sh > $D/gate.log 2>&1; cp $C/place_check.log $D/place_check_full.log
    grep -E 'VERDICT|PLACE_R2R' $D/gate.log | head -4 | cut -c1-200 | tee -a $LOG
  fi
  cp $T/run.log $D/run.log
  dump $R/3_3_place_gp.odb $D/dump.txt
  [ -s $D/dump.txt ] || { say "STOP r$r: partner dump failed"; exit 1; }
  if [ $r -le 1 ]; then python3 $S/tools/derive_macro_pins.py $D/dump.txt $S/flow/common/accsub_pin_edges.txt $P10/AccumulatorSubsystem_bb.v $D/map_out.txt --netlist $P10/AccumulatorSubsystem.v $( [ $r -eq 1 ] && echo --prev $D/map_in.txt ) > $D/derive.log 2>&1
  else python3 $S/tools/derive_macro_pins.py $D/dump.txt $S/flow/common/accsub_pin_edges.txt $P10/AccumulatorSubsystem_bb.v $D/map_out.txt --netlist $P10/AccumulatorSubsystem.v --prev $D/map_in.txt --alpha $ALPHA > $D/derive.log 2>&1; fi
  [ -s $D/map_out.txt ] || { say "STOP r$r: derivation failed"; tail -3 $D/derive.log | tee -a $LOG; exit 1; }
  sed "s/^/r$r derive: /" $D/derive.log | tee -a $LOG
  [ $r -eq 0 ] && continue
  ch=$(grep -oE '[0-9]+ ports changed edge' $D/derive.log | awk '{print $1}'); mv=$(grep -oE 'mean [0-9.]+' $D/derive.log | awk '{print $2}')
  settled=0; awk -v c="${ch:-999}" -v m="${mv:-999}" 'BEGIN{exit !(c <= 10 && m <= 5.0)}' && settled=1
  passed=0; grep -q 'within limit' $D/gate.log && passed=1
  if [ $settled = 1 ] && [ $passed = 1 ]; then say "PIN LOOP PASS at r$r: pins settled, placement gate passed; pins in $D/map_in.txt"; exit 0; fi
  if [ $settled = 1 ]; then say "PIN LOOP STOP at r$r: pins settled but the gate fails; the pins are not the limit (fences next)"; exit 2; fi
done
say "PIN LOOP STOP: $MAX_ROUNDS rounds without settling"; exit 3
