#!/bin/bash
# Run one Gemmini test ELF on the already-built FP8 sim, bounded cycles, no verbose trace.
# Usage: runtest.sh <testname>  (e.g. mvin_mvout)
T="$1"; MAXC="${2:-3000000}"
SIM=/home/sam/chipyard/sims/verilator/simulator-chipyard.harness-SystoleFP8Config
INI=/home/sam/chipyard/generators/testchipip/src/main/resources/dramsim2_ini
ELF=/home/sam/chipyard/generators/gemmini/software/gemmini-rocc-tests/build/bareMetalC/${T}-baremetal
OUT=/home/sam/Geetus2.0/Systole/runs/03-fp8-verify/debug/${T}.out
$SIM +permissive +dramsim +dramsim_ini_dir=$INI +max-cycles=$MAXC +permissive-off $ELF </dev/null > $OUT 2>&1
RC=$?
echo "[$T] exit=$RC :: $(grep -aiE 'PASSED|FAILED|timeout|ERROR' $OUT | tail -1)"
