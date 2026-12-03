#!/usr/bin/env python3
# 2026-10-31 6:30 PM: for each new (non-baseline, non-pin-tip) violation of the frozen shell against the macro's real
# metal: is the macro wire involved ending ON ITS OWN PIN? Then the real (merged) metal has no corner or line end there and
# the flag is an abstract artifact (the zero-widening abstract writes the macro's wire as a separate obstruction). A wire
# end that is not on its pin is a genuine conflict.
# Usage: own_pin_end_check.py <shell_vs_macro drc.rpt> <baseline drc.rpt> <macro abstract (shell names)> <macro 6_final.def>
import re, sys, collections
sys.path.insert(0, '/home/sam/Geetus2.0/Systole/tools')
from rename_lef_pins import rename_map
S = '/home/sam/Geetus2.0/Systole/rtl/patches/'
ren, _ = rename_map(S + '0027-mvout-req-registered/pre_partition/AccumulatorSubsystem.v', S + '0010-scratchpad-partition/AccumulatorSubsystem.v')
def to_shell(p):
    if p in ren: return ren[p]
    m = re.match(r'(.*)(\[\d+\])$', p)
    return ren[m.group(1)] + m.group(2) if m and m.group(1) in ren else p
def load(f): return re.findall(r'violation type: (.*?)\n\tsrcs: (.*?)\n\tbbox = \(([\d.]+), ([\d.]+)\) - \(([\d.]+), ([\d.]+)\) on Layer (\S+)', open(f).read())
f, b = load(sys.argv[1]), load(sys.argv[2]); bk = {(t, a, bb, c, d, l) for t, s, a, bb, c, d, l in b}
MX0, MY0 = 208.032, 1128.0
cand = [x for x in f if 'acc_subsystem' in x[1] and (x[0],) + x[2:] not in bk and not (x[0] == 'Lef58EolKeepOut' and min(abs(min(float(x[2]) - MX0, 689.233 - (float(x[4]) - MX0)) - dep) for dep in (0.8, 0.2)) < 0.05)]
t = open(sys.argv[3]).read(); pins = collections.defaultdict(list)
for pm in re.finditer(r'^\s*PIN\s+(\S+)(.*?)^\s*END\s+\1\s*$', t, re.S | re.M):
    ly = None
    for line in pm.group(2).split('\n'):
        lm = re.match(r'\s*LAYER\s+(\S+)', line)
        if lm: ly = lm.group(1)
        rm = re.match(r'\s*RECT\s+([-\d.]+)\s+([-\d.]+)\s+([-\d.]+)\s+([-\d.]+)', line)
        if rm and ly: pins[pm.group(1)].append((ly,) + tuple(map(float, rm.groups())))
W = {'M4': .024, 'M5': .024, 'M6': .032, 'M3': .018, 'M2': .018, 'M7': .032}
boxes = [(float(a) - MX0 - 0.06, float(bb) - MY0 - 0.06, float(c) - MX0 + 0.06, float(d) - MY0 + 0.06, ly) for t, s, a, bb, c, d, ly in cand]
hits = collections.defaultdict(list); units = 1000.0; sec = False; net = None
for line in open(sys.argv[4]):
    if line.startswith('NETS '): sec = True; continue
    if line.startswith('END NETS'): break
    if not sec: continue
    m = re.match(r'\s*- (\S+)', line)
    if m: net = m.group(1); continue
    m = re.match(r'\s*(?:\+ ROUTED|NEW) (M\d)(.*)', line)
    if not m: continue
    ly = m.group(1); pt = None; w = W.get(ly, .024)
    for tok in re.finditer(r'\( (\S+) (\S+)(?: \S+)? \)', m.group(2)):
        x = pt[0] if tok.group(1) == '*' else float(tok.group(1)) / units
        y = pt[1] if tok.group(2) == '*' else float(tok.group(2)) / units
        if pt:
            x0, x1 = sorted((pt[0], x)); y0, y1 = sorted((pt[1], y))
            for i, (a, bb, c, d, l) in enumerate(boxes):
                if l == ly and x0 - w / 2 < c and x1 + w / 2 > a and y0 - w / 2 < d and y1 + w / 2 > bb: hits[i].append((net, (pt, (x, y))))
        pt = (x, y)
def inpin(nb, ly, p):
    return any(L == ly and a - 1e-3 <= p[0] <= c + 1e-3 and bb - 1e-3 <= p[1] <= d + 1e-3 for L, a, bb, c, d in pins.get(to_shell(nb), ()))
genuine = art = 0
for i, (t, s, a, bb, c, d, ly) in enumerate(cand):
    v = []
    for nb, (p, q) in hits.get(i, []):
        ends = [e for e in (p, q) if boxes[i][0] <= e[0] <= boxes[i][2] and boxes[i][1] <= e[1] <= boxes[i][3]]
        v.append('own' if ends and all(inpin(nb, ly, e) for e in ends) else 'real')
    if v and all(x == 'own' for x in v): art += 1
    else:
        genuine += 1; print('OWNPIN GENUINE', t, ly, s[:80], round(float(a) - MX0, 3), round(float(bb) - MY0, 3))
print('OWNPIN %d new violations: %d the macro wire ending on its own pin (artifact), %d genuine' % (len(cand), art, genuine))
