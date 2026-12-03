#!/bin/bash
set -o pipefail
source /home/sam/miniforge3/etc/profile.d/conda.sh
conda activate /home/sam/chipyard/.conda-env
cd /home/sam/chipyard
source env.sh
cd sims/verilator
echo "verilator: $(which verilator)"
make CONFIG=SystoleFP8Config verilog
