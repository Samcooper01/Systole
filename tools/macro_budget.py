#!/usr/bin/env python3
"""Per-pin timing budgets for a hard macro, split with its parent (2026-10-23, the accumulator macro).

The accumulator macro was built with one flat boundary constraint (input delay 70 ps, output delay 30 ps against
an ideal clock at its port) while its registers clock about 850 ps after the port: its input paths got almost two
periods and its outputs were never really checked. The parent (the Scratchpad shell) then failed on exactly those
pins. A budget gives each pin one number that both sides are held to:

  input pin:  D = latest data arrival at the pin, after the clock edge at the macro's clock pin. The parent must
              deliver by D; the macro must capture anything arriving by D (its constraint: set_input_delay -max D).
  output pin: O = output delay. The macro must drive the pin by period - O after its clock pin's edge; the parent
              must capture anything arriving by then (macro constraint: set_output_delay -max O).

Choice per pin (slow corner, where the parent was measured; larger D or O is harder for the macro):
  ordinary pins:   D = max(D_old, D_parent + margin)    O = max(O_old, O_parent + margin)
                   (D_old, O_old: what the previous macro met, read from its timing model; D_parent, O_parent: what
                   the parent needs, measured on the parent's clock-tree database. The macro must be no worse than
                   before, and better wherever the parent needs it.)
  registered pins: D = max(T + L - reg_in, D_parent + margin)   O = max(T - L - reg_out, O_parent + margin)
                   (pins of interfaces registered at the boundary by patch 0025: the macro promises reg_in from the
                   pin to a register and reg_out from a register to the pin; L is its internal clock latency.)

Outputs: the macro's per-pin constraint file (Tcl, sourced after its block constraints) and the budgeted timing
models for the parent (the given models with each pin's setup or clock-to-output arcs moved to the budget; other
corners move by the slow-corner shift times a corner factor). Hold arcs are kept.

Two-cycle input pins (--multicycle, the half-rate data pins of rtl/patches/half_rate/hr_macro_pins.py: the parent's
constraint gives them two periods, and the macro uses their data only under a valid held for both): every formula
above uses 2T for them, and the macro's constraint file carries the same exception.

Usage: macro_budget.py --measured acc_budget_ss.txt --regpins pins.txt --lib-ss in_ss.lib --lib-tt in_tt.lib
         --lib-ff in_ff.lib --out-dir DIR [--period 900] [--latency 851.7] [--margin 30] [--reg-in 150] [--reg-out 150]
"""
import argparse, math, os, re

def lib_pins(text):
    """pin name -> (start, end) offsets of its pin(...) { ... } block (bus members included)."""
    out = {}
    for m in re.finditer(r'^\s*pin\("([^"]+)"\)\s*\{', text, re.M):
        i = m.end(); depth = 1
        while depth:
            c = text[i]
            if c == '{': depth += 1
            elif c == '}': depth -= 1
            i += 1
        out[m.group(1)] = (m.start(), i)
    return out

def arc_blocks(block, ttype):
    """(start, end) of each timing() group in a pin block with the given timing_type."""
    res = []
    for m in re.finditer(r'timing\(\)\s*\{', block):
        i = m.end(); depth = 1
        while depth:
            c = block[i]
            if c == '{': depth += 1
            elif c == '}': depth -= 1
            i += 1
        if re.search(r'timing_type\s*:\s*' + ttype + r'\s*;', block[m.start():i]): res.append((m.start(), i))
    return res

def values_in(group, kinds):
    """all numbers of the values(...) lines under the named tables (e.g. rise_constraint, cell_fall)."""
    vals = []
    for k in kinds:
        for m in re.finditer(k + r'\([^)]*\)\s*\{(.*?)\}', group, re.S):
            v = re.search(r'values\("([^"]*)"\)', m.group(1))
            if v: vals.append([float(x) for x in v.group(1).split(',')])
    return vals

def shift_values(group, kinds, delta):
    def fix(m):
        inner = m.group(2)
        inner = re.sub(r'values\("([^"]*)"\)',
                       lambda v: 'values("' + ','.join('%.5f' % (float(x) + delta) for x in v.group(1).split(',')) + '")', inner)
        return m.group(1) + inner + '}'
    for k in kinds:
        group = re.sub('(' + k + r'\([^)]*\)\s*\{)(.*?)\}', fix, group, flags=re.S)
    return group

SETUP = ['rise_constraint', 'fall_constraint']
DELAY = ['cell_rise', 'cell_fall']

def old_arc(text, span, direction):
    """slow-corner reference: input -> max setup constraint; output -> max clock-to-output at the second load point."""
    blk = text[span[0]:span[1]]
    if direction == 'input':
        a = arc_blocks(blk, 'setup_rising')
        if not a: return None
        v = values_in(blk[a[0][0]:a[0][1]], SETUP)
        return max(max(x) for x in v) if v else None
    a = arc_blocks(blk, 'rising_edge')
    if not a: return None
    v = values_in(blk[a[0][0]:a[0][1]], DELAY)
    return max(x[1] if len(x) > 1 else x[0] for x in v) if v else None

def rewrite(text, pins, shifts):
    """apply per-pin shifts (pin -> (direction, delta)) to the setup or clock-to-output arcs; returns new text."""
    edits = []
    for p, (d, delta) in shifts.items():
        if p not in pins or abs(delta) < 1e-6: continue
        s, e = pins[p]; blk = text[s:e]
        ttype, kinds = ('setup_rising', SETUP) if d == 'input' else ('rising_edge', DELAY)
        for a0, a1 in reversed(arc_blocks(blk, ttype)):
            blk = blk[:a0] + shift_values(blk[a0:a1], kinds, delta) + blk[a1:]
        edits.append((s, e, blk))
    for s, e, blk in sorted(edits, reverse=True):
        text = text[:s] + blk + text[e:]
    return text

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--measured', required=True); ap.add_argument('--regpins', required=True)
    ap.add_argument('--lib-ss', required=True); ap.add_argument('--lib-tt', required=True); ap.add_argument('--lib-ff', required=True)
    ap.add_argument('--out-dir', required=True); ap.add_argument('--multicycle', default=None)
    ap.add_argument('--period', type=float, default=900.0); ap.add_argument('--latency', type=float, default=851.7)
    ap.add_argument('--margin', type=float, default=30.0)
    ap.add_argument('--reg-in', type=float, default=150.0); ap.add_argument('--reg-out', type=float, default=150.0)
    # --reg-base-only (2026-10-23): registered pins get the macro's promise only (base), never the parent's larger need;
    # for the macro's own constraints, so its repair is not handed a target no layout can meet (the parent fixes its side)
    ap.add_argument('--reg-base-only', action='store_true')
    ap.add_argument('--tt-factor', type=float, default=0.73); ap.add_argument('--ff-factor', type=float, default=0.55)
    a = ap.parse_args()
    T, L, M = a.period, a.latency, a.margin
    regs = set(l.strip() for l in open(a.regpins) if l.strip() and not l.startswith('#'))
    mc = set(l.strip() for l in open(a.multicycle) if l.strip() and not l.startswith('#')) if a.multicycle else set()
    def per(p): return 2 * T if re.sub(r'\[\d+\]$', '', p) in mc else T
    # (registered and two-cycle lists hold port names; a bus pin is 'name[i]': match by its base name. The first version
    # matched registered pins by full bit name, so every registered BUS pin was budgeted as an ordinary pin, 2026-10-23)
    def isreg(p): return re.sub(r'\[\d+\]$', '', p) in regs
    meas = {}
    for l in open(a.measured):
        if l.startswith('#'): continue
        f = l.split()
        try: v = float(f[2])
        except ValueError: continue
        if math.isfinite(v) and abs(v) < 1e5: meas[f[0]] = (f[1], v)
    ss = open(a.lib_ss).read(); pins_ss = lib_pins(ss)
    budget, shift_ss, short = {}, {}, []
    for p, (d, v) in sorted(meas.items()):
        if p not in pins_ss: continue
        ref = old_arc(ss, pins_ss[p], d)
        if ref is None: continue
        if d == 'input':
            P = per(p)
            old = P - ref                                    # D the old macro met (setup ref before the edge)
            need = v + M
            base = (P + L - a.reg_in) if isreg(p) else old
            D = base if (isreg(p) and a.reg_base_only) else max(base, need)
            budget[p] = ('input', D, old, need)
            shift_ss[p] = ('input', (P - D) - ref)           # new setup = P - D
            if isreg(p) and need > base: short.append((p, 'input', need - base))
        else:
            old = T - ref                                    # O the old macro met (clock-to-output ref)
            need = v + M
            base = (T - L - a.reg_out) if isreg(p) else old
            O = base if (isreg(p) and a.reg_base_only) else max(base, need)
            budget[p] = ('output', O, old, need)
            shift_ss[p] = ('output', (T - O) - ref)          # new clock-to-output = T - O
            if isreg(p) and need > base: short.append((p, 'output', need - base))
    os.makedirs(a.out_dir, exist_ok=True)
    with open(os.path.join(a.out_dir, 'macro_budget.sdc'), 'w') as fo:
        fo.write('# per-pin budgets (tools/macro_budget.py): period %.0f ps, internal latency %.1f ps, margin %.0f ps,\n'
                 '# registered pins %d (in %.0f / out %.0f ps). Source after the block constraints.\n'
                 % (T, L, M, sum(1 for p in budget if isreg(p)), a.reg_in, a.reg_out))
        for p, (d, val, old, need) in sorted(budget.items()):
            cmd = 'set_input_delay' if d == 'input' else 'set_output_delay'
            fo.write('%s -max %.1f -clock core_clock [get_ports {%s}]\n' % (cmd, val, p))
        if mc:
            fo.write('# two-cycle data pins (half-rate DMA region, patch 0024; the parent applies the same exception)\n')
            fo.write('set hr_mc_ports [get_ports -quiet {%s}]\n' % ' '.join(sorted(mc)))
            fo.write('set_multicycle_path -setup 2 -from $hr_mc_ports\nset_multicycle_path -hold 1 -from $hr_mc_ports\n')
    with open(os.path.join(a.out_dir, 'macro_budget.txt'), 'w') as fo:
        fo.write('# pin direction budget old_met parent_needs registered harder_than_old_by\n')
        for p, (d, val, old, need) in sorted(budget.items(), key=lambda x: -(x[1][1] - x[1][2])):
            fo.write('%s %s %.1f %.1f %.1f %s %.1f\n' % (p, d, val, old, need, 'reg' if isreg(p) else '-', val - old))
    for corner, path, fac in (('ss', a.lib_ss, 1.0), ('tt', a.lib_tt, a.tt_factor), ('ff', a.lib_ff, a.ff_factor)):
        text = open(path).read()
        new = rewrite(text, lib_pins(text), {p: (d, s * fac) for p, (d, s) in shift_ss.items()})
        open(os.path.join(a.out_dir, os.path.basename(path)), 'w').write(new)
    harder = [(p, b[3] - b[2]) for p, b in budget.items() if b[1] > b[2] + 0.5]
    print('two-cycle pins: %d ports' % len(mc))
    print('BUDGET pins %d (registered %d); harder than the old macro: %d pins, worst %+.0f ps; registered pins the parent '
          'still needs more than the promise on: %d' % (len(budget), sum(1 for p in budget if isreg(p)), len(harder),
          max((h for _, h in harder), default=0), len(short)))
    for p, d, x in sorted(short, key=lambda t: -t[2])[:20]: print('  PARENT SHORT %s %s by %.0f ps' % (p, d, x))

if __name__ == '__main__':
    main()
