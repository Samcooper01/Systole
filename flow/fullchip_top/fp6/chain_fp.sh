#!/bin/bash
# 2026-11-17: fp6 step 1: wait for the glue synthesis of the ports chip (unit systole-glue6), prepare the netlist, check
# that the 24 macro instances and their masters are the ones macro_place.tcl was generated for, floorplan with macros and
# power grid, bridge check. Each step gates the next. Output: chain_fp.log.
R=/home/sam/Geetus2.0/Systole/flow/fullchip_top; G=$R/glue_synth6; P=$R/fp6; RES=$P/results/asap7/ChipTop/base
say(){ echo "$(date '+%I:%M %p') $*" >> $P/chain_fp.log; }
say "FP6 CHAIN START: waiting for glue synthesis"
while systemctl --user is-active -q systole-glue6; do sleep 20; done
[ $G/results/asap7/ChipTop/base/1_2_yosys.v -nt $G/files.f ] || { say "STOP: no new glue netlist"; exit 1; }
grep -q "ORD-2013" $G/run.log || say "note: synthesis ended without the expected pad-cell error"
say "1. netlist prep"
( cd $P && bash prep_netlist.sh > $P/prep.out 2>&1; echo "PREP_EXIT $?" >> $P/prep.out )
grep -q "PREP_EXIT 0" $P/prep.out || { say "STOP: prep failed"; exit 1; }
head -1 $P/prep.out >> $P/chain_fp.log
say "2. macro instance check"
bad=0; while read m i; do grep -q -F "  $m \\$i  (" $P/ChipTop_glue.v || { say "missing: $m $i"; bad=1; }; done < $P/inst_master.txt
n=$(grep -c -E '^\s+(Rocket|FPU|DCache|Frontend|PTW|VectorBackend|VectorMemUnit|LoopConv|LoopMatmul|AlwaysOutTransposer|ReservationStation|DTLB_2|CLINT|TLDebugModuleInner|TLPLIC|DecoupledSerialPhy|Scratchpad|MeshInt128|cc_banks_0_ext|cc_dir_ext|mem_1_ext) ' $P/ChipTop_glue.v)
say "macro instances in the netlist: $n (expected 24)"
[ $bad = 0 ] && [ "$n" = 24 ] || { say "STOP: the macro instances differ from macro_place.tcl's"; exit 1; }
say "3. floorplan, macros, power grid"
$P/mk.sh fp $RES/2_4_floorplan_pdn.odb
tail -1 $P/status.log | grep -q "fp EXIT 0" || { say "STOP: floorplan failed"; exit 1; }
say "4. bridge check"
( cd $P && TCL=bridge_check.tcl LOG=bridge_check.log bash run_tt_sta.sh )
grep -E "^BRIDGES" $P/bridge_check.log >> $P/chain_fp.log
grep -q "failing 0" $P/bridge_check.log || { say "STOP: bridges"; exit 1; }
say "FP6 FLOORPLAN DONE"
