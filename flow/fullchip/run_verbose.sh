#!/bin/bash
# 2026-11-16: run one program with +verbose (RTL printf on), keeping only lines matching FILTER. Usage: run_verbose.sh <prog> <out> <filter>
CFG=${CFG:-SystoleFP8SaturnMesh1L0TwoClockSpadRdConfig}; CH=/home/sam/chipyard-saturn; P=$1; O=$2; FILT=$3
source /home/sam/miniforge3/etc/profile.d/conda.sh; cd $CH && source env.sh >/dev/null 2>&1
echo "RUN START $(date '+%-I:%M %p')" > $O
timeout 3600 $CH/sims/verilator/simulator-chipyard.harness-$CFG +permissive +dramsim \
  +dramsim_ini_dir=$CH/generators/testchipip/src/main/resources/dramsim2_ini +max-cycles=200000000 +loadmem=$P +verbose \
  +permissive-off $P </dev/null 2>&1 | grep -aE "$FILT" >> $O
echo "RUN END $(date '+%-I:%M %p')" >> $O
