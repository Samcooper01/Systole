#!/usr/bin/env python3
"""near.py <abstract.lef> <pin> [dx=0.6] [dy=0.3]: print a pin's rectangles and every obstruction and other pin within
a window around it (macro coordinates), to see why the router finds no access point."""
import re, sys
L, pin = sys.argv[1], sys.argv[2]; DX = float(sys.argv[3]) if len(sys.argv) > 3 else 0.6; DY = float(sys.argv[4]) if len(sys.argv) > 4 else 0.3
t = open(L).read()
def rects(body):
    lay = None
    for ln in body.split('\n'):
        w = ln.split()
        if w[:1] == ['LAYER']: lay = w[1]
        if w[:1] == ['RECT']: yield (lay,) + tuple(map(float, w[1:5]))
m = re.search(r'PIN ' + re.escape(pin) + r'\n(.*?)END ' + re.escape(pin) + r'\n', t, re.S)
pr = list(rects(m.group(1)))
x1 = min(r[1] for r in pr); y1 = min(r[2] for r in pr); x2 = max(r[3] for r in pr); y2 = max(r[4] for r in pr)
print("SIZE", re.search(r'SIZE\s+([\d.]+)\s+BY\s+([\d.]+)', t).groups())
for r in pr: print("pin  %-3s %9.3f %9.3f %9.3f %9.3f" % r)
obs = t[t.index('\n  OBS'):]
for r in rects(obs):
    if r[1] <= x2 + DX and r[3] >= x1 - DX and r[2] <= y2 + DY and r[4] >= y1 - DY:
        print("obs  %-3s %9.3f %9.3f %9.3f %9.3f   dx %+.3f..%+.3f dy %+.3f..%+.3f" % (r + (r[1]-x1, r[3]-x1, r[2]-y1, r[4]-y1)))
for pm in re.finditer(r'PIN (\S+)\n(.*?)END \1\n', t, re.S):
    if pm.group(1) == pin: continue
    for r in rects(pm.group(2)):
        if r[1] <= x2 + DX and r[3] >= x1 - DX and r[2] <= y2 + DY and r[4] >= y1 - DY:
            print("other %-3s %9.3f %9.3f %9.3f %9.3f  %s" % (r + (pm.group(1),)))
