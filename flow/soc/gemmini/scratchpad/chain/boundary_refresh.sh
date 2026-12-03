#!/bin/bash
# 2026-10-23 night: rebuild every name-dependent input of the accumulator macro boundary from the CURRENT partition.
# Yosys names the unnamed boundary nets n<k> by counting, so any change in the shell renumbers them (0025 -> 0026 moved
# 487 ports); the fake timing models, the pin plan, the budgets and the macro's pin constraints all go by name. This
# script maps them from the netlist they were built against (OLD) to the current one by each port's internal connection
# (tools/rename_lib_pins.py), regenerates what is derived from the netlist, and writes a signature file (port -> internal
# pins) that the shell and macro chains check before they use the result.
# Usage: boundary_refresh.sh <old AccumulatorSubsystem.v> <out fake dir> <macro build dir>
set -e
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; P10=$S/rtl/patches/0010-scratchpad-partition; BD=$C/budget
OLD=$1; OUT=$2; A=$3
F3=$S/flow/_probe/accsub_fake_abs_v3; N4=$S/flow/_probe/accsub_fake_abs_v4
mkdir -p $OUT/renamed $OUT/map
echo "BOUNDARY REFRESH: $OLD -> $P10/AccumulatorSubsystem.v into $OUT"
# 1. pin plan (spread: left and right 0.144 um, bottom 0.096) from the current netlist, and the abstract
SYSTOLE_PIN_PITCH_L=0.144 SYSTOLE_PIN_PITCH_R=0.144 python3 $C/pinmap_wp6.py $P10/AccumulatorSubsystem.v $P10/AccumulatorSubsystem_bb.v $OUT/map/map_in.txt | head -1
SYSTOLE_PIN_PITCH_L=0.144 SYSTOLE_PIN_PITCH_R=0.144 python3 $S/tools/fake_abstract.py $F3/AccumulatorSubsystem_coarse_1015.lef $OUT/AccumulatorSubsystem_coarse.lef 1.0 $P10/AccumulatorSubsystem_bb.v $OUT/map/map_in.txt | tail -1
ln -sf $F3/6_final.gds $OUT/6_final.gds
# 2. the converged shell measurement and the 0025-era libraries renamed to the current names
cd $S/tools
python3 - $OLD $P10/AccumulatorSubsystem.v $BD/acc_budget_ss_v4_conv.txt $OUT/measured.txt <<'EOF'
import sys, re
from rename_lib_pins import port_to_internal
oldv, newv, mi, mo = sys.argv[1:5]
op, om = port_to_internal(oldv); np_, nm = port_to_internal(newv)
inv = {}
for p, ks in nm.items():
    for k in ks: inv.setdefault(k, set()).add(p)
ren = {}
for p in om:
    c = set()
    for k in om[p]: c |= inv.get(k, set())
    if len(c) == 1: ren[p] = next(iter(c))
def rn(x):
    if x in ren: return ren[x]
    m = re.match(r'(.*)(\[\d+\])$', x)
    return ren[m.group(1)] + m.group(2) if m and m.group(1) in ren else None
n = d = 0
with open(mo, 'w') as fo:
    for l in open(mi):
        if l.startswith('#'): fo.write(l); continue
        f = l.split(); q = rn(f[0])
        if q is None: d += 1; continue
        f[0] = q; fo.write(' '.join(f) + '\n'); n += 1
print('measured rows renamed %d, dropped %d' % (n, d))
EOF
for c in ss tt ff; do python3 rename_lib_pins.py $OLD $P10/AccumulatorSubsystem.v $N4/renamed/AccumulatorSubsystem_$c.lib $OUT/renamed/AccumulatorSubsystem_$c.lib | tail -1 | sed "s/^/$c: /"; done
# 3. lists from the current netlist
python3 macro_regpins.py $P10/AccumulatorSubsystem.v $OUT/regpins.txt
python3 $S/rtl/patches/half_rate/hr_macro_pins.py $P10/AccumulatorSubsystem.v $OUT/hr_macro_data_pins.txt | tail -1
# 4. shell-facing budgets -> the fake's timing models; macro-side budgets (registered pins at the macro's promise)
python3 macro_budget.py --measured $OUT/measured.txt --regpins $OUT/regpins.txt --multicycle $OUT/hr_macro_data_pins.txt \
  --lib-ss $OUT/renamed/AccumulatorSubsystem_ss.lib --lib-tt $OUT/renamed/AccumulatorSubsystem_tt.lib --lib-ff $OUT/renamed/AccumulatorSubsystem_ff.lib --out-dir $OUT | head -2
mkdir -p $OUT/macro_side
python3 macro_budget.py --measured $OUT/measured.txt --regpins $OUT/regpins.txt --multicycle $OUT/hr_macro_data_pins.txt \
  --lib-ss $OUT/renamed/AccumulatorSubsystem_ss.lib --lib-tt $OUT/renamed/AccumulatorSubsystem_tt.lib --lib-ff $OUT/renamed/AccumulatorSubsystem_ff.lib --out-dir $OUT/macro_side --reg-out 350 --reg-base-only | head -2
# 5. arcs on the write-mask pins (none in the 10-06 model), copied from a write-data pin of the same class
python3 - $OUT $P10/AccumulatorSubsystem.v <<'EOF'
import sys, re, os
from rename_lib_pins import port_to_internal
from macro_budget import lib_pins
out, v = sys.argv[1:3]
ports, m = port_to_internal(v)
def ks(p): return m.get(p) or m.get(re.sub(r'\[\d+\]$', '', p)) or set()
for c in ('ss', 'tt', 'ff'):
    path = os.path.join(out, 'AccumulatorSubsystem_%s.lib' % c); t = open(path).read(); pins = lib_pins(t)
    noarc = [p for p, (s, e) in pins.items() if 'timing()' not in t[s:e] and any('io_write_bits_mask' in k for k in ks(p))]
    donor = next(p for p, (s, e) in pins.items() if 'timing()' in t[s:e] and any('acc_mems_0.io_write_bits_data' in k for k in ks(p)))
    ds, de = pins[donor]; blk = t[ds:de]; arcs = blk[blk.index('timing()') - 6:blk.rindex('}')]
    for p in sorted(noarc, key=lambda p: -pins[p][0]):
        s, e = pins[p]; b = t[s:e]; i = b.rindex('}'); t = t[:s] + b[:i].rstrip() + '\n' + arcs.rstrip() + '\n    }' + t[e:]
    open(path, 'w').write(t); print(c, 'mask pins given arcs:', len(noarc), 'donor', donor)
EOF
# 6. the macro's pin constraints and budget files
python3 lef_pins_to_place_pin.py $OUT/AccumulatorSubsystem_coarse.lef AccumulatorSubsystem $A/io_pins.tcl | tail -1
cp $OUT/macro_side/macro_budget.sdc $A/macro_budget.sdc; cp $OUT/macro_side/macro_budget.txt $A/macro_budget.txt
# 7. signature: port -> internal pins of the netlist all of this was built for
python3 - $P10/AccumulatorSubsystem.v $OUT/boundary_signature.txt <<'EOF'
import sys
from rename_lib_pins import port_to_internal
p, m = port_to_internal(sys.argv[1])
open(sys.argv[2], 'w').write(''.join('%s %s\n' % (k, ','.join(sorted(v))) for k, v in sorted(m.items())))
print('signature: %d ports' % len(m))
EOF
cp $OUT/boundary_signature.txt $A/boundary_signature.txt
echo "BOUNDARY REFRESH DONE"
