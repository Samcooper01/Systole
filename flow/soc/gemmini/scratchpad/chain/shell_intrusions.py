#!/usr/bin/env python3
# 2026-10-30 6:35 AM: every routed shell wire / via metal shape inside the accumulator macro's footprint, read from the
# frozen shell's DEF (wp35e 6_final.def; the threshold-voltage swaps moved no wire). The shell was routed against the
# fake v11 abstract, whose 3 um edge band carried the 0025 macro's obstructions; the shell routed through gaps there,
# and the real v11 macro's own metal lands in some of them (13,615 violations, chain/shell_realv11_drc.rpt). These
# shapes become keep-outs for the macro's own routing.
# Segments: the layer's default width, extended half a width at both ends (DEF default); vias: their metal rectangles
# (tech LEF vias and the DEF's own VIAS); RECT patches. Cut layers are skipped (a cut sits inside its metal).
# Usage: shell_intrusions.py <shell.def> <tech.lef> <out.txt> <macro abstract.lef> <keepouts.txt>
#   out: every shape, keepouts: the ones the macro's own routing must avoid (layer x0 y0 x1 y1 net, um, macro-local):
#   Metal 2..7 (the macro routes signals to Metal 7), minus shapes on a pin's layer that overlap a pin of their own net
#   (that is the shell's connection onto the pin, which the macro reaches from the inside)
import re, sys, collections

DEF, TECH, OUT, ABS, KEEP = sys.argv[1:6]
# macro footprint in the shell (um) and origin (orientation R0): chain/shell_intrusions.log
MX0, MY0, MX1, MY1 = 208.032, 1128.0, 897.265, 1817.233
tech = open(TECH).read()
width = {m.group(1): float(m.group(2)) for m in re.finditer(r'^LAYER (M\d)\s.*?^\s*WIDTH ([\d.]+)', tech, re.S | re.M)}
vias = {}
for m in re.finditer(r'^VIA (\S+).*?^END \1', tech, re.S | re.M):
    rects, ly = [], None
    for line in m.group(0).split('\n'):
        lm = re.match(r'\s*LAYER (\S+)', line)
        if lm: ly = lm.group(1)
        rm = re.match(r'\s*RECT ([-\d.]+) ([-\d.]+) ([-\d.]+) ([-\d.]+)', line)
        if rm and ly and ly.startswith('M'): rects.append((ly, *map(float, rm.groups())))
    vias[m.group(1)] = rects
units, out, n, depth, nets = 1000.0, open(OUT, 'w'), collections.Counter(), collections.defaultdict(float), set()
pinrects = collections.defaultdict(list)   # macro pin -> [(layer, x0, y0, x1, y1)] macro-local
for pm in re.finditer(r'^\s*PIN\s+(\S+)(.*?)^\s*END\s+\1\s*$', open(ABS).read(), re.S | re.M):
    ly = None
    for line in pm.group(2).split('\n'):
        lm = re.match(r'\s*LAYER (\S+)', line)
        if lm: ly = lm.group(1)
        rm = re.match(r'\s*RECT ([-\d.]+) ([-\d.]+) ([-\d.]+) ([-\d.]+)', line)
        if rm and ly: pinrects[pm.group(1)].append((ly, *map(float, rm.groups())))
keep, kn, conn = open(KEEP, 'w'), collections.Counter(), 0
netpins = collections.defaultdict(list)

def emit(ly, x0, y0, x1, y1, net):
    if x1 <= MX0 or x0 >= MX1 or y1 <= MY0 or y0 >= MY1: return
    d = min(x0 - MX0, MX1 - x1, y0 - MY0, MY1 - y1)
    n[ly] += 1; depth[ly] = max(depth[ly], d); nets.add(net)
    lx0, ly0, lx1, ly1 = x0 - MX0, y0 - MY0, x1 - MX0, y1 - MY0
    out.write('%s %.4f %.4f %.4f %.4f %s\n' % (ly, lx0, ly0, lx1, ly1, net))
    if ly not in ('M2', 'M3', 'M4', 'M5', 'M6', 'M7'): return
    for pin in netpins.get(net, ()):
        for ply, a, b, c, d in pinrects.get(pin, ()):
            if ply == ly and lx0 < c and lx1 > a and ly0 < d and ly1 > b:
                global conn; conn += 1; return
    kn[ly] += 1
    keep.write('%s %.4f %.4f %.4f %.4f %s\n' % (ly, lx0, ly0, lx1, ly1, net))

section, net, ly, pt = None, None, None, None
with open(DEF) as f:
    for line in f:
        if line.startswith('UNITS DISTANCE MICRONS'): units = float(line.split()[3]); continue
        if line.startswith('VIAS '): section = 'VIAS'; continue
        if line.startswith('END VIAS'): section = None; continue
        if section == 'VIAS':
            m = re.match(r'\s*- (\S+)(.*)', line)
            if m and 'RECT' in m.group(2):
                vias[m.group(1)] = [(r[0], *(float(v) / units for v in r[1:])) for r in
                                    re.findall(r'RECT (M\d) \( (-?\d+) (-?\d+) \) \( (-?\d+) (-?\d+) \)', m.group(2))]
            continue
        if line.startswith('NETS '): section = 'NETS'; continue
        if line.startswith('END NETS'): break
        if section != 'NETS': continue
        m = re.match(r'\s*- (\S+)', line)
        if m: net = m.group(1)
        for pin in re.findall(r'\( acc_subsystem (\S+) \)', line): netpins[net].append(pin.replace('\\', ''))
        if m: continue
        m = re.match(r'\s*(?:\+ ROUTED|NEW) (M\d)(.*)', line)
        if not m: continue
        ly, rest, pt = m.group(1), m.group(2), None
        w = width.get(ly, 0.024)
        for tok in re.finditer(r'\( (\S+) (\S+)(?: \S+)? \)|RECT \( (-?\d+) (-?\d+) (-?\d+) (-?\d+) \)|(VIA\S*|via\S+)', rest):
            if tok.group(1) is not None:
                x = pt[0] if tok.group(1) == '*' else float(tok.group(1)) / units
                y = pt[1] if tok.group(2) == '*' else float(tok.group(2)) / units
                if pt is not None:
                    x0, x1 = sorted((pt[0], x)); y0, y1 = sorted((pt[1], y))
                    emit(ly, x0 - w / 2, y0 - w / 2, x1 + w / 2, y1 + w / 2, net)
                pt = (x, y)
            elif tok.group(3) is not None and pt is not None:
                dx0, dy0, dx1, dy1 = (float(tok.group(i)) / units for i in range(3, 7))
                emit(ly, pt[0] + dx0, pt[1] + dy0, pt[0] + dx1, pt[1] + dy1, net)
            elif tok.group(7) and pt is not None:
                for vly, a, b, c, d in vias.get(tok.group(7), []):
                    emit(vly, pt[0] + a, pt[1] + b, pt[0] + c, pt[1] + d, net)
out.close(); keep.close()
for ly in sorted(n): print('INTR %s %d shapes, deepest %.3f um inside the macro edge' % (ly, n[ly], depth[ly]))
print('INTR %d nets with metal inside the footprint; %d shapes' % (len(nets), sum(n.values())))
print('KEEP %d shapes on a pin of their own net (connections, not kept out); keep-outs %s' % (conn, sorted(kn.items())))
