#!/usr/bin/env python3
"""Remove the Metal 6 obstruction that the block's own edge blockage put into its abstract.

The self-defeating loop this fixes: `edge_blockage.tcl` creates dbObstruction shapes on Metal 6 in
a strip along the top and bottom die edges, so the block's OWN router cannot put metal over its
Metal 5 boundary pins and the PARENT can via up onto them. Abstract generation then exports those
obstructions as OBS rectangles, so the parent reads "Metal 6 occupied" exactly where the blockage
was protecting access, and the pin-access gate reports `UP=child OBS M6`.

`carve_pin_obs.py` already cuts a via landing out of the obstruction per pin, but it can only cut
`landing box MINUS the block's real metal`, and a via sitting near a boundary pin leaves the
remaining free area as slivers too narrow to be a via window. Whether a pin survives that is luck:
on the 64x64 the automatic clock tree left a 0.09um hole over the clock pin and passed, while the
hand-built tree left none and all four clock pins failed one rung up.

The strip contains no real Metal 6 by construction, because the blockage kept the router out of it
for the whole build, so an obstruction claiming metal there describes nothing. Rectangles wholly
inside the strip are dropped; rectangles crossing its boundary are clipped back to the strip edge
rather than dropped, since the part outside may be real metal.

Usage: clear_edge_obs.py <abstract.lef> [strip um] [layer]
"""
import re, sys, shutil

p = sys.argv[1]
STRIP = float(sys.argv[2]) if len(sys.argv) > 2 else 0.4
LAYER = sys.argv[3] if len(sys.argv) > 3 else "M6"
t = open(p).read()
shutil.copy(p, p + ".preedge")

m = re.search(r'^\s*SIZE\s+([\d.]+)\s+BY\s+([\d.]+)', t, re.M)
W, H = float(m.group(1)), float(m.group(2))
lo_hi, hi_lo = STRIP, H - STRIP

out, layer, dropped, clipped = [], None, 0, 0
for ln in t.splitlines(True):
    s = ln.strip()
    lm = re.match(r'LAYER\s+(\S+)\s*;', s)
    if lm:
        layer = lm.group(1)
        out.append(ln); continue
    rm = re.match(r'RECT\s+(-?[\d.]+)\s+(-?[\d.]+)\s+(-?[\d.]+)\s+(-?[\d.]+)\s*;', s)
    if not rm or layer != LAYER:
        out.append(ln); continue
    x0, y0, x1, y1 = (float(v) for v in rm.groups())
    for lo, hi in ((0.0, lo_hi), (hi_lo, H)):
        if y1 <= lo or y0 >= hi:
            continue                      # untouched by this strip
        if y0 >= lo and y1 <= hi:
            y0 = y1 = None; break         # wholly inside: drop it
        # crosses the boundary: keep only the part outside the strip
        if y0 < hi <= y1:
            y0 = hi
        elif y0 <= lo < y1:
            y1 = lo
    if y0 is None:
        dropped += 1; continue
    if (y0, y1) != (float(rm.group(2)), float(rm.group(4))):
        clipped += 1
    indent = ln[:len(ln) - len(ln.lstrip())]
    out.append(f"{indent}RECT {x0:.4f} {y0:.4f} {x1:.4f} {y1:.4f} ;\n")

open(p, "w").write("".join(out))
print(f"clear_edge_obs: {p.split('/')[-1]}: {LAYER} obstruction in the {STRIP}um top/bottom edge "
      f"strips of a {W}x{H} macro: {dropped} rects dropped, {clipped} clipped back to the strip edge")
