# 2026-11-17: summarize outchar_tt.tsv per output pin group and launch class: latest and earliest arrival (ps from
# the clock port) and the widest single-pin spread. Group = port name with indices removed.
import re, sys, collections
G = collections.defaultdict(lambda: [-1e9, 1e9, 0, '', ''])
for l in open(sys.argv[1]):
    p, c, mx, mn, smx, smn = l.rstrip('\n').split('\t')
    g = re.sub(r'\[\d+\]', '', p); g = re.sub(r'_\d+(_|$)', r'_N\1', g)
    mx = float(mx); mn = float(mn); r = G[(g, c)]
    if mx > r[0]: r[0] = mx; r[3] = smx
    if mn < r[1]: r[1] = mn; r[4] = smn
    r[2] += 1
for (g, c), r in sorted(G.items(), key=lambda kv: -kv[1][0]):
    print('%-44s %s n %4d latest %7.1f earliest %7.1f  %s | %s' % (g[:44], c, r[2], r[0], r[1], r[3][:40], r[4][:40]))
