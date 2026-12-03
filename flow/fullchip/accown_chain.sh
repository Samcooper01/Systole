#!/bin/bash
# 2026-11-17: patch 0033, final form (execute owns the accumulator write port for good; a load into the accumulator
# is completed without running): elaborate, build the full-chip RTL and the simulator (with the simulation-only
# contract checker rtl/fullchip/src/SystoleAccModeChecker.sv), then the full-chip tests.
#   fullchip_accown  the new contract; also run on the stock single-clock simulator, whose step 1 to 3 lines are
#                    the reference (the stock chip runs the accumulator loads of step 4, so that line differs)
#   fullchip_accprobe kept as a known stall (step 3: execute reading an operand from the accumulator stalls on the
#                    stock two-clock chip too); its step 2 line is compared
# Launch inside a systemd unit. Never `make run-binary`.
B=/home/sam/Geetus2.0/Systole; F=$B/flow/fullchip; T=$F/tests; CFG=SystoleFP8SaturnMesh1L0TwoClockSpadPortsConfig; SUF=${SUF:-.accown}
STOCK=SystoleFP8SaturnMesh1L0Config
say(){ echo "$(date '+%-I:%M %p') $*"; }
if [ -e $B/rtl/fullchip/$CFG ]; then D=$B/rtl/fullchip/_prev/${CFG}_$(date +%m%d_%H%M); mv $B/rtl/fullchip/$CFG $D || exit 1; say "previous build moved to $D"; fi
[ "$SKIP_ELAB" = 1 ] && say "1. elaboration kept" || { say "1. elaborating"; bash $F/elab.sh $CFG; }
grep -q "ELAB END $CFG rc=0" $F/elab_$CFG.log || { say "STOP: elaboration failed"; grep -iE "error" $F/elab_$CFG.log | head -20 | cut -c1-240; exit 1; }
# the chip has no bank write port (ex_write_to_spad = false): the hardened Scratchpad's is tied to zero in the wrapper
# and its accumulator write valid is the constant 1, tied to one there (the elaboration removes that port)
say "2. RTL"; SPAD_TIE_LOW='^io_srams_write_\d+_' SPAD_TIE_HIGH='^io_acc_write_0_valid$' bash $B/tools/build_fullchip_rtl.sh $CFG > $F/buildrtl_$CFG.log 2>&1
grep -q "BUILD DONE" $B/rtl/fullchip/$CFG/BUILD.log || { say "STOP: RTL build failed"; tail -5 $F/buildrtl_$CFG.log | cut -c1-240; exit 1; }
SIMF=$B/rtl/fullchip/$CFG/fullchip_sim.f; cat $B/rtl/fullchip/$CFG/fullchip.f > $SIMF; echo $B/rtl/fullchip/src/SystoleAccModeChecker.sv >> $SIMF
say "3. simulator (fullchip_sim.f = fullchip.f + the contract checker)"; CFG=$CFG SIMF=$SIMF bash $F/build_sim.sh
L=$F/build_sim_$CFG.log; grep -q "SIM BUILT FROM FULLCHIP FILES" $L && grep -q "SIM BUILD END rc=0" $L || { say "STOP: simulator build failed"; grep -E "%Error" $L | head -8 | cut -c1-240; tail -5 $L | cut -c1-240; exit 1; }
say "4. tests (seven in parallel, each under 1 GB)"
TESTS="rocket_check fullchip_matmul fullchip_memtest fullchip_replay fullchip_accown fullchip_accprobe"
for t in $TESTS; do CFG=$CFG OUTSUF=$SUF bash $F/run_test.sh $T/$t.riscv 7200 & done
CFG=$STOCK OUTSUF=.stock bash $F/run_test.sh $T/fullchip_accown.riscv 7200 &
wait
for t in $TESTS; do echo "== $t"; grep -vE "Warning|UART" $T/$t.riscv$SUF.out | grep -vE "^\s*$" | tail -9 | cut -c1-200
  echo "   accumulator loads not run: $(grep -c 'SYSTOLE ACCLOAD NOT RUN' $T/$t.riscv$SUF.err)   violations: $(cat $T/$t.riscv$SUF.out $T/$t.riscv$SUF.err | grep -c 'ACCMODE VIOLATION')   assertions: $(cat $T/$t.riscv$SUF.out $T/$t.riscv$SUF.err | grep -c 'Assertion failed')"; done
echo "== accown on the stock single-clock chip"; grep -E "^STEP|^FULLCHIP|RUN END|pipeline stall" $T/fullchip_accown.riscv.stock.out | cut -c1-200
echo "== replay hash vs stock"; diff <(grep -E "^R0 hash" $T/fullchip_replay.riscv.stock.out) <(grep -E "^R0 hash" $T/fullchip_replay.riscv$SUF.out) && echo REPLAY IDENTICAL TO STOCK
echo "== accown steps 1 to 3 vs stock"; diff <(grep -E "^STEP [123]" $T/fullchip_accown.riscv.stock.out) <(grep -E "^STEP [123]" $T/fullchip_accown.riscv$SUF.out) && [ "$(grep -cE '^STEP [123]' $T/fullchip_accown.riscv$SUF.out)" = 3 ] && echo ACCOWN STEPS 1 TO 3 IDENTICAL TO STOCK
echo "== accprobe step 2 vs the earlier two-clock chip"; diff <(grep -E "^STEP 2" $T/fullchip_accprobe.riscv.spadrd3.out) <(grep -E "^STEP 2" $T/fullchip_accprobe.riscv$SUF.out) && echo ACCPROBE STEP 2 IDENTICAL
say "CHAIN DONE"
