#!/usr/bin/env python3
"""Stop unless a boundary signature (port -> internal pins, chain/boundary_refresh.sh) matches the macro netlist now in
the partition. Every name-dependent input (fake models, pin plan, budgets, pin constraints) is only valid for the
netlist it was built from; a repartition renumbers ports (2026-10-23: 487 at once). Usage: <signature> <netlist.v>"""
import sys
from rename_lib_pins import port_to_internal
sig = dict(l.split(' ', 1) for l in open(sys.argv[1]).read().splitlines())
p, m = port_to_internal(sys.argv[2])
cur = {k: ','.join(sorted(v)) for k, v in m.items()}
bad = [k for k in set(sig) | set(cur) if sig.get(k) != cur.get(k)]
if bad: print('BOUNDARY SIGNATURE MISMATCH: %d ports, e.g. %s' % (len(bad), sorted(bad)[:5])); sys.exit(1)
print('BOUNDARY SIGNATURE OK: %d ports' % len(cur))
