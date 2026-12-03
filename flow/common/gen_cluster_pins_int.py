#!/usr/bin/env python3
"""Aligned boundary-pin placement for an NxN INTEGER PE cluster (its OWN io ports).
Integer variant of gen_cluster_pins.py: int PE_256 port names (no _bits), widths a=8,
b/d/c=20, control.shift=5, id=3. Each cluster port is the edge-PE pin brought to the boundary:
  io_in_a_<r>[b]   -> pe_<r>_0    .io_in_a[b]  : LEFT   edge (M4, tall pad), Y aligned
  io_out_a_<r>[b]  -> pe_<r>_<N-1>.io_out_a[b] : RIGHT  edge
  io_in_<f>_<c>..  -> pe_0_<c>    .io_in_<f>   : BOTTOM edge (M5), X aligned
  io_out_<f>_<c>.. -> pe_<N-1>_<c>.io_out_<f>  : TOP    edge

Usage: gen_cluster_pins_int.py <pe_pins.tcl> <cluster_grid.tcl> <die_um> <N> <out.tcl> [--odb <path>]
"""
import re, sys

pe_pins_tcl, grid_tcl, die_s, N_s, out = sys.argv[1:6]
DIE = float(die_s); N = int(N_s)
odb = sys.argv[sys.argv.index('--odb') + 1] if '--odb' in sys.argv else None
INSET = 0.164 / 2.0
# How far a TOP/BOTTOM pin reaches inward. See the comment in emit(): these sit on Metal 5, which
# is vertical-preferred, so this is the direction the router leaves them in, and the old 0.164um
# was shorter than a routing step.
VPAD = 1.8

# 1. PE pin local positions (from the int PE pin tcl)
pe = {}
for ln in open(pe_pins_tcl):
    m = re.search(r'-pin_name \{([^}]+)\}.*-location \{([\d.]+) ([\d.]+)\}', ln)
    if m:
        pe[m.group(1)] = (float(m.group(2)), float(m.group(3)))

# 2. grid OFF + PITCH from the macro placements
xs = sorted({float(m.group(1)) for m in re.finditer(r'-location \{([\d.]+) [\d.]+\}', open(grid_tcl).read())})
OFF = xs[0]
PITCH = round(xs[1] - xs[0], 3) if len(xs) > 1 else 21.647

def gridpos(i):
    return OFF + i * PITCH

lines = []
summ = {'LEFT': 0, 'RIGHT': 0, 'TOP': 0, 'BOTTOM': 0}


# Snap to the ASAP7 M4/M5 track grid (offset 0.012, pitch 0.048) in the LEVEL's own frame:
# M4/M5 are right-way-on-grid-only, so a macro's pins must be on-grid in its own frame for the
# next rung's place_macro to align them (MPL-0005 otherwise). The <=0.024um displacement is
# absorbed by the abutment wire within the 0.096um pad.
def snap(v, off=0.012, pitch=0.048):
    return round(off + round((v - off) / pitch) * pitch, 3)

def emit(cluster_name, pe_pin, idx, kind, io):
    if pe_pin not in pe:
        sys.exit(f"  PE pin not found for {cluster_name}: {pe_pin}")
    lx, ly = pe[pe_pin]
    if kind == 'H':                     # a: LEFT (in) / RIGHT (out); align Y, on M4
        y = snap(gridpos(idx) + ly)
        if io == 'in': x, edge, L = INSET, 'LEFT', 'M4'
        else:          x, edge, L = DIE - INSET, 'RIGHT', 'M4'
        pw, ph = 0.164, 1.8             # tall pad (matches the PE a-pin)
        loc = (x, y)
    else:                               # vertical: BOTTOM (in) / TOP (out); align X, on M5
        x = snap(gridpos(idx) + lx)
        # Extend the pad INWARD, not along the edge. Metal 5 is vertical-preferred, so a 0.164um
        # tall pin is shorter than a routing step: the router cannot leave it in the layer's own
        # direction and has to jog sideways inside that band, with every neighbour doing the same
        # 0.524um away. That is where the 128x128's 3144 Metal 5 die-edge violations came from,
        # every one of them in the 0.037-0.164um strip. Growing sideways is not available at that
        # pitch; growing inward is, and it points the pad along the direction the router wants.
        # The LEFT/RIGHT pins never had this problem because their 3.4um pitch lets them be 1.8um
        # long along their own edge.
        pw, ph = 0.096, VPAD
        if io == 'in': y, edge, L = ph / 2.0, 'BOTTOM', 'M5'
        else:          y, edge, L = DIE - ph / 2.0, 'TOP', 'M5'
        loc = (x, y)
    summ[edge] += 1
    lines.append(f"place_pin -pin_name {{{cluster_name}}} -layer {L} "
                 f"-location {{{loc[0]:.3f} {loc[1]:.3f}}} -pin_size {{{pw} {ph}}} -placed_status")

# a (horizontal), per row
for r in range(N):
    for b in range(8):
        emit(f"io_in_a_{r}[{b}]",  f"io_in_a[{b}]",  r, 'H', 'in')
        emit(f"io_out_a_{r}[{b}]", f"io_out_a[{b}]", r, 'H', 'out')
# vertical families, per column
for c in range(N):
    for b in range(20):
        emit(f"io_in_b_{c}[{b}]",  f"io_in_b[{b}]",  c, 'V', 'in')
        emit(f"io_out_b_{c}[{b}]", f"io_out_b[{b}]", c, 'V', 'out')
        emit(f"io_in_d_{c}[{b}]",  f"io_in_d[{b}]",  c, 'V', 'in')
        emit(f"io_out_c_{c}[{b}]", f"io_out_c[{b}]", c, 'V', 'out')
    for s in ('dataflow', 'propagate'):
        emit(f"io_in_control_{c}_{s}",  f"io_in_control_{s}",  c, 'V', 'in')
        emit(f"io_out_control_{c}_{s}", f"io_out_control_{s}", c, 'V', 'out')
    for b in range(5):
        emit(f"io_in_control_{c}_shift[{b}]",  f"io_in_control_shift[{b}]",  c, 'V', 'in')
        emit(f"io_out_control_{c}_shift[{b}]", f"io_out_control_shift[{b}]", c, 'V', 'out')
    for b in range(3):
        emit(f"io_in_id_{c}[{b}]",  f"io_in_id[{b}]",  c, 'V', 'in')
        emit(f"io_out_id_{c}[{b}]", f"io_out_id[{b}]", c, 'V', 'out')
    emit(f"io_in_last_{c}",   "io_in_last",   c, 'V', 'in')
    emit(f"io_out_last_{c}",  "io_out_last",  c, 'V', 'out')
    emit(f"io_in_valid_{c}",  "io_in_valid",  c, 'V', 'in')
    emit(f"io_out_valid_{c}", "io_out_valid", c, 'V', 'out')

with open(out, 'w') as f:
    f.write("\n".join(lines) + "\n")
    if odb:
        f.write("# POST_IO_PLACEMENT runs AFTER 3_2 is written, so save the pins back:\n")
        f.write(f"orfs_write_db {odb}\n")
print(f"  wrote {out}: {len(lines)} cluster boundary pins  OFF={OFF} PITCH={PITCH} DIE={DIE}")
print(f"  per edge: {summ}")
