#!/usr/bin/env python3
"""Rename a macro abstract's pins after a repartition renumbered the boundary's auto-named nets (2026-10-24).

The LEF companion of rename_lib_pins.py, with the same map: old port -> internal pin -> new port, from the two macro
netlists. Rewrites `PIN <name>` / `END <name>` of every signal pin. With a reference abstract (the fake macro the
shell was placed against), also checks that every renamed pin sits on the same layer and edge and at the same place
along the edge as the reference pin of that name (the abstract's pins may be grown inward, so only the coordinate
along the edge is compared).
Usage: rename_lef_pins.py <old AccumulatorSubsystem.v> <new AccumulatorSubsystem.v> <in.lef> <out.lef> [reference.lef]
"""
import os, re, sys
from rename_lib_pins import port_to_internal

# along-edge tolerance: half the Metal 4 / 5 track pitch (0.048 um); placement snaps each pin onto a routing track, which
# moved every AccumulatorSubsystem_0025 pin by 0.012 um from its plan (2026-10-24)
TOL = float(os.environ.get('PIN_TOL_UM', '0.025'))

def rename_map(old_v, new_v):
    oports, omap = port_to_internal(old_v); nports, nmap = port_to_internal(new_v)
    inv = {}
    for np_, keys in nmap.items():
        for k in keys: inv.setdefault(k, set()).add(np_)
    ren, bad = {}, []
    for op in sorted(omap):
        if op in nports and (omap[op] & nmap.get(op, set())): continue
        c = set()
        for k in omap[op]: c |= inv.get(k, set())
        if len(c) == 1: ren[op] = next(iter(c))
        else: bad.append(op)
    return ren, bad

def rn(ren, x):
    if x in ren: return ren[x]
    m = re.match(r'(.*)(\[\d+\])$', x)
    return ren[m.group(1)] + m.group(2) if m and m.group(1) in ren else x

def pins(text):
    """pin name -> (layer, x0, y0, x1, y1) of its first rectangle"""
    out = {}
    for pm in re.finditer(r'^\s*PIN\s+(\S+)(.*?)^\s*END\s+\1\s*$', text, re.S | re.M):
        r = re.search(r'LAYER\s+(\S+)\s*;\s*RECT\s+([\d.]+)\s+([\d.]+)\s+([\d.]+)\s+([\d.]+)', pm.group(2))
        if r: out[pm.group(1)] = (r.group(1), *map(float, r.groups()[1:]))
    return out

def all_pins(text):
    """pin name -> every (layer, x0, y0, x1, y1) rectangle (2026-10-31: v11e pins also carry the parent's absorbed
    same-net shapes, so the pin's own edge rectangle need not be its first)"""
    out = {}
    for pm in re.finditer(r'^\s*PIN\s+(\S+)(.*?)^\s*END\s+\1\s*$', text, re.S | re.M):
        rs, ly = [], None
        for line in pm.group(2).split('\n'):
            lm = re.match(r'\s*LAYER\s+(\S+)', line)
            if lm: ly = lm.group(1)
            rm = re.match(r'\s*RECT\s+([-\d.]+)\s+([-\d.]+)\s+([-\d.]+)\s+([-\d.]+)', line)
            if rm and ly: rs.append((ly, *map(float, rm.groups())))
        out[pm.group(1)] = rs
    return out

def main():
    old_v, new_v, lef_in, lef_out = sys.argv[1:5]
    ren, bad = rename_map(old_v, new_v)
    t = open(lef_in).read()
    t = re.sub(r'^([ \t]*PIN[ \t]+)(\S+)', lambda m: m.group(1) + rn(ren, m.group(2)), t, flags=re.M)
    t = re.sub(r'^([ \t]*END[ \t]+)(\S+)', lambda m: m.group(1) + rn(ren, m.group(2)) if m.group(2) != 'AccumulatorSubsystem' else m.group(0), t, flags=re.M)
    open(lef_out, 'w').write(t)
    print('rename_lef_pins: %d ports renamed, %d unmapped or ambiguous %s' % (len(ren), len(bad), bad[:4]))
    if len(sys.argv) > 5:
        a, b = all_pins(t), pins(open(sys.argv[5]).read())
        die = re.search(r'SIZE\s+([\d.]+)\s+BY\s+([\d.]+)', t); W, H = map(float, die.groups())
        def edge(p):
            _, x0, y0, x1, y1 = p
            return min((x0, 'L', (y0 + y1) / 2), (W - x1, 'R', (y0 + y1) / 2), (y0, 'B', (x0 + x1) / 2), (H - y1, 'T', (x0 + x1) / 2))[1:]
        sig = [n for n in b if n not in ('VDD', 'VSS')]
        miss = [n for n in sig if n not in a]
        # a pin matches if ANY of its rectangles is on the reference's layer and edge, within TOL along the edge
        def same(r, ref): return r[0] == ref[0] and edge(r)[0] == edge(ref)[0] and abs(edge(r)[1] - edge(ref)[1]) <= TOL
        moved = [n for n in sig if n in a and not any(same(r, b[n]) for r in a[n])]
        print('PIN POSITIONS vs %s: %d reference pins, %d missing, %d on another layer / edge / place %s'
              % (sys.argv[5], len(sig), len(miss), len(moved), (miss + moved)[:4]))
        sys.exit(0 if not miss and not moved and not bad else 1)
    sys.exit(0 if not bad else 1)

if __name__ == '__main__':
    main()
