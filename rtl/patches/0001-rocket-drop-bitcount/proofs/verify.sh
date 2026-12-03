#!/bin/bash
# Re-prove the three claims behind patch 0001 against the RTL currently in the tree.
# Run after regenerating Rocket from Chisel and re-applying the patch: a patch that applies cleanly
# is not the same as a patch that still means the same thing.
#
#   1. the patched ALU equals the original everywhere except the removed unary default branch
#   2. the new trap term matches exactly CLZ, CTZ, CPOP, CLZW, CTZW, CPOPW
#   3. no other legal instruction (per the ORIGINAL decoder) can reach the removed branch
#
# The unpatched files are bundled in ../original/ and used by default. After regenerating Rocket,
# pass the freshly generated (unpatched) files instead, then apply the patch, then run this.
# Usage: verify.sh [original RocketALU.sv] [original Rocket.sv]
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); ROOT=$(cd "$HERE/../../../.." && pwd)
YOSYS=${YOSYS:-/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/tools/install/yosys/bin/yosys}
ALU_ORIG=${1:-$HERE/../original/RocketALU.sv}; ROCKET_ORIG=${2:-$HERE/../original/Rocket.sv}
W=$(mktemp -d); trap 'rm -rf $W' EXIT
sed 's/^module RocketALU(/module RocketALU_orig(/' "$ALU_ORIG"                       > $W/A_orig.sv
sed 's/^module RocketALU(/module RocketALU_new(/'  "$ROOT/rtl/soc/core/rocket/RocketALU.sv" > $W/A_new.sv
python3 "$HERE/extract_decoder_cone.py" "$ROCKET_ORIG" $W/dec_cone.v
fail=0
run(){ local name=$1; shift
  if (cd $W && timeout 3600 $YOSYS -p "$*" 2>&1 | grep -q "SAT proof finished - no model found: SUCCESS"); then
    echo "PASS  $name"; else echo "FAIL  $name"; fail=1; fi; }
run "ALU unchanged outside the removed branch" \
    "read_verilog -sv A_orig.sv A_new.sv $HERE/alu_miter.v; prep -top alu_miter2; flatten; opt_clean; sat -prove ok 1 -verify -timeout 3000"
run "trap term is exactly the six bit-count encodings" \
    "read_verilog -sv $HERE/trap_encoding_miter.v; prep -top dec_miter; sat -prove ok 1 -verify"
run "no other legal instruction reaches the removed branch" \
    "read_verilog -sv dec_cone.v; prep -top dec_cone; flatten; opt_clean; sat -prove ok 1 -verify"
exit $fail
