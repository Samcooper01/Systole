#!/bin/bash
# Elaborate a config to hierarchical Verilog (firtool/CIRCT). Arg: config name.
set -o pipefail
CFG="${1:-SystoleSaturnTestConfig}"
source /home/sam/miniforge3/etc/profile.d/conda.sh
conda activate /home/sam/chipyard-saturn/.conda-env
cd /home/sam/chipyard-saturn && source env.sh
cd sims/verilator
make CONFIG="$CFG" verilog
echo "ELAB_EXIT=$? for $CFG"
