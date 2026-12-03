#!/usr/bin/env python3
# 2026-10-31 12:40 AM: v3 (v11d) plan, from the v11c plan below. v11c's pins (to 3.2 um) met the shell head-on: e.g.
# n217[3] extended to 2.55 um and another net's shell wire starts on the same track at 2.581 (a 0.03 um line-end gap),
# plus long parallel runs deep in the band; ~3,600 Metal 4 shorts / spacing violations against the real abstract.
# v3: extend only to MAXD (0.8 um: past the shell's ring at 0.1-0.5 um), stop LONG um short of any other net's metal
# ahead of the tip, keep SP um sideways, bottom pins next to a Metal 5 power strap capped at 0.60 um (straps start at
# 1.057 um), and the keep-outs keep every shell shape except those overlapping the pin's own (extended) rectangle on
# its layer (the connection). Writes pin_ext_v3.txt (build name, edge, layer, depth) and shell_keepouts_v3.txt.
# 2026-10-30 11:40 AM: v11c plan. v11b (the macro routed with the frozen shell's metal inside its footprint as
# obstructions) stalled at 672 detailed-route violations: the shell's wiring for neighbouring pins runs 0.1 to 0.4 um
# inside the macro edge, in front of the inner ends of the macro's pins, so the macro could not reach some pins from
# the inside (~400 against a different shell net; ~280 against the same signal, harmless but anonymous).
# Two changes:
#   1. every macro signal pin is extended straight inward along its own track (same layer, same width) as far as the
#      track is clear of every OTHER shell net on that layer, with spacing on both sides, up to 3.2 um (the shell's
#      metal reaches at most 2.9 um inside); the macro then connects at the deep end, beyond the shell's wiring, and
#      the shell's connection still lands on the original part of the same pin (same net). The hook clips each
#      extension again at the macro's own power straps and SRAM banks. Pins with another net on their track within
#      0.6 um keep their length.
#   2. the keep-outs drop the shell's metal of the pin's own signal within 1 um of that pin (it merges with the
#      macro's metal of the same net in the real layout).
# Writes pin_ext.txt (build pin name, edge, extended depth um) and shell_keepouts_v2.txt (as shell_keepouts.txt).
# Usage: pin_ext_plan.py <shell_intrusions.txt> <shell_keepouts.txt> <shell.def> <v11 abstract.lef> <old.v> <new.v> <outdir>
import re, sys, collections
sys.path.insert(0, '/home/sam/Geetus2.0/Systole/tools')
from rename_lef_pins import rename_map
INTR, KEEP, SDEF, ABS, OLDV, NEWV, OUT = sys.argv[1:8]
import os
S, G = 689.233, 2.0
SP, MAXD, MIND, LONG = (float(os.environ.get(k, d)) for k, d in (('SP', '0.06'), ('MAXD', '0.8'), ('MIND', '0.4'), ('LONG', '0.15')))
ren, _ = rename_map(OLDV, NEWV)                     # build name -> shell name
inv = {v: k for k, v in ren.items()}
def to_build(p):
    if p in inv: return inv[p]
    m = re.match(r'(.*)(\[\d+\])$', p)
    return inv[m.group(1)] + m.group(2) if m and m.group(1) in inv else p
def index(path):
    g = collections.defaultdict(list)
    for l in open(path):
        ly, a, b, c, d, net = l.split(); r = (float(a), float(b), float(c), float(d), net)
        for gx in range(int(r[0] // G), int(r[2] // G) + 1):
            for gy in range(int(r[1] // G), int(r[3] // G) + 1): g[(ly, gx, gy)].append(r)
    return g
A = index(INTR)
pin2net = {}; sec = False; net = None
for line in open(SDEF):
    if line.startswith('NETS '): sec = True; continue
    if line.startswith('END NETS'): break
    if not sec: continue
    m = re.match(r'\s*- (\S+)', line)
    if m: net = m.group(1)
    for p in re.findall(r'\( acc_subsystem (\S+) \)', line): pin2net[p.replace('\\', '')] = net
def hits(ly, a, b, c, d, own):
    return [r for gx in range(int(a // G), int(c // G) + 1) for gy in range(int(b // G), int(d // G) + 1)
            for r in A.get((ly, gx, gy), ()) if r[4] != own and a < r[2] and c > r[0] and b < r[3] and d > r[1]]
# Metal 5 power straps (centre, width) along the bottom, read from the macro's DEF special nets if given (env STRAPS_DEF)
STRAPS = []
if os.environ.get('STRAPS_DEF'):
    for l in open(os.environ['STRAPS_DEF']):
        m = re.match(r'\s*(?:\+ ROUTED|NEW) M5 (\d+) \+ SHAPE STRIPE \( (\d+) (\d+) \) \( (?:\*|\d+) (\d+) \)', l)
        if m and int(m.group(3)) < 3000: STRAPS.append((int(m.group(2)) / 1000.0, int(m.group(1)) / 1000.0))
print('PINEXT straps read: %d' % len(STRAPS))
plan = open(OUT + '/pin_ext_v3.txt', 'w'); stats = collections.Counter(); near = collections.defaultdict(list)
for pm in re.finditer(r'^\s*PIN\s+(\S+)(.*?)^\s*END\s+\1\s*$', open(ABS).read(), re.S | re.M):
    if re.search(r'USE\s+(POWER|GROUND)', pm.group(2)): continue
    r = re.search(r'LAYER (\S+) ;\s*RECT ([-\d.]+) ([-\d.]+) ([-\d.]+) ([-\d.]+)', pm.group(2))
    ly, x0, y0, x1, y1 = r.group(1), *map(float, r.groups()[1:]); name = pm.group(1); own = pin2net.get(name)
    edge = 'bottom' if y0 < 0.5 else 'left' if x0 < 0.5 else 'right' if x1 > S - 0.5 else 'top'
    def box(dep):
        dep = dep + LONG   # room ahead of the tip
        return {'bottom': (x0 - SP, 0, x1 + SP, dep), 'left': (0, y0 - SP, dep, y1 + SP),
                'right': (S - dep, y0 - SP, S, y1 + SP), 'top': (x0 - SP, S - dep, x1 + SP, S)}[edge]
    # the deepest clear depth, in 0.05 um steps
    dep = 0.0; d = MIND
    while d <= MAXD + 1e-9 and not hits(ly, *box(d), own): dep = d; d += 0.05
    if edge == 'bottom' and any(abs(((x0 + x1) / 2) - sc) < sw / 2 + 0.2 for sc, sw in STRAPS): dep = min(dep, 0.60)
    if dep >= MIND:
        plan.write('%s %s %s %.3f\n' % (to_build(name), edge, ly, dep)); stats[(edge, 'extended')] += 1
    else: stats[(edge, 'kept (another net within %.1f um)' % MIND)] += 1
    if own:
        ext = {'bottom': (x0, 0, x1, max(dep, y1)), 'left': (0, y0, max(dep, x1), y1),
               'right': (min(S - dep, x0), y0, S, y1), 'top': (x0, min(S - dep, y0), x1, S)}[edge]
        near[own].append((ly,) + ext)
plan.close()
for k, n in sorted(stats.items()): print('PINEXT', n, k)
# keep-outs v3: every shell shape on Metal 2..7 inside the footprint (KEEP = shell_intrusions.txt), except the ones on a
# pin's layer that overlap that pin's own (extended) rectangle and belong to its net
kept = dropped = 0
with open(OUT + '/shell_keepouts_v3.txt', 'w') as o:
    for l in open(KEEP):
        ly, a, b, c, d, net = l.split(); a, b, c, d = map(float, (a, b, c, d))
        if ly not in ('M2', 'M3', 'M4', 'M5', 'M6', 'M7'): continue
        if any(ply == ly and a < px1 and c > px0 and b < py1 and d > py0 for ply, px0, py0, px1, py1 in near.get(net, ())):
            dropped += 1; continue
        o.write(l); kept += 1
print('KEEPOUTS v3: %d kept, %d dropped (connections onto the pin of their own net)' % (kept, dropped))
