#!/bin/bash
# 2026-11-16: after the simulator build for the crossing-register tree, run the three full-chip tests side by side
F=/home/sam/Geetus2.0/Systole/flow/fullchip; T=$F/tests; L=$F/build_sim_SystoleFP8SaturnMesh1L0TwoClockConfig.log
while systemctl --user is-active -q systole-sim-xreg; do sleep 20; done
grep -q "SIM BUILT FROM FULLCHIP FILES" $L && grep -q "SIM BUILD END rc=0" $L || { echo "CHAIN STOP: simulator build failed"; exit 1; }
for t in rocket_check fullchip_matmul fullchip_memtest; do
  systemd-run --user --unit systole-xreg-$t -p MemoryMax=14G /usr/bin/env CFG=SystoleFP8SaturnMesh1L0TwoClockConfig OUTSUF=.xreg $F/run_test.sh $T/$t.riscv 7200
done
sleep 5
while systemctl --user is-active -q systole-xreg-rocket_check || systemctl --user is-active -q systole-xreg-fullchip_matmul || systemctl --user is-active -q systole-xreg-fullchip_memtest; do sleep 30; done
for t in rocket_check fullchip_matmul fullchip_memtest; do echo "== $t"; grep -vE "Warning|UART" $T/$t.riscv.xreg.out; done
