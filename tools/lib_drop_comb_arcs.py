#!/usr/bin/env python3
"""Drop the combinational timing arcs INTO chosen output pins of a Liberty timing model, keeping their
clock-to-output (rising_edge) arcs (2026-10-19).

Use: model an RTL change that registers an output before the macro is rebuilt. Patch 0016 puts the
accumulator's read request behind a two-entry queue, so the macro's read-request ready becomes the
queue's not-full register: no path from any input (the 1015 MHz build had 415 to 656 ps arcs from the
response accept, the request address, valid and the write valid). The fake abstract's model carries
the old arcs until this removes them; the clock-to-output arc stays (the ready is still a register
output, and its old clock arc is a fair stand-in for a queue flag's).
Usage: lib_drop_comb_arcs.py <in.lib> <out.lib> <pin> [<pin> ...]
"""
import re, sys

def block_end(t, i):
    """index just past the brace block that opens at or after i"""
    j = t.index('{', i); depth = 0
    for k in range(j, len(t)):
        if t[k] == '{': depth += 1
        elif t[k] == '}':
            depth -= 1
            if depth == 0: return k + 1
    raise ValueError('unbalanced braces')

def main():
    src, dst, pins = sys.argv[1], sys.argv[2], sys.argv[3:]
    t = open(src).read()
    for pin in pins:
        m = re.search(r'\n(\s*)pin\("%s"\)\s*\{' % re.escape(pin), t)
        if not m: sys.exit('pin %s not found' % pin)
        s = m.start() + 1; e = block_end(t, s)
        body = t[s:e]; out = []; i = 0; dropped = kept = 0
        while True:
            k = body.find('timing()', i)
            if k < 0: out.append(body[i:]); break
            ls = body.rfind('\n', 0, k) + 1            # start of the timing() line
            ke = block_end(body, k)
            arc = body[k:ke]
            tt = re.search(r'timing_type\s*:\s*(\w+)', arc)
            if tt is None or tt.group(1) == 'combinational':
                out.append(body[i:ls]); dropped += 1
                i = ke + 1 if ke < len(body) and body[ke] == '\n' else ke
            else:
                out.append(body[i:ke]); kept += 1; i = ke
        t = t[:s] + ''.join(out) + t[e:]
        print('%s: dropped %d combinational arcs, kept %d (%s)' % (pin, dropped, kept,
              ', '.join(re.findall(r'timing_type\s*:\s*(\w+)', ''.join(out)))))
    open(dst, 'w').write(t)

if __name__ == '__main__':
    main()
