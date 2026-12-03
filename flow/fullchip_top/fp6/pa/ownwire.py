#!/usr/bin/env python3
"""ownwire.py <lef> <refused list> <clip um>: print the lefedit clip operations that cut back, for each refused pin,
the obstruction lying on the pin's own track directly behind it (the pin's own wire inside the macro), by <clip> um."""
import re, sys
t = open(sys.argv[1]).read(); C = float(sys.argv[3])
W = float(re.search(r'SIZE\s+([\d.]+)\s+BY', t).group(1))
for l in open(sys.argv[2]):
    if len(l.split()) != 2: continue
    pin = l.split()[1]
    m = re.search(r'PIN ' + re.escape(pin) + r'\n(.*?)END ' + re.escape(pin) + r'\n', t, re.S)
    lay = re.search(r'LAYER (\S+)', m.group(1)).group(1)
    x1, y1, x2, y2 = map(float, re.search(r'RECT\s+([\d.-]+)\s+([\d.-]+)\s+([\d.-]+)\s+([\d.-]+)', m.group(1)).groups())
    if y2 - y1 > 0.03: continue                      # only the minimum-width pins (a wider pin needs a via, not a butt joint)
    if x1 < 0.3: print(f"clip:{lay}:{x2}:{y1}:{x2 + C}:{y2}")      # left edge: the wire continues to the right
    else:        print(f"clip:{lay}:{x1 - C}:{y1}:{x1}:{y2}")      # right edge
