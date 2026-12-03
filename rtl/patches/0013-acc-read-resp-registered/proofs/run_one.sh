#!/bin/bash
# Run one check program on one check model, directly, with a long limit (a full scale check takes
# about 85 minutes of simulation: the words are printed through the simulated console).
#   run_one.sh <Config> <test> [seconds] ; output in ../out/<test>.<Config>.long.out
CFG=$1; T=$2; LIM=${3:-10800}; CH=${CHIPYARD:-/home/sam/chipyard-saturn}; O=$(cd "$(dirname "$0")/../out" && pwd)
source /home/sam/miniforge3/etc/profile.d/conda.sh; cd $CH && source env.sh >/dev/null 2>&1
timeout $LIM $CH/sims/verilator/simulator-chipyard.harness-$CFG +permissive +dramsim +dramsim_ini_dir=$CH/generators/testchipip/src/main/resources/dramsim2_ini +max-cycles=200000000 +permissive-off $CH/generators/gemmini/software/gemmini-rocc-tests/build/bareMetalC/$T-baremetal </dev/null > $O/$T.$CFG.long.out 2> $O/$T.$CFG.long.err
echo "RUN_ONE DONE rc=$? $(date)" >> $O/$T.$CFG.long.out
