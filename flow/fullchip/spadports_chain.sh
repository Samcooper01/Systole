#!/bin/bash
# 2026-11-17: patch 0033 (the accumulator write port as a mode; registered valid on the accumulator read request queue):
# elaborate, build the full-chip RTL and the simulator (with the simulation-only mode checker), then the full-chip tests.
# fullchip_accread is left out: it uses accumulator row 511 (reserved by this patch) and stalls on the stock chip too.
# fullchip_accprobe is kept as a known stall (step 3, stock chip too): it drives the accumulator read request queue.
B=/home/sam/Geetus2.0/Systole; F=$B/flow/fullchip; T=$F/tests; CFG=SystoleFP8SaturnMesh1L0TwoClockSpadPortsConfig; SUF=${SUF:-.spadports}
say(){ echo "$(date '+%-I:%M %p') $*"; }
if [ -e $B/rtl/fullchip/$CFG ]; then D=$B/rtl/fullchip/_prev/${CFG}_$(date +%m%d_%H%M); mv $B/rtl/fullchip/$CFG $D || exit 1; say "previous build moved to $D"; fi
[ "$SKIP_ELAB" = 1 ] && say "1. elaboration kept" || { say "1. elaborating"; bash $F/elab.sh $CFG; }
grep -q "ELAB END $CFG rc=0" $F/elab_$CFG.log || { say "STOP: elaboration failed"; grep -iE "error" $F/elab_$CFG.log | head -20; exit 1; }
# the chip has no bank write port (ex_write_to_spad = false): the hardened Scratchpad's is tied to zero in the wrapper
say "2. RTL"; SPAD_TIE_LOW='^io_srams_write_\d+_' bash $B/tools/build_fullchip_rtl.sh $CFG > $F/buildrtl_$CFG.log 2>&1
grep -q "BUILD DONE" $B/rtl/fullchip/$CFG/BUILD.log || { say "STOP: RTL build failed"; tail -5 $F/buildrtl_$CFG.log; exit 1; }
SIMF=$B/rtl/fullchip/$CFG/fullchip_sim.f; cat $B/rtl/fullchip/$CFG/fullchip.f > $SIMF; echo $B/rtl/fullchip/src/SystoleAccModeChecker.sv >> $SIMF
say "3. simulator (fullchip_sim.f = fullchip.f + the mode checker)"; CFG=$CFG SIMF=$SIMF bash $F/build_sim.sh
L=$F/build_sim_$CFG.log; grep -q "SIM BUILT FROM FULLCHIP FILES" $L && grep -q "SIM BUILD END rc=0" $L || { say "STOP: simulator build failed"; grep -E "%Error" $L | head -8 | cut -c1-240; tail -5 $L | cut -c1-240; exit 1; }
say "4. tests (six in parallel, each under 1 GB)"
TESTS="rocket_check fullchip_matmul fullchip_memtest fullchip_replay fullchip_accmode fullchip_accprobe"
for t in $TESTS; do CFG=$CFG OUTSUF=$SUF bash $F/run_test.sh $T/$t.riscv 7200 & done; wait
for t in $TESTS; do echo "== $t"; grep -vE "Warning|UART" $T/$t.riscv$SUF.out | grep -vE "^\s*$" | tail -9 | cut -c1-200
  echo "   mode changes printed: $(grep -c 'SYSTOLE ACCMODE cyc' $T/$t.riscv$SUF.err)   violations: $(cat $T/$t.riscv$SUF.out $T/$t.riscv$SUF.err | grep -c 'ACCMODE VIOLATION')   assertions: $(cat $T/$t.riscv$SUF.out $T/$t.riscv$SUF.err | grep -c 'Assertion failed')"; done
echo "== replay hash vs stock"; diff <(grep -E "^R0 hash" $T/fullchip_replay.riscv.stock.out) <(grep -E "^R0 hash" $T/fullchip_replay.riscv$SUF.out) && echo REPLAY IDENTICAL TO STOCK
echo "== accmode vs the chip without the mode"; diff <(grep -E "^STEP 1|^M0 hash" $T/fullchip_accmode.riscv.spadrd3.out) <(grep -E "^STEP 1|^M0 hash" $T/fullchip_accmode.riscv$SUF.out) && echo ACCMODE IDENTICAL TO THE REFERENCE
echo "== accprobe step 2 vs the chip without the mode"; diff <(grep -E "^STEP 2" $T/fullchip_accprobe.riscv.spadrd3.out) <(grep -E "^STEP 2" $T/fullchip_accprobe.riscv$SUF.out) && echo ACCPROBE STEP 2 IDENTICAL
say "CHAIN DONE"
