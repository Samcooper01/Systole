# 2026-11-17: per output pin capture windows from outchar_tt.tsv (ps from the clock port, before setup, hold, wires).
#   W1 = full-rate window: [max(latest) - 1000, min(earliest)] over both launch classes
#   W2 = window if half-rate launches are sampled only in their second cycle:
#        [max(latest_fr - 1000, latest_hr - 2000), min(earliest)]
# Prints per pin group the narrowest W1 and W2 pin, then the list of pins with W1 below the threshold.
import re, sys, collections
P = collections.defaultdict(dict)
for l in open(sys.argv[1]):
    p, c, mx, mn, smx, smn = l.rstrip('\n').split('\t')
    P[p][c] = (float(mx), float(mn), smx, smn)
thr = float(sys.argv[2]) if len(sys.argv) > 2 else 150
G = collections.defaultdict(list)
for p, d in P.items():
    lf, ef = d.get('fr', (-1e9, 1e9))[:2]; lh, eh = d.get('hr', (-1e9, 1e9))[:2]
    e = min(ef, eh); w1 = e - (max(lf, lh) - 1000); w2 = e - max(lf - 1000, lh - 2000)
    g = re.sub(r'\[\d+\]', '', p); g = re.sub(r'_\d+', '_N', g)
    G[g].append((w1, w2, p, lf, ef, lh, eh))
print('%-40s %4s %7s %7s | narrowest pin: latest_fr earliest_fr latest_hr earliest_hr' % ('group', 'pins', 'W1', 'W2'))
for g, v in sorted(G.items(), key=lambda kv: min(x[0] for x in kv[1])):
    a = min(v); b = min(v, key=lambda x: x[1])
    f = lambda x: '   none' if abs(x) > 1e8 else '%7.1f' % x
    print('%-40s %4d %7.1f %7.1f | %s %s %s %s' % (g[:40], len(v), a[0], b[1], f(a[3]), f(a[4]), f(a[5]), f(a[6])))
