#!/bin/bash
# 2026-11-17: the accown test split into three shorter programs (fullchip_accown.c built with -DSTEPS=1, 6, 10), run side
# by side on the simulator already built by accown_chain.sh. The single program needs about 13 array computes (over four
# hours of simulation) and ran out of its two-hour limit on both chips (the stock chip had reached step 2, the ports chip
# step 1). a = step 1, b = steps 2 and 3, c = steps 2 and 4. a and b also run on the stock single-clock chip (reference
# lines); step 4 is checked on its own terms. Each simulation stays under 1 GB. Step lines are logged with their time.
B=/home/sam/Geetus2.0/Systole; F=$B/flow/fullchip; T=$F/tests; CFG=SystoleFP8SaturnMesh1L0TwoClockSpadPortsConfig; SUF=.accown
STOCK=SystoleFP8SaturnMesh1L0Config
say(){ echo "$(date '+%-I:%M %p') $*"; }
say "five simulations"
CFG=$CFG   OUTSUF=$SUF   bash $F/run_test.sh $T/fullchip_accown_a.riscv 18000 &
CFG=$STOCK OUTSUF=.stock bash $F/run_test.sh $T/fullchip_accown_a.riscv 18000 &
CFG=$CFG   OUTSUF=$SUF   bash $F/run_test.sh $T/fullchip_accown_b.riscv 12600 &
CFG=$STOCK OUTSUF=.stock bash $F/run_test.sh $T/fullchip_accown_b.riscv 12600 &
CFG=$CFG   OUTSUF=$SUF   bash $F/run_test.sh $T/fullchip_accown_c.riscv 12600 &
OUTS="$T/fullchip_accown_a.riscv$SUF.out $T/fullchip_accown_a.riscv.stock.out $T/fullchip_accown_b.riscv$SUF.out $T/fullchip_accown_b.riscv.stock.out $T/fullchip_accown_c.riscv$SUF.out"
declare -A seen
while [ -n "$(jobs -r)" ]; do
  sleep 20
  for o in $OUTS; do n=$(grep -cE "^STEP|^FULLCHIP|RUN END|Assertion" $o 2>/dev/null); n=${n:-0}
    if [ "${seen[$o]:-0}" != "$n" ]; then seen[$o]=$n; say "$(basename $o .out): $(grep -E '^STEP|^FULLCHIP|RUN END|Assertion' $o | tail -1 | cut -c1-150)"; fi; done
done
wait
for o in $OUTS; do echo "== $(basename $o .out)"; grep -E "^STEP|^FULLCHIP|RUN END|SYSTOLE ACCMODE|pipeline stall" $o | cut -c1-200
  e=${o%.out}.err; echo "   accumulator loads not run: $(grep -c 'SYSTOLE ACCLOAD NOT RUN' $e)   violations: $(cat $o $e | grep -c 'ACCMODE VIOLATION')   assertions: $(cat $o $e | grep -c 'Assertion failed')"; done
echo "== step 1 vs stock"; diff <(grep -E "^STEP 1" $T/fullchip_accown_a.riscv.stock.out) <(grep -E "^STEP 1" $T/fullchip_accown_a.riscv$SUF.out) && [ "$(grep -cE '^STEP 1' $T/fullchip_accown_a.riscv$SUF.out)" = 1 ] && echo ACCOWN STEP 1 IDENTICAL TO STOCK
echo "== steps 2 and 3 vs stock"; diff <(grep -E "^STEP [23]" $T/fullchip_accown_b.riscv.stock.out) <(grep -E "^STEP [23]" $T/fullchip_accown_b.riscv$SUF.out) && [ "$(grep -cE '^STEP [23]' $T/fullchip_accown_b.riscv$SUF.out)" = 2 ] && echo ACCOWN STEPS 2 AND 3 IDENTICAL TO STOCK
echo "== step 4 (ports chip)"; grep -E "^STEP 4" $T/fullchip_accown_c.riscv$SUF.out | cut -c1-200
say "SPLIT DONE"
