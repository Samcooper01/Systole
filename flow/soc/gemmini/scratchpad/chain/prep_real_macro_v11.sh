#!/bin/bash
# 2026-10-29 (v11; copied from prep_real_macro.sh, 10-24): turn the routed AccumulatorSubsystem_v11 into the macro directory the shell reads (ACC_ABS):
#   1. tools/export_macro.sh: per-corner timing models (one session per corner, the FakeRAM banks' library as the
#      child), the detailed abstract with grown landing pads, carved and coarsened;
#   2. the abstract and the three models renamed from the build's port names (the 0027 pre-partition snapshot) to
#      the current partition's (tools/rename_lef_pins.py, tools/rename_lib_pins.py: by internal connection), with the
#      pin positions checked against the pin plan the build was made from (fake v6 renamed the same way);
#   3. the layout, the current netlist's boundary signature, and the budget file the wp chains check for.
# Usage: prep_real_macro.sh [skip-export]
set -o pipefail
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; T=$S/tools
A=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11; R=$A/results/asap7/AccumulatorSubsystem/base
OLD=$S/rtl/patches/0027-mvout-req-registered/pre_partition/AccumulatorSubsystem.v; NEW=$S/rtl/patches/0010-scratchpad-partition/AccumulatorSubsystem.v
N=${PREP_OUT:-$S/flow/_probe/accsub_real_v11}; LOG=$C/prep_real_macro_v11.log
say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
[ -f $R/6_final.odb ] && [ -f $R/6_final.gds ] || { say "STOP: the macro has no final layout"; exit 1; }
python3 $C/macro_same.py $OLD $NEW | grep -q 'MACRO SAME' || { say "STOP: the current macro netlist differs from the one built"; exit 1; }
if [ "${1:-}" != skip-export ]; then
  mkdir -p $A/sram_libs
  for c in ss tt ff; do ln -sf /home/sam/eda/srams_systole/mem_0_bank_ext/mem_0_bank_ext.lib $A/sram_libs/mem_0_bank_ext_$c.lib; done
  say "export (corner models, abstract, carve, coarsen)"
  bash $T/export_macro.sh $A $A/sram_libs/mem_0_bank_ext > $C/prep_real_macro_v11_export.log 2>&1 || { say "STOP: export failed"; tail -5 $C/prep_real_macro_v11_export.log | tee -a $LOG; exit 1; }
  grep -E 'exported|min period|FAILED' $C/prep_real_macro_v11_export.log | tail -4 | tee -a $LOG
fi
for f in AccumulatorSubsystem_coarse.lef AccumulatorSubsystem_ss.lib AccumulatorSubsystem_tt.lib AccumulatorSubsystem_ff.lib; do
  [ -s $R/$f ] || { say "STOP: export did not write $f"; exit 1; }; done
rm -rf $N; mkdir -p $N/map
cd $T
# reference: the fake v11 abstract the routed shell closed against (already in the shell's names)
V11=$S/flow/_probe/accsub_fake_v11pins/AccumulatorSubsystem_v11.lef
python3 rename_lef_pins.py $OLD $NEW $R/AccumulatorSubsystem_coarse.lef $N/AccumulatorSubsystem_coarse.lef $V11 | tee -a $LOG
[ ${PIPESTATUS[0]} -eq 0 ] || { say "STOP: the abstract's pins do not all map, or do not sit where the build's pin plan put them"; exit 1; }
# and every signal pin is the v11 shape: 0.024 um across its layer's direction, containing v11's outer rectangle
python3 - $N/AccumulatorSubsystem_coarse.lef $V11 <<'PYEOF' | tee -a $LOG
import re, sys
def pins(t):
    # every rectangle of every signal pin (v11e: pins also carry the shell's absorbed same-net shapes)
    d = {}
    for m in re.finditer(r'^\s*PIN\s+(\S+)(.*?)^\s*END\s+\1\s*$', t, re.S | re.M):
        if re.search(r'USE\s+(POWER|GROUND)', m.group(2)): continue
        rs, ly = [], None
        for line in m.group(2).split('\n'):
            lm = re.match(r'\s*LAYER\s+(\S+)', line)
            if lm: ly = lm.group(1)
            rm = re.match(r'\s*RECT\s+([-\d.]+)\s+([-\d.]+)\s+([-\d.]+)\s+([-\d.]+)', line)
            if rm and ly: rs.append((ly,) + tuple(round(float(v), 3) for v in rm.groups()))
        d[m.group(1)] = rs
    return d
a, b = pins(open(sys.argv[1]).read()), pins(open(sys.argv[2]).read())
# (v11c: pins may be extended inward along their track; each must CONTAIN the v11 rectangle, same layer and width)
def contains(x, y): return x[0] == y[0] and x[1] <= y[1] + 1e-3 and x[2] <= y[2] + 1e-3 and x[3] >= y[3] - 1e-3 and x[4] >= y[4] - 1e-3 and abs(min(x[3] - x[1], x[4] - x[2]) - min(y[3] - y[1], y[4] - y[2])) < 1e-3
# the v11 rectangle is v11's FIRST rectangle of the pin (its outer, 0.244 um one); the exported pin must have one
# rectangle containing it at the same width (the main pin; absorbed shell shapes may be wider)
b = {k: v[0] for k, v in b.items() if v}
miss = [k for k in b if k not in a]
main = {k: next((r for r in a[k] if contains(r, b[k])), None) for k in b if k in a}
diff = [k for k, r in main.items() if r is None]
wide = [k for k, r in main.items() if r is not None and min(r[3] - r[1], r[4] - r[2]) > 0.0245]
print('V11 SHAPES: %d pins, %d missing, %d not containing the v11 rectangle, %d wider than 0.024 um; e.g. %s'
      % (len(b), len(miss), len(diff), len(wide), [(k, a.get(k), b[k]) for k in (diff or miss)[:2]]))
sys.exit(1 if miss or wide or diff else 0)
PYEOF
[ ${PIPESTATUS[0]} -eq 0 ] || { say "STOP: the exported pins are not the v11 shapes"; exit 1; }
for c in ss tt ff; do
  python3 rename_lib_pins.py $OLD $NEW $R/AccumulatorSubsystem_$c.lib $N/AccumulatorSubsystem_$c.lib > $N/map/rename_$c.txt 2>&1
  grep -E 'ports renamed|without a lib pin' $N/map/rename_$c.txt | sed "s/^/$c: /" | tee -a $LOG
  grep -q 'new netlist pins without a lib pin: 0;' $N/map/rename_$c.txt || { say "STOP: the $c model lacks pins of the current netlist"; exit 1; }
done
ln -sf $R/6_final.gds $N/6_final.gds
cp $S/flow/_probe/accsub_fake_v11pins/macro_budget.sdc $N/macro_budget.sdc
python3 - $NEW $N/boundary_signature.txt <<'EOF'
import sys
from rename_lib_pins import port_to_internal
p, m = port_to_internal(sys.argv[1])
open(sys.argv[2], 'w').write(''.join('%s %s\n' % (k, ','.join(sorted(v))) for k, v in sorted(m.items())))
print('signature: %d ports' % len(m))
EOF
python3 check_boundary_signature.py $N/boundary_signature.txt $NEW | tee -a $LOG
say "REAL MACRO DIRECTORY READY: $N"
