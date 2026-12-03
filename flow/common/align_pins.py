#!/usr/bin/env python3
"""Reusable aligned-pin generator for any level of the Systole systolic hierarchy
(PE -> cluster -> Tile -> Mesh). Reads a block's abstract LEF, places every io pin on
the correct die edge by the Gemmini dataflow, snapped to the ASAP7 (Arizona State
University 7nm predictive Process Design Kit) routing tracks, with an inward-pointing
landing pad. In/out of the same signal share an axis, and out_c/in_d share X columns,
so when identical blocks are placed on a grid the systolic neighbors abut with
zero-length wires.

Dataflow (identical at every level, from Mesh.scala / Tile.scala):
  a         : horizontal  -> in on LEFT,  out on RIGHT
  b,ctrl,id,last,valid : vertical, pass-through -> in on BOTTOM, out on TOP
  c (out only) / d (in only) : vertical partial sum -> out_c on TOP, in_d on BOTTOM
Rows increase UPWARD (grid slot i at y = off + i*pitch), so the chain flows up and the
OUTPUT edge is the high-coordinate edge the chain flows toward.

Usage: align_pins.py <block.lef> <out.tcl> [--odb <results_dir>/3_2_place_iop.odb]
"""
import re, sys

# ASAP7 tracks (from platforms/asap7/openRoad/make_tracks.tcl)
# Horizontal 'a' pins on M4 (horizontal, tracks in Y); vertical pins on M5 (vertical, tracks in X).
# The parent reaches the M4 edge pins because the block PDN is RING-LESS: there is no M4/M5
# perimeter power ring over the edge pins, so M5 above the a-pins is clear for a via down.
M4_OFF, M4_PITCH = 0.012, 0.048   # horizontal tracks (Y) for LEFT/RIGHT M4 pins
M5_OFF, M5_PITCH = 0.012, 0.048   # vertical tracks (X) for TOP/BOTTOM M5 pins
MARGIN = None                      # edge margin; default = 3% of the block size

FAM_RE = re.compile(r'io_(in|out)_(control|valid|last|id|a|b|c|d)(.*)')
HORIZ = {'a'}

def parse_lef(path):
    txt = open(path).read()
    m = re.search(r'^\s*SIZE\s+([\d.]+)\s+BY\s+([\d.]+)', txt, re.M)
    sx, sy = (float(m.group(1)), float(m.group(2))) if m else (None, None)
    pins = []
    # each PIN ... END <name> block; grab name + first LAYER + first RECT (a representative rect)
    for pm in re.finditer(r'\bPIN\s+(\S+)(.*?)\bEND\s+\1', txt, re.S):
        name, body = pm.group(1), pm.group(2)
        if not name.startswith('io_'):
            continue
        rm = re.search(r'RECT\s+([\d.]+)\s+([\d.]+)\s+([\d.]+)\s+([\d.]+)', body)
        w = h = 0.0
        if rm:
            x0, y0, x1, y1 = map(float, rm.groups())
            w, h = round(x1 - x0, 3), round(y1 - y0, 3)
        pins.append((name, w, h))
    return sx, sy, pins

def classify(name):
    m = FAM_RE.match(name)
    if not m:
        return None
    io, fam, rest = m.group(1), m.group(2), m.group(3)
    return io, fam, rest

def snap(v, off, pitch):
    return round(off + round((v - off) / pitch) * pitch, 3)

def main():
    lef, out = sys.argv[1], sys.argv[2]
    odb = None
    if '--odb' in sys.argv:
        odb = sys.argv[sys.argv.index('--odb') + 1]
    sx, sy, pins = parse_lef(lef)
    if sx is None:
        sys.exit(f"no SIZE in {lef}")
    S = sx  # assume square blocks (systolic tiles are square)
    # Keep edge pins out of the extreme CORNERS: the bottom-most a-pin (bit[0]) sitting at the
    # corner had no routable access point for the boundary-facing tiles (DRT-0073). A larger
    # margin pulls the first/last pin on each edge well inside, clear of the corner congestion.
    marg = MARGIN if MARGIN else max(3.0, 0.12 * S)

    parsed = [(n, w, h, classify(n)) for (n, w, h) in pins]
    parsed = [(n, w, h, c) for (n, w, h, c) in parsed if c]

    # horizontal Y slots keyed by (fam,rest); vertical X slots: c/d share group 'cd'
    def vgroup(fam):
        return 'cd' if fam in ('c', 'd') else fam
    hslots = sorted({(c[1], c[2]) for (_, _, _, c) in parsed if c[1] in HORIZ})
    vslots = sorted({(vgroup(c[1]), c[2]) for (_, _, _, c) in parsed if c[1] not in HORIZ})

    def spread(n, i):
        return snap(marg + i * (S - 2 * marg) / max(n - 1, 1), M4_OFF, M4_PITCH)
    hY = {s: spread(len(hslots), i) for i, s in enumerate(hslots)}
    vX = {s: snap(marg + i * (S - 2 * marg) / max(len(vslots) - 1, 1), M5_OFF, M5_PITCH)
          for i, s in enumerate(vslots)}

    lines = []
    summ = {'LEFT': 0, 'RIGHT': 0, 'TOP': 0, 'BOTTOM': 0}
    for (name, w, h, (io, fam, rest)) in parsed:
        # Inset the pin CENTER inward by half the inward pad dimension so the whole pad sits
        # INSIDE the die (its outer edge stays flush with the boundary, so abutting pads still
        # touch). A pad centered exactly on the die edge half-hangs outside (negative coords),
        # and the router cannot form an access point on the hanging part (DRT-0206 "pin not
        # visited"). Inset = half the long (inward) dimension = 0.082.
        INSET = 0.164 / 2.0
        if fam in HORIZ:                       # a: horizontal on M4, long axis inward (X)
            y = hY[(fam, rest)]
            if io == 'in': x, edge, L = INSET,     'LEFT',  'M4'
            else:          x, edge, L = S - INSET, 'RIGHT', 'M4'
            # Tall pad (1.8 um in Y) so it pokes well past any horizontal M6 power strap PAIR
            # (~0.7 um) crossing it - the router lands its access point / via-up on the part of the
            # pad clear of the strap above. 0.6 um wasn't enough (narrower than the strap pair).
            loc, pw, ph = (x, y), 0.164, 1.8
        else:                                  # vertical: long axis inward (Y)
            gx = vX[(vgroup(fam), rest)]
            if io == 'in': y, edge, L = INSET,     'BOTTOM', 'M5'   # receive from tile below
            else:          y, edge, L = S - INSET, 'TOP',    'M5'   # send to tile above
            loc, pw, ph = (gx, y), 0.096, 0.164
        summ[edge] += 1
        lines.append(f"place_pin -pin_name {{{name}}} -layer {L} "
                     f"-location {{{loc[0]:.3f} {loc[1]:.3f}}} -pin_size {{{pw} {ph}}} -placed_status")
    with open(out, 'w') as f:
        f.write("\n".join(lines) + "\n")
        if odb:
            f.write("# POST_IO_PLACEMENT runs AFTER 3_2 is written, so save our pins back:\n")
            f.write(f"orfs_write_db {odb}\n")
    print(f"  {lef.split('/')[-1]}: {len(parsed)} pins  size={S}um  per edge={summ}")

if __name__ == '__main__':
    main()
