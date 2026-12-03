#!/usr/bin/env python3
"""Put a set of instances of a parent module at half rate on the same clock (patch 0024).

The parent (the Scratchpad) generates the region's enable in Chisel: hr_en = hr_phase | reset, where hr_phase
toggles every cycle, and gates every handshake that crosses between the region and full-rate logic. This tool
does the part Chisel cannot do without forking every library module: it gates every register inside the named
instances.

  1. Closure: the module types of the named instances and everything they instantiate.
  2. Each closure module that holds a register (an `always @(posedge ...)` block, or a child that does) gets an
     input `ce`; every clocked block becomes `always @(posedge clk) if (ce) ...`, and every child gets `.ce (ce)`.
     Reset still needs ce, which is why the parent's enable includes reset.
  3. Each closure module is marked (* keep_hierarchy *), so synthesis keeps its registers under the instance
     path (the timing constraint selects the region's registers by that path; flattening renamed some, 2026-10-22).
  4. The parent's named instances get `.ce (<enable>)`. Any other instance of a gated module type, anywhere in
     the file list, gets `.ce (1'b1)` (the same module at full rate).

Nothing is edited in place: changed files are written to --out-dir and --out-filelist is the input list with
those files substituted. The tool refuses (exit 1) unless the result is structurally complete: every clocked
block in a gated module is gated, every instance of a gated type has exactly one ce connection, no clocked
construct it does not understand (always_ff, negedge) and no module it cannot see (a black box) is inside the
region.

Usage: hr_region.py --filelist in.f --parent Scratchpad --enable hr_en --instances reader,writer,...
                    --out-dir DIR --out-filelist out.f [--manifest region.txt]
"""
import argparse, os, re, sys

TAG = '// half rate (patch 0024)'
MOD_RE = re.compile(r'^\s*module\s+([A-Za-z_][\w$]*)\s*(?:#\s*\(|\()', re.M)
ALWAYS_RE = re.compile(r'always\s+@\(\s*posedge\s+([\w$]+)\s*\)')


def die(msg):
    sys.exit(f'hr_region.py: {msg}')


def split_modules(text):
    """[(name, start, end)] spans of each module ... endmodule in a file."""
    spans = []
    for m in MOD_RE.finditer(text):
        e = text.find('endmodule', m.end())
        if e < 0:
            die(f'module {m.group(1)} has no endmodule')
        spans.append((m.group(1), m.start(), e + len('endmodule')))
    return spans


def instances(body, known):
    """[(type, name, match)] of instantiations of known module types inside a module body."""
    out = []
    for m in re.finditer(r'^(\s*)([A-Za-z_][\w$]*)\s+(?:#\s*\((?:[^()]|\([^()]*\))*\)\s*)?([A-Za-z_][\w$]*|\\\S+)\s*\(', body, re.M):
        if m.group(2) in known:
            out.append((m.group(2), m.group(3), m))
    return out


def add_conn(body, inst_match, value):
    """Insert `.ce (value),` as the first connection of an instance (handles `inst ();` too)."""
    pos = inst_match.end()  # just after the '('
    rest = body[pos:]
    indent = inst_match.group(1) + '  '
    if re.match(r'\s*\)', rest):
        ins = f'\n{indent}.ce ({value})\t{TAG}\n{inst_match.group(1)}'
    else:
        ins = f'\n{indent}.ce ({value}),\t{TAG}'
    return body[:pos] + ins + body[pos:]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--filelist', required=True)
    ap.add_argument('--parent', required=True)
    ap.add_argument('--enable', required=True)
    ap.add_argument('--instances', required=True)
    ap.add_argument('--out-dir', required=True)
    ap.add_argument('--out-filelist', required=True)
    ap.add_argument('--manifest')
    a = ap.parse_args()

    files = [l.strip() for l in open(a.filelist) if l.strip() and not l.strip().startswith('#')]
    text = {}
    where = {}       # module -> file
    for f in files:
        if not re.search(r'\.s?v$', f):
            continue
        t = open(f).read()
        if TAG in t:
            die(f'{f} is already half rate')
        text[f] = t
        for name, s, e in split_modules(t):
            if name in where:
                die(f'module {name} defined twice ({where[name]}, {f})')
            where[name] = f
    known = set(where)

    def body_of(mod):
        f = where[mod]
        for name, s, e in split_modules(text[f]):
            if name == mod:
                return text[f][s:e]
        die(f'lost module {mod}')

    if a.parent not in where:
        die(f'parent {a.parent} not in the file list')
    pbody = body_of(a.parent)
    want = [i for i in a.instances.split(',') if i]
    # Each instance gets its own phase copy and enable, made here in the parent: <enable>_<instance> =
    # phase copy | reset, the copy reset to 0 and toggled every cycle like every phase copy the Chisel makes, so
    # all copies are equal. One register driving the whole region's enable tree (34535 registers) was the
    # critical path (probe wp11); and enables made in Chisel have no load until this tool connects them, so the
    # partition's cleanup deleted them (wp12, 2026-10-22).
    en_of = {i: f'{a.enable}_{i}' for i in want}
    for net in list(en_of.values()) + [f'{a.enable}_phase_{i}' for i in want]:
        if re.search(rf'\b{re.escape(net)}\b', pbody):
            die(f'{net} already exists in {a.parent}')
    if not (re.search(r'\binput\b[^;\n]*\bclock\b', pbody) and re.search(r'\binput\b[^;\n]*\breset\b', pbody)):
        die(f'{a.parent} has no clock and reset inputs to build the enables from')
    pinst = {name: typ for typ, name, _ in instances(pbody, known)}
    missing = [i for i in want if i not in pinst]
    if missing:
        die(f'instances not found in {a.parent}: {missing}')

    # ---- closure, and black boxes inside it
    closure, todo = set(), [pinst[i] for i in want]
    while todo:
        m = todo.pop()
        if m in closure:
            continue
        closure.add(m)
        b = body_of(m)
        for typ, name, _ in instances(b, known):
            todo.append(typ)
        # an instance of a module the file list does not define (a macro, a black box) cannot be gated
        for mm in re.finditer(r'^\s*([A-Za-z_][\w$]*)\s+(?:#\s*\((?:[^()]|\([^()]*\))*\)\s*)?([A-Za-z_][\w$]*)\s*\(\s*$', b, re.M):
            if mm.group(1) not in known and mm.group(1) not in ('module', 'assign', 'always', 'initial', 'if', 'else', 'case', 'function', 'task'):
                die(f'{m} instantiates {mm.group(1)} ({mm.group(2)}), which the file list does not define')
        if re.search(r'\balways_ff\b|\bnegedge\b|always\s+@\([^)]*\bor\b', re.sub(r'//[^\n]*', '', b)):
            die(f'{m} has a clocked construct this tool does not gate (always_ff, negedge or an asynchronous reset)')
        code = re.sub(r'//[^\n]*', '', b)
        other = len(re.findall(r'@\(\s*posedge', code)) - len(ALWAYS_RE.findall(code))
        if other:
            print(f'note: {m} has {other} clocked construct(s) other than always blocks (assertions); left as is')

    # ---- which closure modules hold state (directly or through a child)
    needs = {}
    def holds_state(m, stack=()):
        if m in needs:
            return needs[m]
        b = body_of(m)
        r = bool(ALWAYS_RE.search(b))
        for typ, _, _ in instances(b, known):
            if typ in closure and holds_state(typ, stack + (m,)):
                r = True
        needs[m] = r
        return r
    for m in closure:
        holds_state(m)
    gated = {m for m in closure if needs[m]}

    # ---- rewrite: gated modules (port, blocks, children, keep_hierarchy); every other user of a gated type
    new_body = {}
    for m in sorted(gated):
        b = body_of(m)
        hm = re.match(r'(\s*)module\s+' + re.escape(m) + r'\s*\([ \t]*(//[^\n]*)?\n', b)
        if not hm:
            die(f'{m}: expected an ANSI port list starting on the next line (CIRCT style)')
        b = b[:hm.end()] + f'  input ce,\t{TAG}\n' + b[hm.end():]
        b = re.sub(r'^(\s*)module\s', rf'\1(* keep_hierarchy *)\t{TAG}\n\1module ', b, count=1)
        n_always = len(ALWAYS_RE.findall(b))
        b = ALWAYS_RE.sub(lambda mm: f'{mm.group(0)} if (ce)', b)
        for typ, name, im in reversed(instances(b, known)):
            if typ in gated:
                b = add_conn(b, im, 'ce')
        if len(re.findall(r'always\s+@\(\s*posedge\s+[\w$]+\s*\) if \(ce\)', b)) != n_always:
            die(f'{m}: not every clocked block was gated')
        new_body[m] = b
    for m in sorted(known - gated):
        b = body_of(m)
        users = [(typ, name, im) for typ, name, im in instances(b, known) if typ in gated]
        if not users:
            continue
        for typ, name, im in reversed(users):
            if m in closure:
                die(f'{m} is in the region but holds no state, yet instantiates gated {typ}')  # cannot happen
            val = en_of[name] if (m == a.parent and name in want) else "1'b1"
            b = add_conn(b, im, val)
        if m == a.parent:
            # declarations right after the port list (used by the instances above the logic), logic at the end
            decl = [f'  reg {a.enable}_phase_{i};' for i in want] + [f'  wire {en_of[i]};' for i in want]
            gen = [f'  // ---- half rate (patch 0024): one phase copy and enable per region instance ----']
            for i in want:
                ph, en = f'{a.enable}_phase_{i}', en_of[i]
                gen += [f'  assign {en} = {ph} | reset;',
                        f'  always @(posedge clock) begin if (reset) {ph} <= 1\'b0; else {ph} <= ~{ph}; end']
            gen += ['  // ---- end half rate ----']
            k = b.rindex('endmodule')
            b = b[:k] + '\n'.join(l + f'\t{TAG}' for l in gen) + '\n' + b[k:]
            hdr = re.search(r'\)\s*;[^\n]*\n', b)   # end of the module header (ANSI or not)
            if not hdr:
                die(f'cannot find the end of {m}\'s header')
            b = b[:hdr.end()] + '\n'.join(l + f'\t{TAG}' for l in decl) + '\n' + b[hdr.end():]
        new_body[m] = b

    # ---- structural check on the result: every instance of a gated type has exactly one ce connection
    def final_body(m):
        return new_body.get(m, body_of(m))
    for m in known:
        b = final_body(m)
        for typ, name, im in instances(b, known):
            if typ not in gated:
                continue
            seg = b[im.end():]
            close = re.search(r'\n\s*\);', seg)
            conns = seg[:close.start() if close else len(seg)]
            n = len(re.findall(r'\.ce\s*\(', conns))
            if n != 1:
                die(f'{m}.{name} ({typ}) has {n} ce connections')
    for i in want:
        if needs.get(pinst[i]) is False:
            print(f'note: {i} ({pinst[i]}) holds no state; not gated')

    # ---- write
    os.makedirs(a.out_dir, exist_ok=True)
    changed = {}
    for m, b in new_body.items():
        f = where[m]
        changed.setdefault(f, text[f])
        old = body_of(m)
        if changed[f].count(old) != 1:
            die(f'cannot place the rewrite of {m} in {f}')
        changed[f] = changed[f].replace(old, b)
    out_of = {}
    for f, t in changed.items():
        dst = os.path.join(a.out_dir, os.path.basename(f))
        if dst in out_of.values():
            die(f'two changed files share the name {os.path.basename(f)}')
        open(dst, 'w').write(t)
        out_of[f] = dst
    with open(a.out_filelist, 'w') as fo:
        for f in files:
            fo.write(out_of.get(f, f) + '\n')
    lines = [f'parent {a.parent} enable {a.enable}']
    lines += [f'instance {i} {pinst[i]} enable {en_of[i]}' for i in want]
    lines += [f'module {m} {"gated" if m in gated else "combinational"}' for m in sorted(closure)]
    lines += [f'changed {f} -> {d}' for f, d in sorted(out_of.items())]
    if a.manifest:
        open(a.manifest, 'w').write('\n'.join(lines) + '\n')
    nblk = sum(len(re.findall(r'if \(ce\)', new_body[m])) for m in gated)
    print(f'hr_region: {len(want)} instances, {len(closure)} module types in the region ({len(gated)} gated, '
          f'{nblk} clocked blocks), {len(changed)} files written to {a.out_dir}')


main()
