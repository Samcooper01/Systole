#!/usr/bin/env python3
# Summarize survey/*.out: per block the die, the constraint period, the typical clock latency to its registers,
# pins per edge, and per bus (name with the [index] stripped) its direction, pin count, edges and layers.
import re, sys, glob, os, collections
D = sys.argv[1]
summ, buses = [], []
for f in sorted(glob.glob(os.path.join(D, '*.out'))):
    b = os.path.basename(f)[:-4]; t = open(f, errors='replace').read()
    die = re.search(r'^DIE (\S+) (\S+)', t, re.M)
    per = re.search(r'^CLOCK (\S+) (\S+)', t, re.M)
    lat = re.search(r'rise -> rise.*?-{5,}\s*\n\s*([\d.]+)\s+([\d.]+) latency', t, re.S)
    pins = re.findall(r'^PIN (\S+) (\S+) (\S+) (\S+) (\S+)', t, re.M)
    sig = [p for p in pins if p[2] not in ('POWER', 'GROUND')]
    edges = collections.Counter(p[3] for p in sig)
    summ.append((b, die.group(1) if die else '?', per.group(2) if per else 'none',
                 lat.group(1) if lat else '-', lat.group(2) if lat else '-', len(sig),
                 ' '.join('%s:%d' % (e, edges[e]) for e in 'LRBT' if edges[e])))
    g = collections.OrderedDict()
    for n, io, st, e, L in sig:
        k = re.sub(r'\[\d+\]$', '', n)
        r = g.setdefault(k, [io, 0, collections.Counter(), set()]); r[1] += 1; r[2][e] += 1; r[3].add(L)
    for k, (io, n, ec, ls) in g.items():
        buses.append((b, k, io, n, ' '.join('%s:%d' % (e, ec[e]) for e in 'LRBT' if ec[e]), ','.join(sorted(ls))))
print('%-22s %8s %9s %8s %8s %6s  %s' % ('block', 'die_um', 'sdc_ps', 'lat_min', 'lat_max', 'pins', 'pins per edge (L R B T)'))
for r in summ: print('%-22s %8s %9s %8s %8s %6d  %s' % r)
with open(os.path.join(D, 'buses.tsv'), 'w') as o:
    o.write('block\tbus\tdir\tpins\tedges\tlayers\n')
    for r in buses: o.write('\t'.join(map(str, r)) + '\n')
print('buses: %d rows in %s' % (len(buses), os.path.join(D, 'buses.tsv')))
