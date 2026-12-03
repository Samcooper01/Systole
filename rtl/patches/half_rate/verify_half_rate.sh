#!/bin/bash
# Check a half-rate loop unroller (made by half_rate.py) against its unpatched original.
#
#   1. structural: every register block in the unit's hierarchy is gated by the phase enable,
#      except the one phase / completion-accumulator block in the top (which must run every cycle)
#   2. the testbench can see bugs: three deliberate mutants must each FAIL the co-simulation
#   3. co-simulation: the ORIGINAL unit one step per clock against the HALF-RATE unit two clocks per
#      step, with junk on its off-phase clocks and each step's completion counts split across both
#      clocks; handshakes and command bits must match on every step
#
# Evidence by construction plus random co-simulation, not a formal equivalence proof.
# Usage: verify_half_rate.sh <top> <conv|matmul> <originals dir> <private modules, comma list>
#                            [seeds, default 8] [steps per seed, default 200000]
set -uo pipefail
TOP=$1; KIND=$2; ORIG=$(cd "$3" && pwd); PRIV=$4; SEEDS=${5:-8}; STEPS=${6:-200000}
HERE=$(cd "$(dirname "$0")" && pwd); RTL=$(cd "$HERE/../.." && pwd); LOOP=$RTL/soc/gemmini/loop; DMA=$RTL/soc/gemmini/dma
W=$(mktemp -d); trap 'rm -rf $W' EXIT
fail=0
MODS="$TOP ${PRIV//,/ }"; NAMES=$(echo $MODS | tr ' ' '|')
COPIES="$LOOP/Queue2_GemminiCmd_hr.sv $LOOP/ram_2x274_hr.sv"
PATCHED=$(for m in $MODS; do echo $LOOP/$m.sv; done)

# 1. structural
bad=$(for f in $PATCHED $COPIES; do grep -n 'always @(posedge' $f | grep -v -E 'if \((ce|hr_en)\)' | grep -v 'end // always' | sed "s|^|$(basename $f):|"; done)
if [ "$(echo "$bad" | grep -c .)" = 1 ] && echo "$bad" | grep -q "^$TOP.sv:"; then
  echo "PASS  every register block gated (1 intended ungated: the phase/accumulator block)"
else echo "FAIL  ungated register blocks:"; echo "$bad"; fail=1; fi

# the half-rate copy under renamed modules, so both versions share one simulation
mkdir -p $W/hr; for f in $PATCHED; do
  perl -pe "s/^module ($NAMES)\(/module \$1_hr(/; s/^(\s*)($NAMES)(\s+\w+\s*\()/\$1\$2_hr\$3/" $f > $W/hr/$(basename $f .sv)_hr.sv; done
cp $COPIES $W/hr/
python3 $HERE/gen_cosim_tb.py $ORIG/$TOP.sv $W/tb.v --top $TOP --kind $KIND >/dev/null
ORIGSET="$(for m in $MODS; do echo $ORIG/$m.sv; done) $DMA/Queue2_GemminiCmd.sv $DMA/ram_2x274.sv $LOOP/Arbiter5_RoCCCommand.sv"
# Both versions go through sv2v first: iverilog cannot elaborate some of CIRCT's SystemVerilog
# (LoopMatmulStC's assignment patterns), which is also why LoopMatmul's own build uses sv2v.
SV2V=${SV2V:-/home/sam/eda/sv2v-Linux/sv2v}
# Registers without reset start as X in simulation, and an X reaching a valid or a tally stalls the
# run (LoopMatmul does). The generated code's own init hooks start BOTH versions from the same
# all-zero state instead: one legal power-up state, identical for original and half rate.
INIT="-DRANDOMIZE_REG_INIT -DRANDOMIZE_MEM_INIT -DRANDOM=0"
sim(){ $SV2V $INIT $ORIGSET $W/$1/*.sv > $W/$1.v 2>$W/$1.err || { echo "COMPILE FAILED (sv2v): $(head -2 $W/$1.err)"; return; }
       iverilog -g2012 -o $W/$1.vvp $W/tb.v $W/$1.v 2>>$W/$1.err || { echo "COMPILE FAILED: $(grep -v -i warn $W/$1.err | head -2)"; return; }
       timeout 3000 vvp -n $W/$1.vvp +seed=$2 +steps=$3 2>&1 | grep -E 'COSIM|mismatch|differ|offered' | head -1; }

# 2. mutants
mutant(){ rm -rf $W/m; cp -r $W/hr $W/m; perl -i -pe "$2" $W/m/$3
  if cmp -s $W/hr/$3 $W/m/$3; then echo "FAIL  mutant '$1' did not apply"; fail=1; return; fi
  # caught means the simulation RAN and reported a mismatch; a compile failure proves nothing
  r=$(sim m 1 20000)
  if echo "$r" | grep -q -E '^step [0-9]+:|errors' && ! echo "$r" | grep -q ', 0 errors'; then echo "PASS  mutant '$1' caught"
  else echo "FAIL  mutant '$1' was NOT caught ($r)"; fail=1; fi; }
FIRST=$(for m in ${PRIV//,/ }; do grep -q 'if (ce) begin' $LOOP/$m.sv && { echo $m; break; }; done)
mutant "completion accumulator removed" 's/hr_ld_completed = hr_ld_acc \+ io_ld_completed;/hr_ld_completed = io_ld_completed;/' ${TOP}_hr.sv
mutant "output valid not gated"         's/assign io_out_valid = hr_phase & \(/assign io_out_valid = (/' ${TOP}_hr.sv
mutant "$FIRST left ungated"            's/always \@\(posedge clock\) if \(ce\) begin/always @(posedge clock) begin/' ${FIRST}_hr.sv
# patch 0006 (LoopConv): the per-slot registered dimensions must be exactly ONE half-rate cycle
# behind. A copy with one extra stage of lag must fail (the shuffled configuration order in the
# stimulus is what reaches that tight case).
if grep -q 'hr_slot0_' $W/hr/${TOP}_hr.sv; then
  rm -rf $W/m; cp -r $W/hr $W/m
  python3 - $W/m/${TOP}_hr.sv <<'PYLAG'
import re, sys
p = sys.argv[1]; s = open(p).read()
for reg, src in re.findall(r'^\s*(hr_slot\d_\w+) <= (hr_s\d_\w+);', s, re.M):
    w = re.search(rf'reg\s+(\[[^\]]+\])\s*{reg};', s).group(1)
    s = s.replace(f'{reg} <= {src};', f'{reg} <= lag_{reg};\n    lag_{reg} <= {src};')
    s = s.replace(f'{reg};', f'{reg};\n  reg  {w} lag_{reg};', 1)
open(p, 'w').write(s)
PYLAG
  hits=0; for s in 1 2 3 4; do r=$(sim m $s 20000); echo "$r" | grep -q -E '^step [0-9]+:|errors' && ! echo "$r" | grep -q ', 0 errors' && hits=$((hits+1)); done
  if [ $hits -gt 0 ]; then echo "PASS  mutant 'per-slot dimensions one cycle late' caught ($hits of 4 seeds)"
  else echo "FAIL  mutant 'per-slot dimensions one cycle late' was NOT caught"; fail=1; fi
fi

# 3. co-simulation
for s in $(seq 1 $SEEDS); do
  r=$(sim hr $s $STEPS); echo "      $r"
  echo "$r" | grep -q ', 0 errors' || fail=1
done
[ $fail = 0 ] && echo "PASS  co-simulation, $SEEDS seeds x $STEPS steps" || echo "FAIL"
exit $fail
