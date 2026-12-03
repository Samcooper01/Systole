#!/usr/bin/env python3
# 2026-11-17: per output pin group of a macro timing model: clock-to-output delays (first load point; smallest and
# largest over the group's pins, separately for arcs marked min_delay_arc if any) and the combinational feedthrough
# arcs (related input group, smallest and largest delay). Usage: outwin.py <lib> [min load index]
import sys, re, collections
t = open(sys.argv[1]).read()
grp = lambda n: re.sub(r'_\d+', '_N', re.sub(r'\[\d+\]', '', n))
clk = collections.defaultdict(list); comb = collections.defaultdict(lambda: collections.defaultdict(list)); kinds = collections.Counter()
for blk in re.split(r'\n\s*pin\s*\(\s*"?', t)[1:]:
    name = re.split(r'["\)]', blk, 1)[0].strip()
    if not re.search(r'direction\s*:\s*output', blk[:200]): continue
    for a in re.split(r'\n\s*timing\s*\(\s*\)\s*\{', blk)[1:]:
        rp = re.search(r'related_pin\s*:\s*"([^"]+)"', a); tt = re.search(r'timing_type\s*:\s*"?(\w+)', a)
        vals = [float(v.split(',')[0]) for v in re.findall(r'cell_(?:rise|fall)\s*\([^)]*\)\s*\{[^}]*?values\s*\(\s*"([^"]+)"', a, re.S)]
        if not rp or not vals: continue
        k = tt.group(1) if tt else 'combinational'; kinds[k] += 1
        if k == 'combinational': comb[grp(name)][grp(rp.group(1))] += vals
        else: clk[grp(name) + ('  [min arc]' if 'min_delay_arc' in a or '_min' in k else '')] += vals
print('arc kinds:', dict(kinds))
for g in sorted(clk, key=lambda g: -max(clk[g])):
    print('CLK  %-52s n %5d  %8.1f .. %8.1f' % (g, len(clk[g]), min(clk[g]), max(clk[g])))
for g in sorted(comb):
    for r in sorted(comb[g]):
        print('COMB %-40s <= %-34s %8.1f .. %8.1f' % (g, r, min(comb[g][r]), max(comb[g][r])))
