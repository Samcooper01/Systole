#!/bin/bash
# 2026-11-17: run the six fullchip_accstep scenarios on three simulators side by side (stock single-clock chip, the
# chip without the accumulator write mode, the patched chip). Each simulation stays under 1 GB.
F=/home/sam/Geetus2.0/Systole/flow/fullchip; T=$F/tests
for v in 1 2 3 4 5 6; do
  CFG=SystoleFP8SaturnMesh1L0Config OUTSUF=.stock bash $F/run_test.sh $T/fullchip_accstep$v.riscv 7200 &
  CFG=SystoleFP8SaturnMesh1L0TwoClockSpadRdConfig OUTSUF=.spadrd3 bash $F/run_test.sh $T/fullchip_accstep$v.riscv 7200 &
  CFG=SystoleFP8SaturnMesh1L0TwoClockSpadPortsConfig OUTSUF=.spadports bash $F/run_test.sh $T/fullchip_accstep$v.riscv 7200 &
done; wait
for v in 1 2 3 4 5 6; do for s in stock spadrd3 spadports; do
  o=$T/fullchip_accstep$v.riscv.$s.out
  echo "V=$v $s: $(grep -E '^ACCSTEP|pipeline stall|RUN END|ACCMODE CHECK' $o | tail -4 | cut -c1-230 | tr '\n' '|')"
done; done > $F/accstep_run.out
echo "ACCSTEP ALL DONE $(date '+%I:%M %p')" >> $F/accstep_run.out
