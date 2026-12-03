#!/bin/bash
cd /home/sam/chipyard-saturn
stdbuf -oL sims/verilator/simulator-chipyard.harness-SystoleFP8SaturnConfig +permissive +dramsim +dramsim_ini_dir=generators/testchipip/src/main/resources/dramsim2_ini +max-cycles=10000000 +permissive-off generators/gemmini/software/gemmini-rocc-tests/build/bareMetalC/matmul_os-baremetal </dev/null > /home/sam/Geetus2.0/Systole/runs/05-saturn-flagship-synth/matmul_os.out 2>&1
echo "SIMRUN_EXIT=$?" >> /home/sam/Geetus2.0/Systole/runs/05-saturn-flagship-synth/matmul_os.out
