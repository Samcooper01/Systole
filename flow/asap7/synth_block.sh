#!/bin/bash
# Synthesize ONE block (top module) to ASAP7 and write its area report + a status
# JSON, so blocks can be run in parallel and watched as each one closes.
# Usage: synth_block.sh <TOP_MODULE> <OUTDIR>
set -uo pipefail
BLOCK="$1"
OUT="$2"
# 3rd arg: flatten? "1" = flatten (best area, small blocks), "0" = keep hierarchy
# (required for big blocks with the 256-tile mesh, so identical tiles map once and
# the flatten-time SAT sharing pass does not blow up). Default flatten.
FLATTEN="${3:-1}"
FLAT=""; [ "$FLATTEN" = "1" ] && FLAT="-flatten"
LIB=/home/sam/eda/asap7-libs/asap7sc7p5t_RVT_TT.lib
GEN=/home/sam/chipyard/sims/verilator/generated-src/chipyard.harness.TestHarness.SystoleConfig/gen-collateral
export YOSYS_DATDIR=/home/sam/miniforge3/envs/eda/share/yosys
source /home/sam/miniforge3/etc/profile.d/conda.sh

mkdir -p "$OUT/status"
STATUS="$OUT/status/$BLOCK.json"
START=$(date +%s)
echo "{\"block\":\"$BLOCK\",\"status\":\"running\",\"start\":$START}" > "$STATUS"

YS="$OUT/$BLOCK.ys"
cat > "$YS" <<EOF
read_liberty -lib $LIB
read_verilog -DSYNTHESIS $GEN/plusarg_reader.v $GEN/EICG_wrapper.v
read_verilog /home/sam/eda/build/sram_blackboxes.v
read_verilog /home/sam/eda/build/SystoleConfig.v
hierarchy -top $BLOCK
synth -top $BLOCK $FLAT
dfflibmap -liberty $LIB
abc -liberty $LIB
setundef -zero
clean -purge
tee -o $OUT/$BLOCK.rpt stat -liberty $LIB
EOF

mamba run -n eda bash -c "YOSYS_DATDIR=$YOSYS_DATDIR yosys -s $YS" > "$OUT/$BLOCK.log" 2>&1
RC=$?
END=$(date +%s)

if [ $RC -eq 0 ] && [ -f "$OUT/$BLOCK.rpt" ]; then
  AREA=$(grep -iE "Chip area" "$OUT/$BLOCK.rpt" | tail -1 | grep -oE "[0-9]+\.[0-9]+|[0-9]+" | tail -1)
  CELLS=$(grep -iE "Number of cells:" "$OUT/$BLOCK.rpt" | tail -1 | grep -oE "[0-9]+" | tail -1)
  echo "{\"block\":\"$BLOCK\",\"status\":\"done\",\"start\":$START,\"end\":$END,\"elapsed\":$((END-START)),\"area_um2\":\"${AREA:-?}\",\"cells\":\"${CELLS:-?}\"}" > "$STATUS"
else
  echo "{\"block\":\"$BLOCK\",\"status\":\"failed\",\"start\":$START,\"end\":$END,\"elapsed\":$((END-START))}" > "$STATUS"
fi
