#!/usr/bin/env python3
"""Coarsen a hardened macro's abstract obstructions for use one level up.

Why: `write_abstract_lef -bloat_occupied_layers` records the block's routed metal as obstructions
at full detail. For the 64x64 that is 2.82 MILLION rectangles in a 138 MB LEF, and the 128x128 Mesh
instantiates four of them: the global router loaded 11,225,742 blockages, reached 44.5 GB and was
killed. The detail is also pointless to the parent, which only routes the 2um channels between
macros and power straps above them: everywhere else the macro is simply "occupied".

What this does, per layer: keep every original rectangle that touches the boundary band (within
`strip` microns of any macro edge), which is the only region where the parent needs accuracy,
because that is where the boundary pins, their via landings and the abutment wires are. Replace
everything strictly inside with ONE blanket rectangle covering the interior. Layers listed in
`keep` are copied unchanged (the top power layer, whose pins the parent's grid connects to by
overlap, must not be blanketed).

Usage: coarsen_abstract.py <in.lef> <out.lef> [strip_um=3.0] [keep=M9]
"""
import re, sys

src, dst = sys.argv[1], sys.argv[2]
STRIP = float(sys.argv[3]) if len(sys.argv) > 3 else 3.0
KEEP = set((sys.argv[4] if len(sys.argv) > 4 else "M9").split(","))

t = open(src).read()
size_m = re.search(r'^\s*SIZE\s+([\d.]+)\s+BY\s+([\d.]+)', t, re.M)
W, H = float(size_m.group(1)), float(size_m.group(2))
om = re.search(r'(\n\s*OBS\n)(.*?)(\n\s*END\n)', t, re.S)
if not om:
    sys.exit("no OBS section")

def touches_band(r):
    x0, y0, x1, y1 = r
    return x0 < STRIP or y0 < STRIP or x1 > W - STRIP or y1 > H - STRIP

out, kept, dropped = [], 0, 0
for Lhdr, rects in re.findall(r'(\s*LAYER (?:\S+) ;)((?:\s*RECT[^;]+;)+)', om.group(2)):
    layer = re.search(r'LAYER (\S+)', Lhdr).group(1)
    rs = [tuple(map(float, r)) for r in
          re.findall(r'RECT\s+([\d.-]+)\s+([\d.-]+)\s+([\d.-]+)\s+([\d.-]+)', rects)]
    if layer in KEEP:
        keep_rs, blanket = rs, False
    else:
        keep_rs = [r for r in rs if touches_band(r)]
        blanket = len(keep_rs) < len(rs)
    dropped += len(rs) - len(keep_rs)
    kept += len(keep_rs) + (1 if blanket else 0)
    body = "".join(f"\n        RECT {r[0]:.3f} {r[1]:.3f} {r[2]:.3f} {r[3]:.3f} ;" for r in keep_rs)
    if blanket:
        body += f"\n        RECT {STRIP:.3f} {STRIP:.3f} {W-STRIP:.3f} {H-STRIP:.3f} ;"
    out.append(Lhdr + body)

open(dst, "w").write(t[:om.start(2)] + "".join(out) + t[om.end(2):])
print(f"coarsen_abstract: {src.split('/')[-1]} -> {dst.split('/')[-1]}: "
      f"kept {kept} rects (band within {STRIP}um of the edge, plus one blanket per coarsened layer), "
      f"dropped {dropped} interior rects; layers kept verbatim: {sorted(KEEP)}")
