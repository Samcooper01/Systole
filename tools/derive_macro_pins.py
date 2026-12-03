#!/usr/bin/env python3
"""Derive a macro's pin positions from where its partner logic landed in the parent's placement
(2026-10-19). The parent is placed against a fake abstract of the macro; flow/common/
dump_macro_pin_partners.tcl writes, for every macro pin, the centroid of the parent cells on its net.

Each pin wants to sit on the point of the macro's boundary nearest that centroid. Pins are moved as
GROUPS so the result stays buildable and readable: the handshake cluster (ports marked `hs` in the edge
map) is one group, and with --netlist every BUS FAMILY is one group: all ports that connect inside the
macro to the same instance pin up to element indices (all 128 elements of the read-out, the whole
2048-bit write data), contiguous and in port order. Moving each 16-bit element on its own (the first
version, 2026-10-19 round 0) split the 2048-bit read-out over three edges, which recreates the
2026-10-06 wall: one wide register fed from several edges. A group takes the
edge most of its bits project to and the median of their projections along it. Each edge is then
packed one pin per slot (PITCH) by merging overlapping groups and centring each merged run on the
weighted mean of what its groups want, clamped to the edge. An edge that overflows spills its cheapest
groups (smallest extra distance) to their next-nearest edge.

Rounds: with --prev (the previous map) and --alpha < 1 a group that keeps its edge moves only part of
the way (damping; the parent's placement follows the pins, so undamped rounds can oscillate).
Prints the mean and maximum pin movement against --prev; the loop stops when they are small.

Output map, one line per port (bus base name): "<port> <edge> [hs] pos=<um>", pos = coordinate along
the edge of its first bit (x on T/B, y on L/R, macro-local), bits follow at PITCH in bit order. This is
what tools/fake_abstract.py (5th argument) and the macro's pin placement read.
Usage: derive_macro_pins.py <dump.txt> <edge_map_in> <bb.v> <out_map> [--netlist macro.v] [--prev map] [--alpha a] [--band b]
"""
import re, sys, argparse, statistics

PITCH = 0.096

def natkey(n): return [int(x) if x.isdigit() else x for x in re.split(r'(\d+)', n)]

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('dump'); ap.add_argument('edge_map'); ap.add_argument('bb'); ap.add_argument('out')
    ap.add_argument('--prev'); ap.add_argument('--alpha', type=float, default=1.0); ap.add_argument('--band', type=float, default=1.0)
    ap.add_argument('--netlist', help='the macro netlist (AccumulatorSubsystem.v): group ports by bus family')
    a = ap.parse_args()
    mx0 = my0 = mx1 = my1 = None; cent = {}
    for line in open(a.dump):
        f = line.split()
        if f[0] == 'MACRO': mx0, my0, mx1, my1 = map(float, f[2:6])
        elif f[0] == 'PIN' and int(f[2]) > 0: cent[f[1]] = (float(f[3]) - mx0, float(f[4]) - my0, int(f[2]))
    W, H = mx1 - mx0, my1 - my0
    L = {'T': W, 'B': W, 'L': H, 'R': H}
    hs = set(); old_edge = {}
    for line in open(a.edge_map):
        f = line.split()
        if len(f) >= 2: old_edge[f[0]] = f[1]
        if 'hs' in f[2:]: hs.add(f[0])
    # bits per port from the blackbox
    bits = {}
    for d, r, n in re.findall(r'^\s*(input|output)\s*(\[\d+:\d+\])?\s*([\w$\\]+);', open(a.bb).read(), re.M):
        if n in ('clock', 'reset'): continue
        if r: hi, lo = map(int, r.strip('[]').split(':')); bits[n] = ['%s[%d]' % (n, i) for i in range(lo, hi + 1)]
        else: bits[n] = [n]
    def project(x, y):
        """nearest boundary point: (edge, coordinate along it, distance)"""
        cx, cy = min(max(x, 0.0), W), min(max(y, 0.0), H)
        if 0 < x < W and 0 < y < H:      # inside: nearest edge
            d = {'L': x, 'R': W - x, 'B': y, 'T': H - y}; e = min(d, key=d.get)
            return e, (y if e in 'LR' else x), d[e]
        out = {'L': -x, 'R': x - W, 'B': -y, 'T': y - H}; e = max(out, key=out.get)
        return e, (cy if e in 'LR' else cx), ((x - cx) ** 2 + (y - cy) ** 2) ** 0.5
    def along(e, x, y): return min(max(y if e in 'LR' else x, 0.0), L[e])
    # groups: the handshake cluster, then every other port
    groups = []
    if hs: groups.append(('__hs__', sorted(hs, key=natkey)))
    if a.netlist:
        sys.path.insert(0, __file__.rsplit('/', 1)[0])
        from rename_lib_pins import port_to_internal
        _, conn = port_to_internal(a.netlist)
        inner = {}
        for pp, ks in conn.items():
            inner.setdefault(re.sub(r'\[\d+\]$', '', pp), set()).update(k.split('@')[0] for k in ks)
        def family(p):
            ks = sorted(inner.get(p, ()))
            if not ks: return 'port:' + p
            inst, pin = ks[0].split('.', 1)
            return inst + '.' + re.sub(r'_\d+', '_*', pin)
        fams = {}
        for p in sorted(bits, key=natkey):
            if p not in hs: fams.setdefault(family(p), []).append(p)
        for fname, ports in fams.items(): groups.append((fname, ports))
    else:
        for p in sorted(bits, key=natkey):
            if p not in hs: groups.append((p, [p]))
    G = []
    for gname, ports in groups:
        pts = [cent[b] for p in ports for b in bits[p] if b in cent]
        nb = sum(len(bits[p]) for p in ports)
        if not pts:   # unconnected: keep its old edge, no preference along it
            G.append(dict(name=gname, ports=ports, n=nb, pts=[], edge=old_edge.get(ports[0], 'L'), want=None, cost={})); continue
        votes = {}
        for x, y, w in pts: e, _, _ = project(x, y); votes[e] = votes.get(e, 0) + 1
        cost = {e: sum(abs({'L': x, 'R': W - x, 'B': y, 'T': H - y}[e]) for x, y, w in pts) for e in 'LRTB'}
        e = max(votes, key=votes.get)
        G.append(dict(name=gname, ports=ports, n=nb, pts=pts, edge=e, cost=cost,
                      want=statistics.median(along(e, x, y) for x, y, w in pts)))
    cap = {e: int((L[e] - 2 * a.band) / PITCH) for e in L}
    # spill overflowing edges, cheapest extra cost per pin first
    for _ in range(100):
        load = {e: sum(g['n'] for g in G if g['edge'] == e) for e in L}
        over = [e for e in L if load[e] > cap[e]]
        if not over: break
        e = over[0]; best = None
        for g in G:
            if g['edge'] != e or not g['cost']: continue
            for e2 in L:
                if e2 == e or load[e2] + g['n'] > cap[e2]: continue
                c = (g['cost'][e2] - g['cost'][e]) / g['n']
                if best is None or c < best[0]: best = (c, g, e2)
        if best is None: sys.exit('cannot fit the pins on four edges')
        _, g, e2 = best; g['edge'] = e2; g['want'] = statistics.median(along(e2, x, y) for x, y, w in g['pts'])
    # damping against the previous map
    prev = {}
    if a.prev:
        for line in open(a.prev):
            f = line.split(); pos = [x for x in f[2:] if x.startswith('pos=')]
            if pos: prev[f[0]] = (f[1], float(pos[0][4:]))
    for g in G:
        p0 = prev.get(g['ports'][0])
        if g['want'] is not None and p0 and p0[0] == g['edge'] and a.alpha < 1:
            old_c = p0[1] + PITCH * (g['n'] - 1) / 2
            g['want'] = old_c + a.alpha * (g['want'] - old_c)
    # pack each edge: clusters of contiguous groups, centred on the weighted mean of their wants
    out = {}
    for e in 'LRTB':
        eg = sorted([g for g in G if g['edge'] == e], key=lambda g: (g['want'] if g['want'] is not None else L[e] / 2))
        lo, hi = a.band, L[e] - a.band
        cl = []   # [start, width, sum(n*want), sum(n), groups]
        for g in eg:
            w = g['n'] * PITCH; want = g['want'] if g['want'] is not None else L[e] / 2
            cl.append([want - w / 2, w, g['n'] * want, g['n'], [g]])
            while len(cl) > 1 and cl[-2][0] + cl[-2][1] > cl[-1][0]:
                b2 = cl.pop(); b1 = cl[-1]
                b1[1] += b2[1]; b1[2] += b2[2]; b1[3] += b2[3]; b1[4] += b2[4]
                b1[0] = b1[2] / b1[3] - b1[1] / 2
            for c in cl[-1:]: c[0] = min(max(c[0], lo), hi - c[1])
            while len(cl) > 1 and cl[-2][0] + cl[-2][1] > cl[-1][0] + 1e-9:
                b2 = cl.pop(); b1 = cl[-1]
                b1[1] += b2[1]; b1[2] += b2[2]; b1[3] += b2[3]; b1[4] += b2[4]
                b1[0] = min(max(b1[2] / b1[3] - b1[1] / 2, lo), hi - b1[1])
        for c in cl:
            x = PITCH * round(c[0] / PITCH)
            for g in c[4]:
                for p in g['ports']:
                    out[p] = (e, x); x += PITCH * len(bits[p])
    with open(a.out, 'w') as f:
        for p in sorted(out, key=natkey):
            f.write('%s %s%s pos=%.3f\n' % (p, out[p][0], ' hs' if p in hs else '', out[p][1]))
    # report
    per = {e: sum(len(bits[p]) for p in out if out[p][0] == e) for e in 'LRTB'}
    print('macro %.1f x %.1f; pins per edge: %s (capacity %s)' % (W, H, per, cap))
    moved = [p for p in out if p in prev and prev[p][0] != out[p][0]]
    if prev:
        d = [abs(out[p][1] - prev[p][1]) for p in out if p in prev and prev[p][0] == out[p][0]]
        print('vs previous map: %d ports changed edge; same-edge movement mean %.1f um, max %.1f um' % (len(moved), sum(d) / max(1, len(d)), max(d or [0])))
    for g in sorted(G, key=lambda g: -g['n'])[:12]:
        p0 = g['ports'][0]
        print('  group %-58s %5d pins -> %s at %7.1f um' % (g['name'][:58], g['n'], out[p0][0], out[p0][1]))
    hsg = [g for g in G if g['name'] == '__hs__']
    if hsg: print('handshake cluster: edge %s at %.1f um' % (out[hsg[0]['ports'][0]][0], out[hsg[0]['ports'][0]][1]))

if __name__ == '__main__':
    main()
