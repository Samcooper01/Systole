#!/bin/bash
# 2026-11-16 (patch 0032 revision 2: go-back-N replay on the bank reads): elaborate, build the full-chip RTL (Register Transfer Level), build the simulator, run the
# three full-chip tests, for SystoleFP8SaturnMesh1L0TwoClockSpadRdConfig. Each step gates the next.
S=/home/sam/Geetus2.0/Systole; F=$S/flow/fullchip; T=$F/tests; CFG=SystoleFP8SaturnMesh1L0TwoClockSpadRdConfig
say(){ echo "$(date '+%-I:%M %p') $*"; }
say "1. elaborating"
bash $F/elab.sh $CFG
grep -q "ELAB END $CFG rc=0" $F/elab_$CFG.log || { say "CHAIN STOP: elaboration failed (see $F/elab_$CFG.log)"; grep -E "error|Error" $F/elab_$CFG.log | head -20; exit 1; }
say "2. building the full-chip RTL"
bash $S/tools/build_fullchip_rtl.sh $CFG > $F/buildrtl_$CFG.log 2>&1
grep -q "BUILD DONE" $S/rtl/fullchip/$CFG/BUILD.log || { say "CHAIN STOP: RTL build failed"; tail -5 $F/buildrtl_$CFG.log; exit 1; }
say "3. building the simulator"
CFG=$CFG bash $F/build_sim.sh
L=$F/build_sim_$CFG.log
grep -q "SIM BUILT FROM FULLCHIP FILES" $L && grep -q "SIM BUILD END rc=0" $L || { say "CHAIN STOP: simulator build failed"; tail -5 $L; exit 1; }
say "4. running the three tests"
for t in rocket_check fullchip_matmul fullchip_memtest fullchip_replay; do
  CFG=$CFG OUTSUF=.spadrd2 bash $F/run_test.sh $T/$t.riscv 7200 &
done
wait
for t in rocket_check fullchip_matmul fullchip_memtest fullchip_replay; do echo "== $t"; grep -vE "Warning|UART|LateReadyReadPort" $T/$t.riscv.spadrd2.out | tail -4; echo "rewinds: $(cat $T/$t.riscv.spadrd2.out $T/$t.riscv.spadrd2.err | grep -c LateReadyReadPort)"; cat $T/$t.riscv.spadrd2.out $T/$t.riscv.spadrd2.err | grep -iE "assert|fatal" | head -3; done
say "CHAIN DONE"
