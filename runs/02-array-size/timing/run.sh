#!/bin/bash
# Synthesize the compute processing element PE_256 to ASAP7 and run static timing
# to get area + Fmax (the systolic array's per-element area and clock period).
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
source /home/sam/miniforge3/etc/profile.d/conda.sh
export YOSYS_DATDIR=/home/sam/miniforge3/envs/eda/share/yosys

echo "=== 1) synthesize PE_256 -> netlist + area ==="
mamba run -n eda bash -c "YOSYS_DATDIR=$YOSYS_DATDIR yosys -s $HERE/synth_pe.ys" > "$HERE/synth_pe.log" 2>&1
grep -iE "Chip area|Number of cells" "$HERE/PE_256.rpt"

echo "=== 2) static timing -> Fmax ==="
mamba run -n eda sta -no_init -exit "$HERE/sta_pe.tcl" 2>/dev/null | grep -vE "^Warning" > "$HERE/sta_pe.log"
grep -A6 "SUMMARY" "$HERE/sta_pe.log"
