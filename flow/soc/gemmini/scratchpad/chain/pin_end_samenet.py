#!/usr/bin/env python3
# 2026-10-30 6:50 AM: are the shell-vs-real-macro violations at the macro's pin ends (1,222 not under a keep-out: the
# shell's connection wire ends a few nm past the pin's inner end, where the abstract shows macro metal as an anonymous
# obstruction) against the SAME net (the macro's own wire arriving at that pin: merges in the real layout, an abstract
# artifact) or a different macro net (a real conflict)? Reads the real macro's routed DEF (macro-local coordinates)
# for the metal at each violation, and maps the shell net -> macro pin (shell names) -> build pin name -> macro net.
# Usage: pin_end_samenet.py <drc.rpt> <keepouts.txt> <shell.def> <macro.def> <old.v> <new.v>
import re, sys, collections
sys.path.insert(0, '/home/sam/Geetus2.0/Systole/tools')
from rename_lef_pins import rename_map
RPT, KEEP, SDEF, MDEF, OLDV, NEWV = sys.argv[1:7]
MX0, MY0, B = 208.032, 1128.0, 0.03
G = 2.0
def cells(a, b, c, d): return [(gx, gy) for gx in range(int(a // G), int(c // G) + 1) for gy in range(int(b // G), int(d // G) + 1)]
keep = collections.defaultdict(list)
for l in open(KEEP):
    ly, a, b, c, d, net = l.split(); r = tuple(map(float, (a, b, c, d)))
    for k in cells(*r): keep[(ly,) + k].append(r)
viol = []; covered = 0
for ty, src, x0, y0, x1, y1, ly in re.findall(r'violation type: (.*?)\n\tsrcs: (.*?)\n\tbbox = \(([\d.]+), ([\d.]+)\) - \(([\d.]+), ([\d.]+)\) on Layer (\S+)', open(RPT).read()):
    if 'acc_subsystem' not in src: continue
    a, b, c, d = float(x0) - MX0 - B, float(y0) - MY0 - B, float(x1) - MX0 + B, float(y1) - MY0 + B
    if any(a < r[2] and c > r[0] and b < r[3] and d > r[1] for k in cells(a, b, c, d) for r in keep.get((ly,) + k, ())): covered += 1; continue
    snet = re.search(r'net:(\S+)', src); viol.append((ty, ly, a, b, c, d, snet.group(1) if snet else None))
print('macro violations on a shell keep-out shape: %d; pin-end violations to classify: %d' % (covered, len(viol)))
vidx = collections.defaultdict(list)
for i, v in enumerate(viol):
    for k in cells(*v[2:6]): vidx[(v[1],) + k].append(i)
# shell net -> macro pins (shell names)
spins = collections.defaultdict(list); want = {v[6] for v in viol}; net = None
with open(SDEF) as f:
    sec = False
    for line in f:
        if line.startswith('NETS '): sec = True; continue
        if line.startswith('END NETS'): break
        if not sec: continue
        m = re.match(r'\s*- (\S+)', line)
        if m: net = m.group(1)
        if net in want:
            for p in re.findall(r'\( acc_subsystem (\S+) \)', line): spins[net].append(p.replace('\\', ''))
ren, _ = rename_map(OLDV, NEWV)       # build name -> shell name (ports; bits follow their bus)
inv = {v: k for k, v in ren.items()}
def to_build(p):
    if p in inv: return inv[p]
    m = re.match(r'(.*)(\[\d+\])$', p)
    return inv[m.group(1)] + m.group(2) if m and m.group(1) in inv else p
# macro DEF: pin -> net, and the nets with metal at each violation
units = 1000.0; pinnet = {}; found = collections.defaultdict(set); width = {'M2': .018, 'M3': .018, 'M4': .024, 'M5': .024, 'M6': .032, 'M7': .032}
with open(MDEF) as f:
    sec = None; net = None; pt = None
    for line in f:
        if line.startswith('UNITS DISTANCE'): units = float(line.split()[3]); continue
        if line.startswith('PINS '): sec = 'PINS'; continue
        if line.startswith('END PINS'): sec = None; continue
        if sec == 'PINS':
            m = re.match(r'\s*- (\S+) \+ NET (\S+)', line)
            if m: pinnet[m.group(1).replace('\\', '')] = m.group(2)
            continue
        if line.startswith('NETS '): sec = 'NETS'; continue
        if line.startswith('END NETS'): break
        if sec != 'NETS': continue
        m = re.match(r'\s*- (\S+)', line)
        if m: net = m.group(1); continue
        m = re.match(r'\s*(?:\+ ROUTED|NEW) (M\d)(.*)', line)
        if not m: continue
        ly, rest, pt = m.group(1), m.group(2), None; w = width.get(ly, .024)
        for tok in re.finditer(r'\( (\S+) (\S+)(?: \S+)? \)', rest):
            x = pt[0] if tok.group(1) == '*' else float(tok.group(1)) / units
            y = pt[1] if tok.group(2) == '*' else float(tok.group(2)) / units
            if pt is not None:
                x0, x1 = sorted((pt[0], x)); y0, y1 = sorted((pt[1], y))
                a, b, c, d = x0 - w / 2, y0 - w / 2, x1 + w / 2, y1 + w / 2
                if c - a < 60 and d - b < 60:
                    for k in cells(a, b, c, d):
                        for i in vidx.get((ly,) + k, ()):
                            v = viol[i]
                            if a < v[4] and c > v[2] and b < v[5] and d > v[3]: found[i].add(net)
            pt = (x, y)
cnt = collections.Counter(); ex = []
for i, v in enumerate(viol):
    own = {pinnet.get(to_build(p)) for p in spins.get(v[6], ())}
    nets = found.get(i, set())
    if not nets: k = 'no macro wire there (cell / power / via metal)'
    elif nets <= own: k = 'same net only (abstract artifact)'
    else: k = 'a different macro net (real)'
    cnt[(v[0], v[1], k)] += 1
    if k.startswith('a different') and len(ex) < 3: ex.append((v, sorted(nets), sorted(own)))
for k, n in cnt.most_common(): print(n, k)
for e in ex: print('example', e)
