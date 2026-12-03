#!/usr/bin/env python3
"""lefedit.py <in.lef> <out.lef> <op> ...   edit the OBS section of an abstract copy (pin access experiments).
op = drop:LAYER:x1:y1:x2:y2   remove every obstruction rectangle on LAYER that intersects the window
     clip:LAYER:x1:y1:x2:y2   subtract the window from every obstruction rectangle on LAYER (keeps the rest)"""
import re, sys
src, dst, ops = sys.argv[1], sys.argv[2], [o.split(':') for o in sys.argv[3:]]
t = open(src).read(); i = t.index('\n  OBS'); head, obs = t[:i], t[i:]
def sub(r, w):
    x1, y1, x2, y2 = r; a, b, c, d = w
    if x1 >= c or x2 <= a or y1 >= d or y2 <= b: return [r]
    out = []
    if x1 < a: out.append((x1, y1, a, y2))
    if x2 > c: out.append((c, y1, x2, y2))
    xa, xb = max(x1, a), min(x2, c)
    if y1 < b: out.append((xa, y1, xb, b))
    if y2 > d: out.append((xa, d, xb, y2))
    return out
lay = None; out = []; n = 0
for ln in obs.split('\n'):
    w = ln.split()
    if w[:1] == ['LAYER']: lay = w[1]
    if w[:1] == ['RECT']:
        rs = [tuple(map(float, w[1:5]))]
        for kind, L, a, b, c, d in ops:
            if L != lay: continue
            win = (float(a), float(b), float(c), float(d)); nr = []
            for r in rs:
                if kind == 'drop': nr += [] if (r[0] < win[2] and r[2] > win[0] and r[1] < win[3] and r[3] > win[1]) else [r]
                else: nr += sub(r, win)
            rs = nr
        if rs != [tuple(map(float, w[1:5]))]: n += 1
        for r in rs: out.append("        RECT %.3f %.3f %.3f %.3f ;" % r)
        continue
    out.append(ln)
open(dst, 'w').write(head + '\n'.join(out)); print("lefedit: %d rectangles changed" % n)
