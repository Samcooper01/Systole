#!/usr/bin/env python3 -s
# 2026-11-16: clock group plan by sparse useful skew. Variables: one clock latency L per node of the setup constraint
# graph (edges.tsv: launch, capture, slack at zero skew). Constraint per edge: slack + L(capture) - L(launch) >= T,
# i.e. L(launch) - L(capture) <= slack - T. Objective: minimize the sum of |L| over glue registers (hard macros free,
# each has its own tap), so as many registers as possible stay on the plain zero-skew tree (an L1 objective gives a
# sparse optimum). Usage: python3 -s l1_sched.py <edges.tsv> <inst_master.txt> <T_ps> <out.tsv> [<setup2.tsv> <hold.tsv> <HB_ps>]
# With the optional files: setup2 (more setup edges, e.g. every macro boundary path at any slack) is merged in, and each
# hold edge (hold slack h at zero skew) adds h + L(launch) - L(capture) >= -HB: the plan may leave at most HB ps of hold
# violation for the hold repair to fix with delay.
# Run with python3 -s: the user site's numpy 2 breaks the system scipy (HiGHS solver).
import sys, numpy as np
from scipy.optimize import linprog
from scipy.sparse import coo_matrix
edges, im, T, out = sys.argv[1], sys.argv[2], float(sys.argv[3]), sys.argv[4]
macros = {l.split()[1] for l in open(im) if l.strip()}
ids, names, E = {}, [], []
def nid(n):
    if n not in ids: ids[n] = len(names); names.append(n)
    return ids[n]
for l in open(edges):
    a, b, s = l.rstrip('\n').split('\t'); E.append((nid(a), nid(b), float(s)))
H = []
if len(sys.argv) > 7:
    for l in open(sys.argv[5]):
        a, b, s = l.rstrip('\n').split('\t')
        if a != b: E.append((nid(a), nid(b), float(s)))
    HB = float(sys.argv[7])
    for l in open(sys.argv[6]):
        a, b, s = l.rstrip('\n').split('\t')
        if a != b: H.append((nid(a), nid(b), float(s)))
n, m = len(names), len(E)
# variables: L[0..n), t[0..n) with t >= |L|
rows, cols, vals, rhs = [], [], [], []
for k, (u, v, s) in enumerate(E):
    rows += [k, k]; cols += [u, v]; vals += [1.0, -1.0]; rhs.append(s - T)
r = m
for (u, v, h) in H:          # L(capture) - L(launch) <= h + HB
    rows += [r, r]; cols += [v, u]; vals += [1.0, -1.0]; rhs.append(h + HB); r += 1
for i in range(n):           #  L - t <= 0 ; -L - t <= 0
    rows += [r, r]; cols += [i, n + i]; vals += [1.0, -1.0]; rhs.append(0.0); r += 1
    rows += [r, r]; cols += [i, n + i]; vals += [-1.0, -1.0]; rhs.append(0.0); r += 1
A = coo_matrix((vals, (rows, cols)), shape=(r, 2 * n)).tocsr()
c = np.concatenate([np.zeros(n), np.array([0.0 if nm in macros else 1.0 for nm in names])])
bounds = [(-6000, 6000)] * n + [(0, None)] * n
res = linprog(c, A_ub=A, b_ub=np.array(rhs), bounds=bounds, method='highs')
if res.status != 0: print('T=%.0f: INFEASIBLE or failed (%s)' % (T, res.message)); sys.exit(1)
L = res.x[:n]
with open(out, 'w') as o:
    o.write('node\tlatency_ps\tmacro\n')
    for i in range(n): o.write('%s\t%.1f\t%d\n' % (names[i], L[i], names[i] in macros))
reg = [L[i] for i in range(n) if names[i] not in macros]
nz = [x for x in reg if abs(x) > 0.5]
print('T=%.0f HB=%s: %d nodes (%d registers), %d registers off zero, sum |L| = %.0f ps' % (T, sys.argv[7] if len(sys.argv) > 7 else 'none', n, len(reg), len(nz), res.fun))
if nz:
    h = np.histogram(nz, bins=[-6000, -2000, -1000, -500, -250, -100, -50, 0, 50, 100, 250, 500, 1000, 2000, 6000])
    for cnt, lo, hi in zip(h[0], h[1][:-1], h[1][1:]):
        if cnt: print('   registers with latency in [%5d, %5d) ps: %d' % (lo, hi, cnt))
for i in range(n):
    if names[i] in macros: print('   macro %-70s %8.1f' % (names[i].replace('system.tile_prci_domain.element_reset_domain_rockettile.', 'T.'), L[i]))
