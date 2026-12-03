#!/bin/bash
# 2026-11-16: rebuild the patch 0032 revision 2 chip with the detailed replay trace, then run the replay stress test with +verbose
B=/home/sam/Geetus2.0/Systole; F=$B/flow/fullchip; T=$F/tests; CFG=SystoleFP8SaturnMesh1L0TwoClockSpadRdConfig
say(){ echo "$(date '+%-I:%M %p') $*"; }
D=$B/rtl/fullchip/_prev/${CFG}_rev2c; [ -e $D ] && { say "STOP: $D exists"; exit 1; }
mv $B/rtl/fullchip/$CFG $D || exit 1
say "1. elaborating"; bash $F/elab.sh $CFG
grep -q "ELAB END $CFG rc=0" $F/elab_$CFG.log || { say "STOP: elaboration failed"; grep -iE "error" $F/elab_$CFG.log | head -20; exit 1; }
say "2. RTL"; bash $B/tools/build_fullchip_rtl.sh $CFG > $F/buildrtl_$CFG.log 2>&1
grep -q "BUILD DONE" $B/rtl/fullchip/$CFG/BUILD.log || { say "STOP: RTL build failed"; tail -5 $F/buildrtl_$CFG.log; exit 1; }
say "3. simulator"; CFG=$CFG bash $F/build_sim.sh
L=$F/build_sim_$CFG.log; grep -q "SIM BUILT FROM FULLCHIP FILES" $L && grep -q "SIM BUILD END rc=0" $L || { say "STOP: simulator build failed"; tail -5 $L; exit 1; }
say "4. replay test with +verbose"; CFG=$CFG bash $F/run_verbose.sh $T/fullchip_replay.riscv $T/fullchip_replay.verbose4.txt "LateReadyReadPort|SYSTOLE|REPLAY|hash|Assertion|Error"
say "DEBUG CHAIN DONE"
