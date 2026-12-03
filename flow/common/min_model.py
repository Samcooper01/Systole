#!/usr/bin/env python3
# 2026-11-17: companion of min_model.tcl. A macro library written by OpenSTA's write_timing_model carries only the
# latest clock-to-output and input-to-output delays. This script builds the matching minimum-analysis library: a copy
# of the maximum library, line for line, in which every such delay table is lowered by (latest - earliest) measured on
# the block's database. Read it at the parent with:  read_liberty <max>;  read_liberty -min <min>
#   ftin <lib>                          inputs that have an input-to-output arc, one per line
#   sdc <in.sdc> <out.sdc>              constraint file without port delays, port loads, derating, source latency
#   gen <max.lib> <table.tsv> <min.lib> [tolerance_ps]
#   transplant <max_a> <min_a> <max_b> <min_b>   same edit on a renamed copy (b) of library a, by line position
import sys, re, os, collections

def arcs(lines):
    """yield (line index, pin, direction, related pin, timing type, table name) for every values() line"""
    pin = direction = rel = typ = tab = None
    for i, l in enumerate(lines):
        m = re.match(r'\s*pin\s*\("(.*)"\)\s*\{', l)
        if m: pin, direction, rel, typ, tab = m.group(1), None, None, None, None; continue
        m = re.match(r'\s*direction\s*:\s*(\w+)', l)
        if m: direction = m.group(1); continue
        if re.match(r'\s*timing\s*\(\s*\)\s*\{', l): rel = typ = tab = None; continue
        m = re.match(r'\s*related_pin\s*:\s*"(.*)"', l)
        if m: rel = m.group(1); continue
        m = re.match(r'\s*timing_type\s*:\s*(\w+)', l)
        if m: typ = m.group(1); continue
        m = re.match(r'\s*(\w+)\s*\(\w+\)\s*\{', l)
        if m: tab = m.group(1); continue
        if 'values(' in l and pin: yield i, pin, direction, rel, typ, tab

def vals(l): return [float(x) for x in re.search(r'values\("(.*)"\)', l).group(1).split(',')]

def pin_caps(lines):
    """pin -> capacitance attribute (for an output: the capacitance of the output net inside the block)"""
    caps, pin = {}, None
    for l in lines:
        m = re.match(r'\s*pin\s*\("(.*)"\)\s*\{', l)
        if m: pin = m.group(1); continue
        m = re.match(r'\s*capacitance\s*:\s*([-0-9.eE+]+)', l)
        if m and pin and pin not in caps: caps[pin] = float(m.group(1))
    return caps

def at_load(lines, i, load):
    """the table of values() line i, read at a load (linear between and beyond the points of the index_1 line above it)"""
    v = vals(lines[i]); m = re.search(r'index_1\s*\("(.*)"\)', lines[i - 1])
    if not m or len(v) < 2: return v[0]
    x = [float(t) for t in m.group(1).split(',')]
    k = max(0, min(len(x) - 2, sum(1 for t in x[1:-1] if t <= load)))
    return v[k] + (v[k + 1] - v[k]) * (load - x[k]) / (x[k + 1] - x[k])

def cmd_ftin(lib):
    seen = collections.OrderedDict()
    for i, pin, d, rel, typ, tab in arcs(open(lib).read().split('\n')):
        if typ == 'combinational' and tab in ('cell_rise', 'cell_fall'): seen[rel] = 1
    print('\n'.join(seen))

def cmd_sdc(src, dst):
    drop = re.compile(r'\s*(set_input_delay|set_output_delay|set_load|set_timing_derate|set_clock_latency)\b')
    out, buf, n = [], '', 0
    for l in open(src):
        buf += l
        if l.rstrip('\n').endswith('\\'): continue
        if drop.match(buf): n += 1
        else: out.append(buf)
        buf = ''
    open(dst, 'w').write(''.join(out) + buf)
    print('MINMODEL sdc: dropped %d commands' % n)

def cmd_gen(maxlib, tsv, minlib, tol=40.0):
    C, F = {}, {}
    for l in open(tsv):
        t = l.rstrip('\n').split('\t')
        if t[0] == 'C': C[t[1]] = dict(rise=(t[2], t[3]), fall=(t[4], t[5]))
        elif t[0] == 'F': F[(t[1], t[2], t[3])] = (t[4], t[5])
    lines = open(maxlib).read().split('\n'); caps = pin_caps(lines)
    n = collections.Counter(); miss = []; gap = []; width = collections.defaultdict(list)
    # MM_ALLOW_MISSING: inputs whose unmeasured input-to-output arcs are accepted. The writer exports an arc from an
    # input to an output even when the block's constraints declare that path false (it reads arrivals at the output,
    # where a false path that ends there is not yet pruned); the measurement honours the false path and finds
    # nothing. Such an arc keeps its maximum value here and must not be timed by the parent either: name it, do not
    # hide it.
    allow = set(os.environ.get('MM_ALLOW_MISSING', '').split()); acc = collections.Counter()
    for i, pin, d, rel, typ, tab in arcs(lines):
        if tab not in ('cell_rise', 'cell_fall') or typ not in ('rising_edge', 'falling_edge', 'combinational'): continue
        if typ == 'falling_edge': sys.exit('MINMODEL STOP: falling-edge launch on %s is not handled' % pin)
        rf = 'rise' if tab == 'cell_rise' else 'fall'
        m = C.get(pin, {}).get(rf) if typ == 'rising_edge' else F.get((rel, pin, rf))
        kind = 'clock' if typ == 'rising_edge' else 'input'
        if (not m or 'NA' in m) and kind == 'input' and rel in allow: n['input not timed (accepted)'] += 1; acc[rel] += 1; continue
        if not m or 'NA' in m: n[kind + ' missing'] += 1; miss.append((kind, rel, pin, rf)); continue
        late, early = float(m[0]), float(m[1]); v = vals(lines[i])
        # (2026-11-17) an input is measured with a +-100000 ps offset on single-precision arrivals, so a pure
        # feedthrough can read 0.01 ps earlier than its latest in reverse (PE_256, PTW, the debug module). Up to
        # 0.05 ps is that rounding and is clamped; more is a real inconsistency and stops.
        if early > late + 0.05: sys.exit('MINMODEL STOP: earliest above latest on %s %s' % (pin, rf))
        early = min(early, late)
        # The writer's table is  arrival - driver delay(capacitance of the output net inside the block) + driver
        # delay(load), on a total-capacitance axis, and the output pin carries that inside capacitance as its
        # capacitance attribute; a parent adds the attribute to its own load before the lookup. So the value to hold
        # against the measured latest arrival is the table read at the pin's own capacitance, not its first value
        # (which is the delay of a driver that has lost its internal wire: up to 50 ps lower on the accumulator).
        gap.append((at_load(lines, i, caps.get(pin, 0.0)) - late, kind, rel, pin, rf)); width[kind].append(late - early)
        new = ','.join('%.5f' % (x - (late - early)) for x in v)
        lines[i] = re.sub(r'values\(".*"\)', lambda _: 'values("' + new + '")', lines[i]); n[kind + ' lowered'] += 1
    open(minlib, 'w').write('\n'.join(lines))
    for k in sorted(n): print('MINMODEL %-16s %d' % (k, n[k]))
    for k, w in sorted(width.items()):
        w.sort(); print('MINMODEL %s arcs, latest - earliest (ps): min %.1f median %.1f max %.1f' % (k, w[0], w[len(w) // 2], w[-1]))
    if gap:
        g = sorted(gap); bad = [x for x in g if abs(x[0]) > tol]
        print('MINMODEL library at the pin capacitance - measured latest (ps): min %.1f median %.1f max %.1f; beyond %.0f ps: %d'
              % (g[0][0], g[len(g) // 2][0], g[-1][0], tol, len(bad)))
        for x in bad[:8]: print('MINMODEL   off by %.1f: %s %s -> %s %s' % x)
    for r in sorted(acc): print('MINMODEL   accepted, not lowered: %d arcs from %s (false in the block constraints: the parent must not time them)' % (acc[r], r))
    for x in miss[:8]: print('MINMODEL   missing: %s %s -> %s %s' % x)
    if miss or (gap and bad): sys.exit('MINMODEL NOT CLEAN: %s' % minlib)
    print('MINMODEL WRITTEN %s' % minlib)

def cmd_transplant(max_a, min_a, max_b, min_b):
    a, m, b = [open(f).read().split('\n') for f in (max_a, min_a, max_b)]
    if not len(a) == len(m) == len(b): sys.exit('MINMODEL STOP: line counts differ %d %d %d' % (len(a), len(m), len(b)))
    n = 0
    for i in range(len(a)):
        if a[i] != m[i]:
            if a[i] != b[i]: sys.exit('MINMODEL STOP: line %d differs between the two maximum libraries' % (i + 1))
            b[i] = m[i]; n += 1
    open(min_b, 'w').write('\n'.join(b)); print('MINMODEL transplanted %d lines into %s' % (n, min_b))

if __name__ == '__main__':
    c, a = sys.argv[1], sys.argv[2:]
    if c == 'ftin': cmd_ftin(*a)
    elif c == 'sdc': cmd_sdc(*a)
    elif c == 'gen': cmd_gen(a[0], a[1], a[2], *(float(x) for x in a[3:]))
    elif c == 'transplant': cmd_transplant(*a)
    else: sys.exit('unknown command ' + c)
