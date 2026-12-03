#!/bin/bash
# Re-run the standalone Gemmini synthesis with an unlimited stack: ABC segfaulted
# (code 139 / SIGSEGV) mapping the 93K-gate LoopConvExecute module - a stack overflow.
set -o pipefail
BL=/home/sam/Geetus2.0/Systole/runs/01-rocket-trim/00-default/synth/blocks
ulimit -s unlimited
source /home/sam/miniforge3/etc/profile.d/conda.sh
export YOSYS_DATDIR=/home/sam/miniforge3/envs/eda/share/yosys
START=$(date +%s)
echo "{\"block\":\"Gemmini\",\"status\":\"running\",\"start\":$START}" > "$BL/status/Gemmini.json"
mamba run -n eda bash -c "ulimit -s unlimited; YOSYS_DATDIR=$YOSYS_DATDIR yosys -s $BL/Gemmini.ys" > "$BL/Gemmini.rerun.log" 2>&1
RC=$?
END=$(date +%s)
if [ $RC -eq 0 ] && grep -qiE "Chip area" "$BL/Gemmini.rpt"; then
  AREA=$(grep -iE "Chip area" "$BL/Gemmini.rpt" | tail -1 | grep -oE "[0-9]+\.[0-9]+" | tail -1)
  CELLS=$(grep -iE "Number of cells:" "$BL/Gemmini.rpt" | tail -1 | grep -oE "[0-9]+" | tail -1)
  echo "{\"block\":\"Gemmini\",\"status\":\"done\",\"start\":$START,\"end\":$END,\"elapsed\":$((END-START)),\"area_um2\":\"$AREA\",\"cells\":\"$CELLS\"}" > "$BL/status/Gemmini.json"
  echo "GEMMINI SYNTH: DONE area=$AREA cells=$CELLS"
else
  echo "{\"block\":\"Gemmini\",\"status\":\"failed\",\"start\":$START,\"end\":$END,\"elapsed\":$((END-START))}" > "$BL/status/Gemmini.json"
  echo "GEMMINI SYNTH: FAILED rc=$RC"; tail -5 "$BL/Gemmini.rerun.log"
fi
