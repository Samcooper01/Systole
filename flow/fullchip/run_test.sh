#!/bin/bash
# 2026-11-15: run one program on the full-chip simulator (the same command line chipyard's run rule uses, with the
# program preloaded into simulated DRAM by +loadmem). Usage: run_test.sh <program.riscv> <seconds> ; output next to it
CFG=${CFG:-SystoleFP8SaturnMesh1L0Config}; CH=/home/sam/chipyard-saturn; P=$1; LIM=${2:-36000}
# OUTSUF (optional): suffix for the output files, so two configurations can run one program side by side
O=$P${OUTSUF:-}
source /home/sam/miniforge3/etc/profile.d/conda.sh; cd $CH && source env.sh >/dev/null 2>&1
echo "RUN START $(basename $P) $(date '+%m-%d %I:%M %p')" > $O.out
/usr/bin/time -v timeout $LIM $CH/sims/verilator/simulator-chipyard.harness-$CFG +permissive +dramsim \
  +dramsim_ini_dir=$CH/generators/testchipip/src/main/resources/dramsim2_ini +max-cycles=200000000 +loadmem=$P \
  +permissive-off $P </dev/null >> $O.out 2> $O.err
echo "RUN END rc=$? $(date '+%m-%d %I:%M %p')" >> $O.out
