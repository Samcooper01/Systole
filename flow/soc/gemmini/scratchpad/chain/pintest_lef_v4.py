#!/usr/bin/env python3
# 2026-10-31 12:50 AM: a pins-only abstract for checking a pin plan against the frozen shell's routing before any macro
# route: the fake v11 abstract's outline and pins (shell names), each pin redrawn to its planned extension
# (pin_ext_v3.txt, build names), and NO obstructions, so drt::check_drc in the shell reports only pin-vs-shell conflicts.
# v4 (2026-10-31 5:10 AM): plus each pin's absorbed shell shapes (pin_absorb.txt, build names) as extra pin rectangles.
# Usage: pintest_lef_v4.py <v11.lef> <pin_ext_v3.txt> <old.v> <new.v> <out.lef> <pin_absorb.txt>
import re, sys
sys.path.insert(0, '/home/sam/Geetus2.0/Systole/tools')
from rename_lef_pins import rename_map
V11, PLAN, OLDV, NEWV, OUT, ABSB = sys.argv[1:7]
ren, _ = rename_map(OLDV, NEWV)
def to_shell(p):
    if p in ren: return ren[p]
    m = re.match(r'(.*)(\[\d+\])$', p)
    return ren[m.group(1)] + m.group(2) if m and m.group(1) in ren else p
plan = {}
for l in open(PLAN):
    b, edge, ly, dep = l.split(); plan[to_shell(b)] = (edge, float(dep))
absorb = {}
for l in open(ABSB):
    b, ly, x0, y0, x1, y1 = l.split(); absorb.setdefault(to_shell(b), []).append((ly, x0, y0, x1, y1))
S = 689.233; t = open(V11).read()
def pin(m):
    name, body = m.group(2), m.group(3)
    if name not in plan and name not in absorb: return m.group(0)
    extra = ''.join('      LAYER %s ;\n        RECT %s %s %s %s ;\n' % r for r in absorb.get(name, ()))
    if name not in plan:
        return m.group(1) + body.replace('    END\n', extra + '    END\n', 1) + m.group(4)
    edge, dep = plan[name]
    r = re.search(r'LAYER (\S+) ;\s*RECT ([-\d.]+) ([-\d.]+) ([-\d.]+) ([-\d.]+) ;', body)
    ly, x0, y0, x1, y1 = r.group(1), *map(float, r.groups()[1:])
    x0, y0, x1, y1 = {'bottom': (x0, 0, x1, max(dep, y1)), 'left': (0, y0, max(dep, x1), y1),
                      'right': (min(S - dep, x0), y0, S, y1), 'top': (x0, min(S - dep, y0), x1, S)}[edge]
    body = re.sub(r'(LAYER \S+ ;\s*)(RECT [^;]+;\s*)+', r'\g<1>RECT %.3f %.3f %.3f %.3f ;\n    ' % (x0, y0, x1, y1), body, count=1)
    body = body.replace('    END\n', extra + '    END\n', 1)
    return m.group(1) + body + m.group(4)
t = re.sub(r'(  PIN (\S+)\n)(.*?)(  END \2\n)', pin, t, flags=re.S)
t = re.sub(r'\n  OBS\n.*?\n  END\n', '\n', t, flags=re.S)
open(OUT, 'w').write(t)
print('PINTEST LEF: %d planned pins redrawn, %d absorbed shapes added, obstructions removed' % (len(plan), sum(len(v) for v in absorb.values())))
