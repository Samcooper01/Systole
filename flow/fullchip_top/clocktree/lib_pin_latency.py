#!/usr/bin/env python3
# 2026-11-16: per-pin clock-relative timing of a macro from its typical-corner Liberty model: for each input pin the
# setup requirement (setup_rising: a negative value means the pin may arrive that long AFTER the top's clock edge at
# the macro's clock pin, because the macro's internal clock tree is that long), for each output pin the clock-to-output
# delay (rising_edge). Values are the largest entry of each table. Prints a summary per bus (pin name without index).
# Usage: lib_pin_latency.py <lib> [csv_out]
import re, sys, collections
txt = open(sys.argv[1]).read()
res = {}
for m in re.finditer(r'\n\s*pin\s*\(\s*"?([^")]+)"?\s*\)\s*\{', txt):
    name = m.group(1); i = m.end(); depth = 1
    j = i
    while depth:
        c = txt[j]
        if c == '{': depth += 1
        elif c == '}': depth -= 1
        j += 1
    body = txt[i:j]
    d = re.search(r'direction\s*:\s*(\w+)', body); d = d.group(1) if d else '?'
    vals = []
    for t in re.finditer(r'timing\s*\(\s*\)\s*\{', body):
        k = t.end(); dep = 1; e = k
        while dep:
            c = body[e]
            if c == '{': dep += 1
            elif c == '}': dep -= 1
            e += 1
        tb = body[k:e]
        tt = re.search(r'timing_type\s*:\s*(\w+)', tb); tt = tt.group(1) if tt else 'combinational'
        want = {'input': ('setup_rising',), 'output': ('rising_edge',)}.get(d, ())
        if tt in want:
            for v in re.finditer(r'values\s*\(([^;]*)\)\s*;', tb):
                nums = [float(x) for x in re.findall(r'-?\d+\.?\d*(?:e-?\d+)?', v.group(1))]
                if nums: vals.append(max(nums))
    if vals: res[name] = (d, max(vals))
unit = 1000.0 if re.search(r'time_unit\s*:\s*"1ns"', txt) else 1.0
bus = collections.defaultdict(list)
for n, (d, v) in res.items(): bus[(d, re.sub(r'\[\d+\]$', '', n))].append(v * unit)
print('%-6s %-40s %6s %9s %9s' % ('dir', 'bus', 'pins', 'min ps', 'max ps'))
for (d, b), v in sorted(bus.items(), key=lambda x: (x[0][0], min(x[1]))):
    print('%-6s %-40s %6d %9.1f %9.1f' % (d, b[:40], len(v), min(v), max(v)))
if len(sys.argv) > 2:
    with open(sys.argv[2], 'w') as f:
        for n, (d, v) in sorted(res.items()): f.write('%s,%s,%.1f\n' % (n, d, v * unit))
