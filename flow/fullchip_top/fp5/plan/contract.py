#!/usr/bin/env python3
# 2026-11-16: clock group plan. Contract the setup constraint graph (edges.tsv: launch, capture, slack at zero skew) so
# that every glue register shares ONE latency (node ZERO, a zero-skew tree) except:
#   - each hard macro keeps its own free latency (its own tap on the top tree);
#   - registers in a FREE group (group_<G>.txt from groups.tcl: MO, MI, SO, SI) share one latency per group
#     (a register in several free groups gets the combined group);
#   - with PROC in FREE, glue registers of the processor domain (system.tile_prci_domain.* outside gemmini, the slow
#     clock's separate tree after the divider) share one latency.
# A path between two registers of one node becomes a self-loop (skew cannot help it), which mincycle handles.
# Usage: contract.py <edges.tsv> <inst_master.txt> <plan dir> <FREE, comma separated or ""> <out.tsv>
import sys, os
edges, im, pdir, free, out = sys.argv[1:6]
free = [g for g in free.split(',') if g]
macros = {l.split()[1] for l in open(im) if l.strip()}
grp = {}
for g in free:
    if g == 'PROC': continue
    for n in open(os.path.join(pdir, 'group_%s.txt' % g)):
        n = n.strip()
        if n: grp.setdefault(n, []).append(g)
TILE = 'system.tile_prci_domain.element_reset_domain_rockettile.'
def node(n):
    if n in macros: return n
    if n in grp:
        if len(grp[n]) > 1 and os.environ.get("OVERLAP_INDIV") == "1": return "I:" + n
        return "G:" + "+".join(sorted(grp[n]))
    if 'PROC' in free and n.startswith('system.tile_prci_domain.') and not n.startswith(TILE + 'gemmini.'): return 'PROC'
    return 'ZERO'
best = {}
for l in open(edges):
    a, b, s = l.rstrip('\n').split('\t'); s = float(s); k = (node(a), node(b))
    if k not in best or s < best[k]: best[k] = s
with open(out, 'w') as o:
    for (a, b), s in best.items(): o.write('%s\t%s\t%.1f\n' % (a, b, s))
nodes = {x for k in best for x in k}
print('contracted: %d nodes, %d edges; free groups: %s' % (len(nodes), len(best), ','.join(free) or 'none'))
for n in sorted(x for x in nodes if not x in macros): print('  group node', n)
