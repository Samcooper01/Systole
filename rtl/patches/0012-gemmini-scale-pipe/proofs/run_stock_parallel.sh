#!/bin/bash
# the stock model's scale check, started alongside the staged model's run to save an hour
source /home/sam/miniforge3/etc/profile.d/conda.sh; cd /home/sam/chipyard-saturn && source env.sh >/dev/null 2>&1
timeout 7200 /home/sam/chipyard-saturn/sims/verilator/simulator-chipyard.harness-SystoleAccCheckStockConfig +permissive +dramsim +dramsim_ini_dir=/home/sam/chipyard-saturn/generators/testchipip/src/main/resources/dramsim2_ini +max-cycles=40000000 +permissive-off /home/sam/chipyard-saturn/generators/gemmini/software/gemmini-rocc-tests/build/bareMetalC/scale_check-baremetal </dev/null > /home/sam/Geetus2.0/Systole/rtl/patches/0012-gemmini-scale-pipe/out/scale_check.stock_parallel.out 2> /home/sam/Geetus2.0/Systole/rtl/patches/0012-gemmini-scale-pipe/out/scale_check.stock_parallel.err
echo "STOCK PARALLEL DONE rc=$? $(date)" >> /home/sam/Geetus2.0/Systole/rtl/patches/0012-gemmini-scale-pipe/out/scale_check.stock_parallel.out
