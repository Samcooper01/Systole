# 2026-11-17: per input pin of a macro timing library, the true stable window the pin demands around every clock-pin
# edge: setup + hold (worst of rise and fall for each). A pin whose window exceeds the clock period cannot legally
# change in consecutive cycles, whatever drives it. Usage: python3 -s pinwin.py <lib> [period_ps]
import re, sys
t = open(sys.argv[1]).read(); T = float(sys.argv[2]) if len(sys.argv) > 2 else 1000.0
rows = []
for m in re.finditer(r'\n    pin\("([^"]+)"\)\s*\{(.*?)\n    \}', t, re.S):
    name, body = m.group(1), m.group(2)
    if 'direction : input' not in body: continue
    su = [float(x) for g in re.finditer(r'timing_type : setup_rising;(.*?)\n      \}', body, re.S) for x in re.findall(r'values\("([-\d.]+)"\)', g.group(1))]
    ho = [float(x) for g in re.finditer(r'timing_type : hold_rising;(.*?)\n      \}', body, re.S) for x in re.findall(r'values\("([-\d.]+)"\)', g.group(1))]
    if su and ho: rows.append((max(su) + max(ho), max(su), max(ho), name))
rows.sort(reverse=True)
print(f"{len(rows)} input pins with setup and hold; period {T:.0f} ps")
grp = {}
for w, s, h, n in rows:
    g = re.sub(r'\[\d+\]$', '', n); g = re.sub(r'_(\d+)_', '_N_', g) if g.startswith('io_srams') else g
    a = grp.setdefault(g, [w, w, s, h, 0]); a[0] = max(a[0], w); a[1] = min(a[1], w); a[4] += 1
    if w == a[0]: a[2], a[3] = s, h
for g, (wmax, wmin, s, h, n) in sorted(grp.items(), key=lambda kv: -kv[1][0]):
    print(f"{wmax:8.1f} {wmin:8.1f}  setup {s:8.1f} hold {h:8.1f}  n {n:5d}  {g}{'   <-- exceeds the period' if wmax > T else ''}")
