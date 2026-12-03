#!/usr/bin/env python3
"""Import the hardened Scratchpad (frozen shell plus accumulator macro sources) into a full-chip RTL tree.

The hardened Scratchpad was elaborated with the array as 4x4 tiles of 32x32, so its row vectors are
Vec(4, Vec(32, T)) and its element ports read <name>_<A>_<B>_bits (A tile, B element in the tile). The
full chip is elaborated with 1x1 tiles (to fit the hardened integer Mesh), so the rest of Gemmini sees the
same 128 elements as Vec(128, Vec(1, T)): <name>_<K>_0_bits with K = A*32 + B. Same widths, same order.

  1. Every module defined in the hardened file lists is renamed <prefix><name> (declarations and
     instantiation types only; signals are never touched), so it cannot collide with a module of the same
     name in the full-chip elaboration (RegQueue_5 is a different queue in each).
  2. A wrapper named <top> with the full-chip elaboration's exact port header instantiates <prefix><top> and
     connects every port by flattened element index. It contains wires only.

  fullchip_spad_import.py --files shell.f macro.f --keep plusarg_reader --top Scratchpad --prefix HW_
                          --chip-top-file <elaboration>/Scratchpad.sv --out-dir DIR --out-filelist out.f
Refuses (exit 1) unless every wrapper port maps one to one, with the same direction and width.
"""
import argparse, os, re, sys

MOD_RE = re.compile(r'^(\s*module\s+)([A-Za-z_][\w$]*)', re.M)
INST_RE = re.compile(r'^(\s*)([A-Za-z_][\w$]*)(\s+(?:#\s*\((?:[^()]|\([^()]*\))*\)\s*)?(?:[A-Za-z_][\w$]*|\\\S+)\s*\()', re.M)
PORT_RE = re.compile(r'^\s*(input|output)\s+(?:wire\s+|reg\s+|logic\s+)?(?:\[(\d+):(\d+)\]\s*)?([A-Za-z_][\w$]*)', re.M)


def die(m):
    sys.exit('fullchip_spad_import.py: ' + m)


def module_text(text, name):
    s = re.search(r'^\s*module\s+%s\s*\(' % re.escape(name), text, re.M)
    if not s:
        die('module %s not found' % name)
    return text[s.start():text.find('endmodule', s.end())]


def header(text, name):
    s = re.search(r'^\s*module\s+%s\s*\(' % re.escape(name), text, re.M)
    if not s:
        die('module %s not found' % name)
    e = text.find(');', s.end())
    return text[s.start():e + 2]


def ports(hdr):
    return {m.group(4): (m.group(1), int(m.group(2)) - int(m.group(3)) + 1 if m.group(2) else 1)
            for m in PORT_RE.finditer(re.sub(r'//[^\n]*', '', hdr))}


def flat_hier(n):   # <x>_<A>_<B>_bits, A < 4, B < 32  ->  <x>_E<A*32+B>_bits
    return re.sub(r'_(\d+)_(\d+)_bits$', lambda m: '_E%d_bits' % (int(m.group(1)) * 32 + int(m.group(2)))
                  if int(m.group(1)) < 4 and int(m.group(2)) < 32 else m.group(0), n)


def flat_chip(n):   # <x>_<K>_0_bits  ->  <x>_E<K>_bits
    return re.sub(r'_(\d+)_0_bits$', lambda m: '_E%d_bits' % int(m.group(1)) if int(m.group(1)) < 128 else m.group(0), n)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--files', nargs='+', required=True)
    ap.add_argument('--keep', nargs='*', default=[], help='modules taken from the chip, not imported')
    ap.add_argument('--top', default='Scratchpad')
    ap.add_argument('--prefix', default='HW_')
    ap.add_argument('--chip-top-file', required=True)
    ap.add_argument('--out-dir', required=True)
    ap.add_argument('--out-filelist', required=True)
    ap.add_argument('--tie-low', default=None,
                    help='regular expression: INPUT ports of the hardened top that the chip no longer has (a chip '
                         'configuration that never drives them, e.g. ex_write_to_spad = false) are tied to zero in '
                         'the wrapper. Every such port must match, or the import refuses.')
    ap.add_argument('--tie-high', default=None,
                    help='the same for INPUT ports the chip holds at 1 (the elaboration removes a port whose every '
                         'driver is the constant 1, e.g. patch 0033: the accumulator write valid): tied to all ones.')
    a = ap.parse_args()
    srcs = []
    for fl in a.files:
        for l in open(fl):
            l = l.strip()
            if l and not l.startswith('#') and l not in srcs:
                srcs.append(l)
    texts, defined = {}, {}
    for f in srcs:
        t = open(f, errors='replace').read()
        names = [m.group(2) for m in MOD_RE.finditer(t)]
        if any(n in a.keep for n in names):
            continue
        for n in names:
            if n in defined and open(defined[n], errors='replace').read() != t:
                die('module %s defined differently in %s and %s' % (n, defined[n], f))
            defined.setdefault(n, f)
        texts[f] = t
    if a.top not in defined:
        die('top %s not in the hardened lists' % a.top)
    os.makedirs(a.out_dir, exist_ok=True)
    out, seen = [], set()
    for f, t in texts.items():
        t = MOD_RE.sub(lambda m: m.group(1) + (a.prefix + m.group(2) if m.group(2) in defined else m.group(2)), t)
        t = INST_RE.sub(lambda m: m.group(1) + (a.prefix + m.group(2) if m.group(2) in defined else m.group(2)) + m.group(3), t)
        o = os.path.join(a.out_dir, a.prefix + os.path.basename(f))
        if o in seen:
            continue
        seen.add(o)
        open(o, 'w').write(t)
        out.append(o)
    # the wrapper: the chip's port header, connections by flattened element index
    # port declarations: in the header for the chip's generated RTL, in the body for the Yosys-written shell
    chip_text = open(a.chip_top_file, errors='replace').read()
    chip_hdr = header(chip_text, a.top)
    ph = ports(module_text(open(defined[a.top], errors='replace').read(), a.top))
    pc = ports(module_text(chip_text, a.top))
    fh = {flat_hier(n): n for n in ph}
    fc = {flat_chip(n): n for n in pc}
    if len(fh) != len(ph) or len(fc) != len(pc):
        die('flattening is not one to one (%d/%d hardened, %d/%d chip)' % (len(fh), len(ph), len(fc), len(pc)))
    tied = []
    if a.tie_low:
        tied = sorted(k for k in set(fh) - set(fc) if re.search(a.tie_low, fh[k]) and ph[fh[k]][0] == 'input')
    tied1 = []
    if a.tie_high:
        tied1 = sorted(k for k in set(fh) - set(fc) - set(tied)
                       if re.search(a.tie_high, fh[k]) and ph[fh[k]][0] == 'input')
    if set(fh) - set(tied) - set(tied1) != set(fc):
        die('ports differ after flattening: hardened only %s, chip only %s'
            % (sorted(set(fh) - set(tied) - set(tied1) - set(fc))[:5], sorted(set(fc) - set(fh))[:5]))
    tie_conns = ['    .%s(%d\'h0)' % (fh[k], ph[fh[k]][1]) for k in tied]
    tie_conns += ['    .%s({%d{1\'b1}})' % (fh[k], ph[fh[k]][1]) for k in tied1]
    tied1_names = [fh[k] for k in tied1]
    for k in tied + tied1:
        del fh[k]
    bad = [k for k in fh if ph[fh[k]] != pc[fc[k]]]
    if bad:
        die('direction or width differs on %d ports, e.g. %s' % (len(bad), bad[:5]))
    conns = ',\n'.join(['    .%s(%s)' % (fh[k], fc[k]) for k in sorted(fh)] + tie_conns)
    w = os.path.join(a.out_dir, a.top + '_wrapper.sv')
    open(w, 'w').write('// Generated by tools/fullchip_spad_import.py: the hardened %s behind the full-chip port names.\n'
                       '// Wires only: element <A>_<B> of the hardened 4x32 vectors is element <A*32+B>_0 of the chip.\n'
                       '%s\n  %s%s hw (\n%s\n  );\nendmodule\n' % (a.top, chip_hdr, a.prefix, a.top, conns))
    out.append(w)
    open(a.out_filelist, 'w').write('\n'.join(out) + '\n')
    print('SPAD IMPORT: %d modules renamed with %s, %d files, wrapper %d ports mapped one to one%s'
          % (len(defined), a.prefix, len(out), len(fh),
             (', %d hardened inputs the chip does not have tied to zero' % len(tied) if tied else '')
             + (', %d tied to one (%s)' % (len(tied1), ' '.join(fh1 for fh1 in tied1_names)) if tied1 else '')))


if __name__ == '__main__':
    main()
