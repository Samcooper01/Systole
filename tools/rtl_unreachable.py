#!/usr/bin/env python3
"""Is a module still part of the design?  rtl_unreachable.py GEN_DIR TOP CUT[,CUT...] MODULE [MODULE ...]

Walks the instance tree of the Verilog files in GEN_DIR from module TOP, without descending into the CUT modules
(modules the build replaces later, e.g. the elaboration's Scratchpad, which build_fullchip_rtl.sh drops for the
hardened one). Prints "UNREACHABLE: ..." and exits 0 when none of the MODULEs is reached; otherwise prints
"REACHABLE: ..." with one instance path per module and exits 1.

Used by tools/build_fullchip_rtl.sh: an RTL-level patch that no longer applies is acceptable only when the chip
does not contain the module it patches.
"""
import glob, os, re, sys

MOD_RE = re.compile(r'^\s*module\s+(\w+)', re.M)
END_RE = re.compile(r'^\s*endmodule\b', re.M)
INST_RE = re.compile(r'^\s*(\w+)\s+(?:#\s*\(.*?\)\s*)?(\w+)\s*\(', re.M | re.S)


def main():
    if len(sys.argv) < 5:
        sys.exit(__doc__)
    gen, top, cut, want = sys.argv[1], sys.argv[2], set(sys.argv[3].split(',')), sys.argv[4:]
    body = {}
    for f in sorted(glob.glob(os.path.join(gen, '*.sv')) + glob.glob(os.path.join(gen, '*.v'))):
        t = open(f, errors='replace').read()
        for m in MOD_RE.finditer(t):
            e = END_RE.search(t, m.end())
            body[m.group(1)] = t[m.end():e.start() if e else len(t)]
    for n in [top] + want:
        if n not in body:
            print('REACHABLE: cannot tell, module %s is not defined in %s' % (n, gen))
            sys.exit(1)
    path, todo = {top: top}, [top]
    while todo:
        n = todo.pop()
        if n in cut:
            continue
        for m in INST_RE.finditer(body[n]):
            c = m.group(1)
            if c in body and c not in path:
                path[c] = path[n] + ' > ' + c
                todo.append(c)
    hit = [w for w in want if w in path]
    if hit:
        print('REACHABLE: ' + '; '.join(path[w] for w in hit))
        sys.exit(1)
    print('UNREACHABLE: %s not under %s once %s is cut (%d modules reached of %d defined)'
          % (', '.join(want), top, ', '.join(sorted(cut)), len(path), len(body)))


if __name__ == '__main__':
    main()
