#!/bin/bash
# 2026-10-23: converge the accumulator macro's budgets against the shell (wp17 clock-tree database, old pin names).
# Pass k: budgets from the measurement of pass k-1 (the "old met" arcs stay the original fake's), budgeted models
# written, the shell re-measured against them. Stops when no pin's budget moves by more than 5 ps.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; BD=$C/budget; F=$S/flow/_probe/accsub_fake_abs_v3
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; D=$S/flow/_probe/Scratchpad_fake
prev=$BD/acc_budget_ss.txt
for k in 1 2 3 4; do
  O=$BD/iter$k; mkdir -p $O
  python3 $S/tools/macro_budget.py --measured $prev --regpins $BD/regpins_pre.txt --multicycle $D/hr_macro_data_pins.txt \
    --lib-ss $F/AccumulatorSubsystem_ss.lib --lib-tt $F/AccumulatorSubsystem_tt.lib --lib-ff $F/AccumulatorSubsystem_ff.lib --out-dir $O | sed "s/^/iter$k: /"
  sed -e "s#$F/AccumulatorSubsystem_ss.lib#$O/AccumulatorSubsystem_ss.lib#" -e "s#$BD/acc_budget_ss.txt#$O/measured.txt#" $BD/budget_ss.tcl > $O/measure.tcl
  grep -q "$O/AccumulatorSubsystem_ss.lib" $O/measure.tcl || { echo "iter$k: lib substitution failed"; exit 1; }
  env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME bash -c "source $ORFS/env.sh >/dev/null 2>&1 && timeout 3000 openroad -exit -no_init -no_splash $O/measure.tcl" > $O/measure.log 2>&1
  [ -s $O/measured.txt ] || { echo "iter$k: no measurement"; exit 1; }
  awk '!/^#/ && $4!="NA" && $4+0<0 {n++; if($4+0<w) w=$4+0} END{printf "iter%d: shell pins with negative slack against the budgeted model: %d, worst %.0f ps\n", K, n, w}' K=$k $O/measured.txt
  if [ $k -gt 1 ]; then
    python3 - $BD/iter$((k-1))/macro_budget.txt $O/macro_budget.txt $k <<'PY'
import sys
a={l.split()[0]:float(l.split()[2]) for l in open(sys.argv[1]) if not l.startswith('#')}
b={l.split()[0]:float(l.split()[2]) for l in open(sys.argv[2]) if not l.startswith('#')}
d=sorted(((abs(b[p]-a[p]),p) for p in a if p in b), reverse=True)
print('iter%s: budget moved by more than 5 ps on %d pins (largest %.0f ps %s)' % (sys.argv[3], sum(1 for x,_ in d if x>5), d[0][0], d[0][1]))
open(sys.argv[2]+'.moved','w').write(str(sum(1 for x,_ in d if x>5)))
PY
    [ "$(cat $O/macro_budget.txt.moved)" = 0 ] && { echo "CONVERGED at iter$k"; break; }
  fi
  prev=$O/measured.txt
done
echo "ITERATE DONE"
