#!/usr/bin/env python3
# 2026-11-17: are a block's three timing libraries real per-corner models?
#   check_corner_models.py <stem>          reads <stem>_ss.lib, <stem>_tt.lib, <stem>_ff.lib
# The flow's generate_abstract writes all corners in one multi-scene session and every library then carries the slow
# corner's delays: the 64x64 cluster's clock-to-output read 1830.0 / 1829.3 / 1828.9 ps at ss / tt / ff, against
# 1831.4 / 1628.9 / 1527.0 ps from one session per corner. So the test is the ratio of the median cell_rise delay
# between corners: a multi-scene set gives 1.000, a real set gave 1.12 (ss over tt) and 1.07 (tt over ff). Below 1.01
# on either ratio the libraries are rejected (exit 1).
import re, sys, statistics
stem = sys.argv[1]; med = {}
for c in ('ss', 'tt', 'ff'):
    v = []; want = False
    for l in open('%s_%s.lib' % (stem, c)):
        if 'cell_rise' in l: want = True
        elif want:
            m = re.search(r'values\s*\(\s*"\s*([-0-9.eE+]+)', l)
            if m: v.append(float(m.group(1))); want = False
    if not v: sys.exit('CORNERCHECK STOP: no cell_rise tables in %s_%s.lib' % (stem, c))
    med[c] = statistics.median(v)
a = med['ss'] / med['tt']; b = med['tt'] / med['ff']
ok = a >= 1.01 and b >= 1.01
print('CORNERCHECK %s: median cell_rise ss %.1f tt %.1f ff %.1f ps; ss/tt %.3f tt/ff %.3f: %s'
      % (stem.split('/')[-1], med['ss'], med['tt'], med['ff'], a, b, 'per-corner' if ok else 'ALIKE, not per-corner models'))
sys.exit(0 if ok else 1)
