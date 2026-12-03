#!/bin/bash
# 2026-11-16 10:45 PM: patch 0032 revision 2 + the execute controller's all-operands rule: rebuild, then every full-chip test
B=/home/sam/Geetus2.0/Systole; F=$B/flow/fullchip; T=$F/tests; CFG=SystoleFP8SaturnMesh1L0TwoClockSpadRdConfig
say(){ echo "$(date '+%-I:%M %p') $*"; }
D=$B/rtl/fullchip/_prev/${CFG}_rev2d; [ -e $D ] && { say "STOP: $D exists"; exit 1; }
mv $B/rtl/fullchip/$CFG $D || exit 1
say "1. elaborating"; bash $F/elab.sh $CFG
grep -q "ELAB END $CFG rc=0" $F/elab_$CFG.log || { say "STOP: elaboration failed"; grep -iE "error" $F/elab_$CFG.log | head -20; exit 1; }
say "2. RTL"; bash $B/tools/build_fullchip_rtl.sh $CFG > $F/buildrtl_$CFG.log 2>&1
grep -q "BUILD DONE" $B/rtl/fullchip/$CFG/BUILD.log || { say "STOP: RTL build failed"; tail -5 $F/buildrtl_$CFG.log; exit 1; }
say "3. simulator"; CFG=$CFG bash $F/build_sim.sh
L=$F/build_sim_$CFG.log; grep -q "SIM BUILT FROM FULLCHIP FILES" $L && grep -q "SIM BUILD END rc=0" $L || { say "STOP: simulator build failed"; tail -5 $L; exit 1; }
say "4. tests (five in parallel, each under 1 GB)"
TESTS="rocket_check fullchip_matmul fullchip_memtest fullchip_replay fullchip_accprobe fullchip_accread"
for t in $TESTS; do CFG=$CFG OUTSUF=.spadrd3 bash $F/run_test.sh $T/$t.riscv 7200 & done; wait
for t in $TESTS; do echo "== $t"; grep -vE "Warning|UART" $T/$t.riscv.spadrd3.out | grep -vE "^\s*$" | tail -9 | cut -c1-200; done
echo "== replay hash vs stock"; diff <(grep -E "^R0 hash" $T/fullchip_replay.riscv.stock.out) <(grep -E "^R0 hash" $T/fullchip_replay.riscv.spadrd3.out) && echo REPLAY IDENTICAL TO STOCK
say "CHAIN DONE"
