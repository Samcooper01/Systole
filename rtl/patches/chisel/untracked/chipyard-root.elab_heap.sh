#!/bin/bash
# Elaborate a config with a large heap. Args: <config> <heapG>
set -o pipefail
CFG="$1"; HEAP="${2:-46}"
source /home/sam/miniforge3/etc/profile.d/conda.sh
conda activate /home/sam/chipyard-saturn/.conda-env
cd /home/sam/chipyard-saturn && source env.sh
export JAVA_HEAP_SIZE="${HEAP}G"
cd sims/verilator
make CONFIG="$CFG" verilog
echo "ELAB_EXIT=$? for $CFG (heap ${HEAP}G)"
