#!/usr/bin/env python3
"""Is the macro the same logic after a repartition that only touched the shell? Compares every module
definition except the top (text) and, for the top, the instances and the set of internal instance pins
the boundary connects to (port names may be renumbered by yosys submod). Usage: macro_same.py old.v new.v"""
import re, sys
sys.path.insert(0, '/home/sam/Geetus2.0/Systole/tools')
from rename_lib_pins import port_to_internal
def mods(p):
    t = open(p).read()
    return {m.group(1): m.group(0) for m in re.finditer(r'^module\s+(\S+?)\s*\(.*?^endmodule', t, re.S | re.M)}
def insts(p):
    t = open(p).read(); i = t.index('module AccumulatorSubsystem('); body = t[i:t.index('endmodule', i)]
    return sorted(re.findall(r'^\s+([\w$\\]+)\s+([\w$\\]+)\s*\(', body, re.M))
o, n = sys.argv[1], sys.argv[2]
mo, mn = mods(o), mods(n)
diff_mods = [k for k in set(mo) | set(mn) if k != 'AccumulatorSubsystem' and mo.get(k) != mn.get(k)]
io_, in_ = insts(o), insts(n)
ko = sorted(k for ks in port_to_internal(o)[1].values() for k in ks); kn = sorted(k for ks in port_to_internal(n)[1].values() for k in ks)
print('submodules: %d old, %d new, %d differ%s' % (len(mo) - 1, len(mn) - 1, len(diff_mods), (' e.g. ' + ', '.join(sorted(diff_mods)[:4])) if diff_mods else ''))
print('top instances identical: %s (%d)' % (io_ == in_, len(in_)))
print('boundary internal pins identical: %s (%d)' % (ko == kn, len(kn)))
print('MACRO SAME' if not diff_mods and io_ == in_ and ko == kn else 'MACRO CHANGED')
