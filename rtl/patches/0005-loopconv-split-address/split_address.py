#!/usr/bin/env python3
"""Patch 0005 (on top of 0002): split LoopConv's longest command-address expressions across the two
stages of each sub-unit's command pipeline.

Why: at half rate every LoopConv register path has two clocks, but a handful of address fields are
still 1.5-6% too long: each is  sel ? (t1 + t2 + ...) : (u1 + u2 + ...)  where the terms are chains
of 16-bit multiplies. They are computed entirely in front of stage 0 of `command_p`, while the path
from stage 0 to stage 1 is empty (and, at half rate, also has two clocks). This moves the mux and
the additions behind stage 0: stage 0 captures every term (and the select), stage 1 is loaded from
the recombined sum. Stage 1 holds exactly what it held before, loaded on the same cycles.

Every captured term is declared at exactly the width Verilog evaluates it at in the original
expression (context-determined width), so the recombined sum is bit-identical;
proofs/comb_equiv.sh proves that formally for every split field.

Usage: split_address.py <rtl root> Unit:field [Unit:field ...]   (field = the io_in_bits_ suffix)
"""
import re, sys, os

TAG = '// patch 0005 (split address)'
def die(m): sys.exit(f'split_address.py: {m}')

# ---------------------------------------------------------------- a small Verilog expression parser
TOK = re.compile(r"\s*(?:(\d+'[hdbo][0-9a-fA-F_xXzZ]+)|(\d+)|([A-Za-z_]\w*)|(<<|>>|<=|>=|==|!=|&&|\|\||[?:+\-*/%<>&|^~!{}()\[\],]))")
def tokenize(s):
    out, i = [], 0
    while i < len(s):
        m = TOK.match(s, i)
        if not m or m.end() == i:
            if s[i:].strip() == '': break
            die(f'cannot tokenize at: {s[i:i+30]!r}')
        for k, g in enumerate(m.groups()):
            if g is not None: out.append((('lit', 'num', 'id', 'op')[k], g)); break
        i = m.end()
    return out

BIN = [('||',), ('&&',), ('|',), ('^',), ('&',), ('==', '!='), ('<', '<=', '>', '>='), ('<<', '>>'), ('+', '-'), ('*', '/', '%')]
class P:
    def __init__(s, toks): s.t, s.i = toks, 0
    def peek(s): return s.t[s.i][1] if s.i < len(s.t) else None
    def take(s, v=None):
        tk = s.t[s.i]
        if v is not None and tk[1] != v: die(f'expected {v}, got {tk[1]}')
        s.i += 1; return tk
    def expr(s):
        c = s.binary(0)
        if s.peek() == '?':
            s.take('?'); a = s.expr(); s.take(':'); b = s.expr()
            return ('?:', c, a, b)
        return c
    def binary(s, lvl):
        if lvl == len(BIN): return s.unary()
        l = s.binary(lvl + 1)
        while s.peek() in BIN[lvl]:
            op = s.take()[1]; r = s.binary(lvl + 1); l = ('bin', op, l, r)
        return l
    def unary(s):
        if s.peek() in ('~', '!', '-', '&', '|', '^'):
            op = s.take()[1]; return ('un', op, s.unary())
        return s.postfix(s.primary())
    def postfix(s, n):
        while s.peek() == '[':
            s.take('['); hi = s.expr()
            if s.peek() == ':':
                s.take(':'); lo = s.expr(); s.take(']'); n = ('sel', n, hi, lo)
            else:
                s.take(']'); n = ('sel', n, hi, hi)
        return n
    def primary(s):
        k, v = s.t[s.i]
        if v == '(':
            s.take('('); e = s.expr(); s.take(')'); return ('par', e)
        if v == '{':
            s.take('{'); first = s.expr()
            if s.peek() == '{':                      # replication {N{x}}
                s.take('{'); x = s.expr(); s.take('}'); s.take('}'); return ('rep', first, x)
            items = [first]
            while s.peek() == ',':
                s.take(','); items.append(s.expr())
            s.take('}'); return ('cat', items)
        s.i += 1
        if k == 'lit': return ('lit', v)
        if k == 'num': return ('num', v)
        if k == 'id': return ('id', v)
        die(f'unexpected token {v}')

def const(n):
    if n[0] == 'num': return int(n[1])
    if n[0] == 'lit':
        w, r = n[1].split("'"); base = {'h': 16, 'd': 10, 'b': 2, 'o': 8}[r[0]]
        return int(r[1:].replace('_', ''), base)
    if n[0] == 'par': return const(n[1])
    die(f'not a constant: {n}')

class W:
    """Verilog (IEEE 1364) expression widths."""
    def __init__(s, decl): s.decl = decl
    def self_w(s, n):
        t = n[0]
        if t == 'id': return s.decl[n[1]]
        if t == 'lit': return int(n[1].split("'")[0])
        if t == 'num': return 32
        if t == 'par': return s.self_w(n[1])
        if t == 'cat': return sum(s.self_w(x) for x in n[1])
        if t == 'rep': return const(n[1]) * s.self_w(n[2])
        if t == 'sel': return const(n[2]) - const(n[3]) + 1
        if t == '?:': return max(s.self_w(n[2]), s.self_w(n[3]))
        if t == 'un': return 1 if n[1] in ('!', '&', '|', '^') else s.self_w(n[2])
        op = n[1]
        if op in ('==', '!=', '<', '<=', '>', '>=', '&&', '||'): return 1
        if op in ('<<', '>>'): return s.self_w(n[2])
        return max(s.self_w(n[2]), s.self_w(n[3]))

def emit(n):
    t = n[0]
    if t in ('id', 'lit', 'num'): return n[1]
    if t == 'par': return '(' + emit(n[1]) + ')'
    if t == 'cat': return '{' + ', '.join(emit(x) for x in n[1]) + '}'
    if t == 'rep': return '{' + emit(n[1]) + '{' + emit(n[2]) + '}}'
    if t == 'sel': return emit(n[1]) + '[' + emit(n[2]) + (':' + emit(n[3]) if n[2] is not n[3] else '') + ']'
    if t == '?:': return emit(n[1]) + ' ? ' + emit(n[2]) + ' : ' + emit(n[3])
    if t == 'un': return n[1] + emit(n[2])
    # binary: parenthesize children that bind looser, as CIRCT would have
    return f'{wrap(n[2], n[1], False)} {n[1]} {wrap(n[3], n[1], True)}'
def lvl(op):
    for i, g in enumerate(BIN):
        if op in g: return i
def wrap(c, op, right):
    s = emit(c)
    if c[0] == '?:' or (c[0] == 'bin' and (lvl(c[1]) < lvl(op) or (right and lvl(c[1]) == lvl(op)))):
        return '(' + s + ')'
    return s

# ---------------------------------------------------------------- the split
def split(expr_s, decl, prefix):
    """Return (terms, new_expr): terms = [(name, width, expr_text)] captured at stage 0;
    new_expr rebuilds the value from them. The rebuild walks only the mux / add / subtract /
    concatenation skeleton; everything below it (products, counters, named values) is a term,
    captured at the width Verilog evaluates it at in that position."""
    tree = P(tokenize(expr_s)).expr()
    w = W(decl); terms = []; seen = {}
    def cap(n, ctx):
        if n[0] in ('lit', 'num'): return n
        width = max(ctx, w.self_w(n)); text = emit(n)
        if (width, text) in seen: return ('id', seen[(width, text)])   # same value, captured once
        name = f'{prefix}_t{len(terms)}'
        terms.append((name, width, text)); seen[(width, text)] = name
        decl[name] = width
        return ('id', name)
    def walk(n, ctx):
        t = n[0]
        if t == 'par': return ('par', walk(n[1], max(ctx, w.self_w(n[1]))))
        if t == '?:':
            e = max(ctx, w.self_w(n))
            return ('?:', cap(n[1], w.self_w(n[1])), walk(n[2], e), walk(n[3], e))
        if t == 'bin' and n[1] in ('+', '-'):
            e = max(ctx, w.self_w(n))
            return ('bin', n[1], walk(n[2], e), walk(n[3], e))
        if t == 'cat':
            return ('cat', [walk(x, w.self_w(x)) for x in n[1]])
        return cap(n, ctx)
    new = walk(tree, 0)
    return terms, emit(new)

def main():
    root = sys.argv[1]; loop = os.path.join(root, 'soc/gemmini/loop')
    by_unit = {}
    for a in sys.argv[2:]:
        u, f = a.split(':'); by_unit.setdefault(u, []).append(f)
    for unit, fields in by_unit.items():
        up = os.path.join(loop, unit + '.sv'); text = open(up).read()
        if TAG in text: die(f'{unit} already split')
        inst = re.search(r'^\s*(Pipeline_\d+)\s+command_p\s*\(', text, re.M)
        pname = inst.group(1); pp = os.path.join(loop, pname + '.sv'); ptext = open(pp).read()
        code = '\n'.join(l.split('//')[0] for l in text.splitlines())
        decl = {}
        for m in re.finditer(r'^\s*(?:input|output|wire|reg)\s+(?:\[(\d+):(\d+)\])?\s*(\w+)', code, re.M):
            decl[m.group(3)] = (int(m.group(1)) - int(m.group(2)) + 1) if m.group(1) else 1
        body = code[code.index('\n);') + 3:]
        ready = re.search(r'\.io_in_ready\s*\((\w+)\)', body).group(1)
        valid = re.search(r'\.io_in_valid\s*\((.*?)\),?\s*$', body, re.M).group(1)
        new_lines = [f'  // ---- {TAG}: command_p stage 0 captures the address terms; the sums run after it ----',
                     f'  wire hr_s0_load = {ready} & ({valid});   // command_p loads stage 0 exactly then']
        caps = []
        for f in fields:
            m = re.search(rf'\.io_in_bits_{f}\s*\((.*)\),?\s*$', body, re.M)
            if not m: die(f'{unit}: no io_in_bits_{f}')
            terms, new = split(m.group(1), decl, f'{f}_s0')
            for name, width, e in terms:
                new_lines.append(f'  wire [{width-1}:0] {name}_d = {e};')
                new_lines.append(f'  reg  [{width-1}:0] {name};')
                caps.append(name)
            new_lines.append(f'  wire [{decl["_command_p_io_out_bits_" + f] - 1}:0] {f}_s1_next = {new};')
            # instance: stage 1 of this field now comes from the recombined sum
            text = re.sub(rf'^(\s*)\.io_in_bits_{f}(\s*)\((.*)\),(.*)$',
                          rf'\1.io_mid_bits_{f}\2({f}_s1_next),\t{TAG}', text, count=1, flags=re.M)
            # pipeline: drop the stage-0 register of this field, load stage 1 from the new input
            ptext = re.sub(rf'^(\s*input\s+(\[[^\]]+\])?\s*)io_in_bits_{f},', rf'\1io_mid_bits_{f},', ptext, count=1, flags=re.M)
            ptext = re.sub(rf'^\s*reg\s+(\[[^\]]+\])?\s*stages_0_{f};.*\n', '', ptext, flags=re.M)
            ptext = re.sub(rf'^\s*stages_0_{f}\s*<=\s*io_in_bits_{f};.*\n', '', ptext, flags=re.M)
            ptext = re.sub(rf'^\s*stages_0_{f}\s*=.*\n', '', ptext, flags=re.M)
            ptext, k = re.subn(rf'(stages_1_{f}\s*<=\s*)stages_0_{f};', rf'\1io_mid_bits_{f};\t{TAG}', ptext)
            if k != 1: die(f'{pname}: stage 1 of {f} not found')
        new_lines.append('  always @(posedge clock) if (ce) begin\t// half rate, like every register here')
        new_lines.append('    if (hr_s0_load) begin')
        new_lines += [f'      {c} <= {c}_d;' for c in caps]
        new_lines += ['    end', '  end', f'  // ---- end {TAG} ----']
        anchor = re.search(rf'^\s*{pname}\s+command_p\s*\(', text, re.M)
        text = text[:anchor.start()] + '\n'.join(new_lines) + '\n' + text[anchor.start():]
        open(up, 'w').write(text); open(pp, 'w').write(ptext)
        print(f'{unit}: split {", ".join(fields)} ({len(caps)} captured terms, {sum(decl[c] for c in caps)} bits)')

main()
