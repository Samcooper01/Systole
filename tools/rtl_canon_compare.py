#!/usr/bin/env python3
"""Compare two Verilog/SystemVerilog sources of the same top module for identical logic.

Generated RTL (Register Transfer Level) renumbers modules between elaborations (RecFNToRecFN_8064 in one,
RecFNToRecFN_7682 in the next) and carries source-locator comments whose line numbers move with every Scala
edit. Neither changes the hardware. This tool gives every module a canonical hash: its text with comments and
whitespace removed, its own name replaced by a placeholder, and every instantiated module's name replaced by
that module's hash (recursively). Two tops with the same hash are textually identical hierarchies up to
module names and comments. A different hash means the text differs somewhere; the tool lists the modules
whose hashes differ, so a person can read the difference (a different hash is not proof of different logic).

  rtl_canon_compare.py --old <files.f or dir> --new <files.f or dir> --top <module> [--top-new <module>]
                       [--old-extra file ...] [--new-extra file ...]

Exit code 0 when the tops match, 1 when they differ, 2 on a usage or parse problem.
"""
import argparse, hashlib, os, re, sys

MOD_RE = re.compile(r'^\s*module\s+([A-Za-z_][A-Za-z0-9_$]*)\b(.*?)^\s*endmodule\b', re.S | re.M)


def strip_comments(t):
    t = re.sub(r'/\*.*?\*/', ' ', t, flags=re.S)
    t = re.sub(r'//[^\n]*', ' ', t)
    t = re.sub(r'"(?:[^"\\\n]|\\.)*"', '""', t)  # string literals (assertion messages name Scala files)
    return t


def list_files(src):
    if os.path.isdir(src):
        return sorted(os.path.join(src, f) for f in os.listdir(src) if f.endswith(('.v', '.sv')))
    if src.endswith(('.v', '.sv')):
        return [src]
    out = []
    for line in open(src):
        line = line.strip()
        if line and not line.startswith(('#', '//', '+', '-')):
            out.append(line)
    return out


MISSING, FILE_OF = [], {}


def load(files):
    mods = {}
    for f in files:
        if not os.path.isfile(f):
            MISSING.append(f)
            continue
        t = strip_comments(open(f, errors='replace').read())
        for m in MOD_RE.finditer(t):
            mods[m.group(1)] = m.group(2)
            FILE_OF[m.group(1)] = f
    return mods


def refs(mods):
    r = set()
    for b in mods.values():
        r.update(re.split(r'(\W)', b))
    return r


def drop_one_sided_blackboxes(old, new, keep=()):
    # a module referenced by the same name on both sides but defined on one side only is a black box
    # (an SRAM (Static Random Access Memory) model, a sim-only helper): treat it as a leaf on both
    ro, rn = refs(old), refs(new)
    for name in [n for n in new if n not in old and n in ro and n not in keep]:
        del new[name]
    for name in [n for n in old if n not in new and n in rn and n not in keep]:
        del old[name]


def hasher(mods):
    memo, active = {}, set()

    def h(name):
        if name in memo:
            return memo[name]
        if name in active:  # recursion cannot happen in Verilog; guard anyway
            return 'CYCLE'
        active.add(name)
        body = mods[name]
        toks = []
        for tok in re.split(r'(\W)', body):
            if tok in mods and tok != name:
                toks.append('M' + h(tok))
            elif tok == name:
                toks.append('SELF')
            else:
                toks.append(tok)
        text = re.sub(r'\s+', ' ', ''.join(toks)).strip()
        d = hashlib.sha256(text.encode()).hexdigest()[:16]
        memo[name] = d
        active.discard(name)
        return d
    return h


def children(mods, name):
    body = mods[name]
    return sorted({tok for tok in re.split(r'(\W)', body) if tok in mods and tok != name})


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--old', required=True)
    ap.add_argument('--new', required=True)
    ap.add_argument('--top', required=True)
    ap.add_argument('--top-new')
    ap.add_argument('--old-extra', nargs='*', default=[])
    ap.add_argument('--new-extra', nargs='*', default=[])
    ap.add_argument('--list-new', action='store_true', help='print the files of the new hierarchy and stop')
    a = ap.parse_args()
    old = load(list_files(a.old) + a.old_extra)
    new = load(list_files(a.new) + a.new_extra)
    tn = a.top_new or a.top
    drop_one_sided_blackboxes(old, new, keep=(a.top, tn))
    if MISSING:
        print('CANON MISSING FILES: %d, e.g. %s' % (len(MISSING), MISSING[:3]))
    if a.list_new:
        for m in sorted(set(_walk(new, tn))):
            print('FILE ' + FILE_OF.get(m, '?'))
        sys.exit(0)
    if a.top not in old or tn not in new:
        print('CANON PARSE: top %s in old: %s, top %s in new: %s' % (a.top, a.top in old, tn, tn in new))
        sys.exit(2)
    ho, hn = hasher(old), hasher(new)
    if ho(a.top) == hn(tn):
        n = len(set(_walk(old, a.top)))
        print('CANON SAME: %s (%d modules in the hierarchy)' % (a.top, n))
        sys.exit(0)
    # descend: report the deepest modules whose hash differs while their children all match
    diffs, seen = [], set()

    def desc(o, n):
        if (o, n) in seen:
            return
        seen.add((o, n))
        co, cn = children(old, o), children(new, n)
        bo = {ho(c): c for c in co}
        bn = {hn(c): c for c in cn}
        unmatched_o = [bo[k] for k in bo if k not in bn]
        unmatched_n = [bn[k] for k in bn if k not in bo]
        co_un, cn_un = list(unmatched_o), list(unmatched_n)
        # pair unmatched children by stripped name (Foo_123 -> Foo)
        base = lambda s: re.sub(r'_\d+$', '', s)
        for c in unmatched_o:
            cands = [d for d in unmatched_n if base(d) == base(c)]
            if len(cands) == 1:
                desc(c, cands[0])
                unmatched_n.remove(cands[0])
            else:
                diffs.append('only-in-old child %s of %s' % (c, o))
        for d in unmatched_n:
            diffs.append('only-in-new child %s of %s' % (d, n))
        if not co_un and not cn_un:
            diffs.append('body of %s (old) vs %s (new)' % (o, n))
    desc(a.top, tn)
    print('CANON DIFFER: %s; %d spots' % (a.top, len(diffs)))
    for d in diffs[:40]:
        print('  ' + d)
    sys.exit(1)


def _walk(mods, name, seen=None):
    seen = set() if seen is None else seen
    if name in seen:
        return
    seen.add(name)
    yield name
    for c in children(mods, name):
        yield from _walk(mods, c, seen)


if __name__ == '__main__':
    main()
