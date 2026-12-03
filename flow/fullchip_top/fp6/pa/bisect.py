#!/usr/bin/env python3
"""bisect.py <tag> <lef>: for every refused pin of macro <tag> (pa/refused_<tag>.txt), remove the obstructions near it
one layer at a time (LEF copy) and rerun the router's pin access check with the other refused pins disconnected.
Prints, per pin, which single-layer removals give access."""
import os, re, subprocess, sys
P = "/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/pa"; tag, lef = sys.argv[1], sys.argv[2]
pins = [l.split()[1] for l in open(f"{P}/refused_{tag}.txt") if len(l.split()) == 2]
t = open(lef).read()
def bbox(pin):
    m = re.search(r'PIN ' + re.escape(pin) + r'\n(.*?)END ' + re.escape(pin) + r'\n', t, re.S)
    rs = [tuple(map(float, r)) for r in re.findall(r'RECT\s+([\d.-]+)\s+([\d.-]+)\s+([\d.-]+)\s+([\d.-]+)', m.group(1))]
    return (re.search(r'LAYER (\S+)', m.group(1)).group(1), min(r[0] for r in rs), min(r[1] for r in rs), max(r[2] for r in rs), max(r[3] for r in rs))
for pin in pins:
    lay, x1, y1, x2, y2 = bbox(pin); res = []
    for L in ["none", "M3", "M4", "M5", "M6"]:
        out = f"{P}/b_{tag}.lef"
        ops = [] if L == "none" else [f"drop:{L}:{x1-0.6}:{y1-0.45}:{x2+0.6}:{y2+0.45}"]
        subprocess.run(["python3", f"{P}/lefedit.py", lef, out] + ops, capture_output=True)
        env = dict(os.environ, EXP_SKIP=" ".join("{" + q + "}" for q in pins if q != pin))
        r = subprocess.run([f"{P}/exp.sh", tag, out], capture_output=True, text=True, env=env).stdout
        res.append(f"{L}={'OK' if 'PA OK' in r else 'refused' if 'DRT-0073' in r else '?'}")
    print(f"{tag} {pin} [{lay} {x1:.3f} {y1:.3f} {x2:.3f} {y2:.3f}]: " + " ".join(res), flush=True)
