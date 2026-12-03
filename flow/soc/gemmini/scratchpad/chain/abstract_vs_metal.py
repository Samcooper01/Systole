#!/usr/bin/env python3
# 2026-10-30 11:30 AM: of the shell-vs-real-macro violations (drt::check_drc against the macro's abstract), which sit on
# REAL macro metal (its routed signal wires or power, from the macro's own routed DEF) and which only on abstract
# obstructions with no metal under them (the per-pin landing-zone blockages edge_blockage_all.tcl makes for the
# block's own route: Metal 5 over the side pins and Metal 6 over the bottom pins; the export clears only the Metal 6
# ones). A violation on a zone alone is not a conflict in the real layout.
# Usage: abstract_vs_metal.py <drc.rpt> <macro 6_final.def>
import re, sys, collections
RPT, MDEF = sys.argv[1:3]
MX0, MY0, B, G = 208.032, 1128.0, 0.03, 2.0
def cells(a, b, c, d): return [(gx, gy) for gx in range(int(a // G), int(c // G) + 1) for gy in range(int(b // G), int(d // G) + 1)]
viol = []
for ty, src, x0, y0, x1, y1, ly in re.findall(r'violation type: (.*?)\n\tsrcs: (.*?)\n\tbbox = \(([\d.]+), ([\d.]+)\) - \(([\d.]+), ([\d.]+)\) on Layer (\S+)', open(RPT).read()):
    if 'acc_subsystem' not in src: continue
    viol.append((ty, ly, float(x0) - MX0 - B, float(y0) - MY0 - B, float(x1) - MX0 + B, float(y1) - MY0 + B))
vidx = collections.defaultdict(list)
for i, v in enumerate(viol):
    for k in cells(*v[2:6]): vidx[(v[1],) + k].append(i)
hit = collections.defaultdict(set)
width = {'M1': .018, 'M2': .018, 'M3': .018, 'M4': .024, 'M5': .024, 'M6': .032, 'M7': .032}
units = 1000.0; vias = {}
def emit(kind, ly, a, b, c, d):
    if c - a > 60 or d - b > 60:   # long straps / rails: test against each violation directly through the grid rows
        pass
    for k in cells(a, b, c, d) if (c - a) * (d - b) < 4000 else []:
        for i in vidx.get((ly,) + k, ()):
            v = viol[i]
            if a < v[4] and c > v[2] and b < v[5] and d > v[3]: hit[i].add(kind)
long_shapes = []
with open(MDEF) as f:
    sec = None; pt = None
    for line in f:
        if line.startswith('UNITS DISTANCE'): units = float(line.split()[3]); continue
        if line.startswith('VIAS '): sec = 'VIAS'; continue
        if line.startswith('END VIAS'): sec = None; continue
        if sec == 'VIAS':
            m = re.match(r'\s*- (\S+)(.*)', line)
            if m: vias[m.group(1)] = [(r[0], *(float(x) / units for x in r[1:])) for r in re.findall(r'RECT (M\d) \( (-?\d+) (-?\d+) \) \( (-?\d+) (-?\d+) \)', m.group(2))]
            continue
        if line.startswith('SPECIALNETS '): sec = 'power'; continue
        if line.startswith('END SPECIALNETS'): sec = None; continue
        if line.startswith('NETS '): sec = 'signal'; continue
        if line.startswith('END NETS'): break
        if sec not in ('power', 'signal'): continue
        m = re.match(r'\s*(?:\+ (?:ROUTED|FIXED|COVER|SHIELD(?: \S+)?)|NEW) (M\d)(?: (\d+))?(.*)', line)
        if not m: continue
        ly, w, rest = m.group(1), m.group(2), m.group(3); pt = None
        w = float(w) / units if (sec == 'power' and w) else width.get(ly, .024)
        for tok in re.finditer(r'\( (\S+) (\S+)(?: \S+)? \)|(via\S+|VIA\S+)', rest):
            if tok.group(1) is not None:
                x = pt[0] if tok.group(1) == '*' else float(tok.group(1)) / units
                y = pt[1] if tok.group(2) == '*' else float(tok.group(2)) / units
                if pt is not None:
                    x0, x1 = sorted((pt[0], x)); y0, y1 = sorted((pt[1], y))
                    r = (x0 - w / 2, y0 - w / 2, x1 + w / 2, y1 + w / 2)
                    if (r[2] - r[0]) * (r[3] - r[1]) < 4000: emit(sec, ly, *r)
                    else: long_shapes.append((sec, ly, r))
                pt = (x, y)
            elif tok.group(3) and pt is not None:
                for vly, a, b, c, d in vias.get(tok.group(3), []): emit(sec, vly, pt[0] + a, pt[1] + b, pt[0] + c, pt[1] + d)
for sec, ly, r in long_shapes:
    for i, v in enumerate(viol):
        if v[1] == ly and r[0] < v[4] and r[2] > v[2] and r[1] < v[5] and r[3] > v[3]: hit[i].add(sec)
cnt = collections.Counter()
for i, v in enumerate(viol):
    h = hit.get(i, set())
    k = 'signal wire' if 'signal' in h else 'power' if 'power' in h else 'no routed metal (zone / cell obstruction)'
    cnt[(k, v[1])] += 1
tot = collections.Counter()
for (k, ly), n in cnt.items(): tot[k] += n
print('macro violations:', len(viol), dict(tot))
for k, n in sorted(cnt.items(), key=lambda x: -x[1])[:12]: print(n, k)
