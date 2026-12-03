#!/usr/bin/env python3
"""Rename a macro timing model's pins after a repartition moved the boundary's auto-named nets.

Yosys `submod` names an unnamed boundary net n<k> by counting, so any change in the shell's logic
renumbers them while the macro's internal connection of each port (instance pin inside the macro
netlist) stays the same. This maps old port -> internal pin -> new port from the two macro netlists
and rewrites pin("...") and related_pin : "..." in the .lib (2026-10-07).
Usage: rename_lib_pins.py <old AccumulatorSubsystem.v> <new AccumulatorSubsystem.v> <in.lib> <out.lib>
"""
import re, sys

def port_to_internal(path):
    """port name -> frozenset of 'instance.pin' it connects to (ports connected to several pins keep all)."""
    s = open(path).read()
    i = s.index('module AccumulatorSubsystem(')
    body = s[s.index(';', i) + 1:s.index('endmodule', i)]
    ports = set(n for _, _, n in re.findall(r'^\s*(input|output)\s*(\[\d+:\d+\])?\s*([\w$\\]+);', body, re.M))
    m = {}
    for inst, conns in re.findall(r'^\s+[\w$\\]+\s+([\w$\\]+)\s*\((.*?)\);', body, re.S | re.M):
        for pin, net in re.findall(r'\.([\w$\\\[\]]+)\s*\(\s*([^()]*?)\s*\)', conns):
            for tok in re.findall(r'[\w$\\]+(?:\[\d+\])?', net):
                base = re.sub(r'\[\d+\]$', '', tok)
                if base in ports:
                    m.setdefault(tok, set()).add(inst + '.' + pin + ('' if tok == base else '@' + tok[len(base):]))
    return ports, m

def main():
    old_v, new_v, lib_in, lib_out = sys.argv[1:5]
    oports, omap = port_to_internal(old_v); nports, nmap = port_to_internal(new_v)
    inv = {}
    for np_, keys in nmap.items():
        for k in keys: inv.setdefault(k, set()).add(np_)
    rename = {}
    for op in sorted(omap):
        if op in nports and (omap[op] & nmap.get(op, set())): continue     # unchanged
        cands = set()
        for k in omap[op]: cands |= inv.get(k, set())
        if len(cands) == 1: rename[op] = next(iter(cands))
        elif cands: print('AMBIGUOUS', op, sorted(cands)[:4])
        else: print('UNMAPPED', op)
    bus_old = set(re.sub(r'\[\d+\]$', '', k) for k in rename)
    print('%d ports renamed (%d buses); e.g. %s' % (len(rename), len(bus_old), list(rename.items())[:3]))
    t = open(lib_in).read()
    def rn(x):   # a lib pin is 'bus[i]' for a bus port that the netlist map knows by its base name
        if x in rename: return rename[x]
        m = re.match(r'(.*)(\[\d+\])$', x)
        if m and m.group(1) in rename: return rename[m.group(1)] + m.group(2)
        return x
    t = re.sub(r'pin\("([^"]+)"\)', lambda m: 'pin("%s")' % rn(m.group(1)), t)
    t = re.sub(r'related_pin : "([^"]+)"', lambda m: 'related_pin : "%s"' % ' '.join(rn(x) for x in m.group(1).split()), t)
    t = re.sub(r'bus\("([^"]+)"\)', lambda m: 'bus("%s")' % rn(m.group(1)), t)
    # a port the new netlist has and the old model lacks gets a stub pin (no arcs): yosys defines the
    # blackbox from the liberty cell and refuses a netlist port the cell does not have
    dirs = {n: d for d, _, n in re.findall(r'^\s*(input|output)\s*(\[\d+:\d+\])?\s*([\w$\\]+);', open(new_v).read()[open(new_v).read().index('module AccumulatorSubsystem('):], re.M)}
    have = set(re.findall(r'pin\("([^"]+)"\)', t)); stubs = []
    for n, d in dirs.items():
        r = re.search(r'^\s*(?:input|output)\s*(\[\d+:\d+\])\s*%s;' % re.escape(n), open(new_v).read(), re.M)
        names = [n] if not r else ['%s[%d]' % (n, i) for i in range(int(r.group(1).strip('[]').split(':')[1]), int(r.group(1).strip('[]').split(':')[0]) + 1)]
        for nm in names:
            if nm not in have and nm not in ('clock', 'reset'):
                stubs.append('    pin("%s") {\n      direction : %s;\n      capacitance : 0.001;\n    }\n' % (nm, d))
    if stubs:
        i = t.index('    pin("'); t = t[:i] + ''.join(stubs) + t[i:]
        print('%d stub pins added (no arcs): %s' % (len(stubs), ', '.join(re.findall(r'pin\("([^"]+)"\)', ''.join(stubs))[:5])))
    open(lib_out, 'w').write(t)
    missing = [p for p in nports if p not in set(re.findall(r'pin\("([^"]+)"\)', t)) and p not in ('clock', 'reset')]
    bits = set(re.findall(r'pin\("([^"]+)"\)', t))
    nbits = set()
    for _, r, n in re.findall(r'^\s*(input|output)\s*(\[\d+:\d+\])?\s*([\w$\\]+);', open(new_v).read()[open(new_v).read().index('module AccumulatorSubsystem('):], re.M):
        if r: hi, lo = map(int, r.strip('[]').split(':')); nbits |= set('%s[%d]' % (n, i) for i in range(lo, hi + 1))
        else: nbits.add(n)
    print('new netlist pins without a lib pin: %d; lib pins not in the new netlist: %d' % (len(nbits - bits), len(bits - nbits - {'VDD', 'VSS'})))
    for x in sorted(nbits - bits)[:6]: print('  missing', x)

if __name__ == '__main__':
    main()
