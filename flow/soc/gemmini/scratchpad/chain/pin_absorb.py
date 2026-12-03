#!/usr/bin/env python3
# 2026-10-31 5:05 AM: v11e. v11d (pin plan v3, every shell shape a keep-out except connections overlapping the pin)
# stalled at ~388 route violations, all at the pins' outer 0.5 um: 177 against the shell's metal of the SAME signal
# beside the pin (harmless, but an anonymous obstruction to the router) and 212 against another shell net.
# The shell's own wiring for each macro pin, inside the footprint, is absorbed into that pin: every Metal 2..7 shape of a
# shell net that connects to a macro pin becomes an extra rectangle of the pin (it duplicates the shell's metal exactly,
# same net), so the macro's wire for that signal may touch it and every other macro net keeps its spacing from it. The
# keep-outs keep only the other nets' metal.
# Usage: pin_absorb.py <shell_intrusions.txt> <shell.def> <old.v> <new.v> <outdir>
#   writes pin_absorb.txt (build pin name, layer, x0 y0 x1 y1 um macro-local) and shell_keepouts_v4.txt
import re, sys, collections
sys.path.insert(0, '/home/sam/Geetus2.0/Systole/tools')
from rename_lef_pins import rename_map
INTR, SDEF, OLDV, NEWV, OUT = sys.argv[1:6]
ren, _ = rename_map(OLDV, NEWV); inv = {v: k for k, v in ren.items()}
def to_build(p):
    if p in inv: return inv[p]
    m = re.match(r'(.*)(\[\d+\])$', p)
    return inv[m.group(1)] + m.group(2) if m and m.group(1) in inv else p
net2pins = collections.defaultdict(list); sec = False; net = None
for line in open(SDEF):
    if line.startswith('NETS '): sec = True; continue
    if line.startswith('END NETS'): break
    if not sec: continue
    m = re.match(r'\s*- (\S+)', line)
    if m: net = m.group(1)
    for p in re.findall(r'\( acc_subsystem (\S+) \)', line): net2pins[net].append(p.replace('\\', ''))
LAY = ('M2', 'M3', 'M4', 'M5', 'M6', 'M7')
ab = open(OUT + '/pin_absorb.txt', 'w'); ko = open(OUT + '/shell_keepouts_v4.txt', 'w')
na = nk = multi = 0; per = collections.Counter()
for l in open(INTR):
    ly, a, b, c, d, net = l.split()
    if ly not in LAY: continue
    pins = net2pins.get(net)
    if pins:
        if len(pins) > 1: multi += 1
        # clipped to the macro outline (a pin lies inside its macro; the part outside stays the shell's own wire)
        x0, y0, x1, y1 = max(0.0, float(a)), max(0.0, float(b)), min(689.233, float(c)), min(689.233, float(d))
        if x1 - x0 < 0.005 or y1 - y0 < 0.005: continue
        ab.write('%s %s %.4f %.4f %.4f %.4f\n' % (to_build(pins[0]), ly, x0, y0, x1, y1)); na += 1; per[ly] += 1
    else:
        ko.write(l); nk += 1
ab.close(); ko.close()
print('ABSORB: %d shapes into %d pins %s (%d shapes of nets on several pins: first pin used); keep-outs v4: %d (other nets only)'
      % (na, len({k for k in net2pins}), sorted(per.items()), multi, nk))
