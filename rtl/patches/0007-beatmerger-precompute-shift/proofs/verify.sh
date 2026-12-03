#!/bin/bash
# Re-check patch 0007 (BeatMerger shift precompute) against the RTL in the tree.
#   1. formal: the precomputed shift registers equal the original expressions after the first
#      clock edge (Yosys temporal induction); a broken next-value must fail
#   2. co-simulation: original vs patched, same clock, random inputs, every output every cycle;
#      a mutant with the precompute one cycle stale must fail
# Usage: verify.sh [seeds, default 8] [cycles per seed, default 200000]
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); RTL=$(cd "$HERE/../../.." && pwd); NEW=$RTL/soc/gemmini/dma/BeatMerger.sv; ORIG=$HERE/../original/BeatMerger.sv
SEEDS=${1:-8}; STEPS=${2:-200000}; W=$(mktemp -d); trap 'rm -rf $W' EXIT; fail=0
Y=${YOSYS:-/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/tools/install/yosys/bin/yosys}
python3 $HERE/invariant.py $NEW $W/inv.v
# (Yosys output goes to a file first: grep -q closing the pipe early kills Yosys, and with pipefail
#  that reads as a failure even when the proof passed)
timeout 1800 $Y -p "read_verilog -sv -DSYNTHESIS $W/inv.v; prep -top BeatMergerInv; flatten; opt_clean; sat -tempinduct -seq 1 -prove inv 1 -maxsteps 8 -timeout 1700" > $W/pos.log 2>&1
if grep -q 'Induction step proven: SUCCESS' $W/pos.log; then
  echo "PASS  precomputed shifts == original expressions (induction)"; else echo "FAIL  invariant not proven"; fail=1; fi
sed "s/wire \[8:0\] bm0_br_next  = bm0_beat ? (/wire [8:0] bm0_br_next  = bm0_beat ? 9'h1 + (/" $W/inv.v > $W/neg.v
cmp -s $W/inv.v $W/neg.v && { echo "FAIL  negative mutation did not apply"; fail=1; }
timeout 1800 $Y -p "read_verilog -sv -DSYNTHESIS $W/neg.v; prep -top BeatMergerInv; flatten; opt_clean; sat -tempinduct -seq 1 -prove inv 1 -maxsteps 8 -timeout 1700" > $W/neg.log 2>&1
if grep -q 'FAIL' $W/neg.log; then
  echo "PASS  broken next-value fails the proof"; else echo "FAIL  proof did not reject a broken next-value"; fail=1; fi
python3 $HERE/gen_cosim_tb.py $ORIG $W/tb.v >/dev/null
sed 's/^module BeatMerger(/module BeatMerger_p(/' $NEW > $W/p.sv
sim(){ iverilog -g2012 -DRANDOMIZE_REG_INIT -DRANDOM=0 -o $W/$1.vvp $W/tb.v $ORIG $2 2>$W/$1.err || { echo "COMPILE FAILED: $(grep -v -i warn $W/$1.err | head -2)"; return; }
       timeout 3000 vvp -n $W/$1.vvp +seed=$3 +steps=$4 2>&1 | grep -E 'COSIM|differ|mismatch' | head -1; }
# mutant: use the stale (previous-cycle) values instead of the next values
sed -e 's/wire \[8:0\] bm\([01]\)_br_next  = .*;/wire [8:0] bm\1_br_next  = bytesRead;/' -e 's/wire \[5:0\] bm\([01]\)_rs_next  = .*;/wire [5:0] bm\1_rs_next  = req_bits_shift;/' $W/p.sv > $W/m.sv
cmp -s $W/p.sv $W/m.sv && { echo "FAIL  stale mutation did not apply"; fail=1; }
r=$(sim m $W/m.sv 1 20000); if echo "$r" | grep -q -E '^step|errors' && ! echo "$r" | grep -q ', 0 errors'; then echo "PASS  mutant 'precompute one cycle stale' caught"; else echo "FAIL  stale mutant not caught ($r)"; fail=1; fi
for s in $(seq 1 $SEEDS); do r=$(sim p $W/p.sv $s $STEPS); echo "      $r"; echo "$r" | grep -q ', 0 errors' || fail=1; done
[ $fail = 0 ] && echo "PASS  co-simulation, $SEEDS seeds x $STEPS cycles" || echo "FAIL"
exit $fail
