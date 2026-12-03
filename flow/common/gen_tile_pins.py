#!/usr/bin/env python3
"""Aligned boundary-pin placement for a TILED level (the level's OWN io ports), generic across
rungs. The level exposes N*R a-rows and N*C vertical columns; each level port is the edge
block's pin brought to the level boundary. Level row k -> block row r = k // R, block-local row
i = k % R (columns likewise with C). The pin sits at the block's grid position plus the block's
own local pin coordinate (read from the block's pin tcl), so identical levels abut at the next
rung exactly as C1 clusters abut here.
  io_in_a_<k>[b]   -> blk_<r>_0    .io_in_a_<i>[b]   : LEFT   edge (M4, tall pad), Y aligned
  io_out_a_<k>[b]  -> blk_<r>_<N-1>.io_out_a_<i>[b]  : RIGHT  edge
  io_in_<v>_<k>..  -> blk_0_<c>    .io_in_<v>_<j>..  : BOTTOM edge (M5), X aligned
  io_out_<v>_<k>.. -> blk_<N-1>_<c>.io_out_<v>_<j>.. : TOP    edge

Usage: gen_tile_pins.py <block_pins.tcl> <grid.tcl> <die_um> <N> <R> <C> <out.tcl> [--odb <path>]
"""
import re, sys

blk_pins_tcl, grid_tcl, die_s, N_s, R_s, C_s, out = sys.argv[1:8]
DIE = float(die_s); N = int(N_s); R = int(R_s); C = int(C_s)
odb = sys.argv[sys.argv.index('--odb') + 1] if '--odb' in sys.argv else None
INSET = 0.164 / 2.0
A, B, CD, SH, ID = 8, 20, 20, 5, 3

# 1. block pin local positions (the block's own boundary pins, keyed by its port name)
blk = {}
for ln in open(blk_pins_tcl):
    m = re.search(r'-pin_name \{([^}]+)\}.*-location \{([\d.]+) ([\d.]+)\}', ln)
    if m:
        blk[m.group(1)] = (float(m.group(2)), float(m.group(3)))

# 2. grid OFF + PITCH from the block placements
xs = sorted({float(m.group(1)) for m in re.finditer(r'-location \{([\d.]+) [\d.]+\}', open(grid_tcl).read())})
OFF = xs[0]
PITCH = round(xs[1] - xs[0], 3) if len(xs) > 1 else 0.0

def gridpos(idx):
    return OFF + idx * PITCH

lines = []
summ = {'LEFT': 0, 'RIGHT': 0, 'TOP': 0, 'BOTTOM': 0}


# Snap to the ASAP7 M4/M5 track grid (offset 0.012, pitch 0.048) in the LEVEL's own frame:
# M4/M5 are right-way-on-grid-only, so a macro's pins must be on-grid in its own frame for the
# next rung's place_macro to align them (MPL-0005 otherwise). The <=0.024um displacement is
# absorbed by the abutment wire within the 0.096um pad.
def snap(v, off=0.012, pitch=0.048):
    return round(off + round((v - off) / pitch) * pitch, 3)

def emit(level_name, blk_pin, blk_idx, kind, io):
    if blk_pin not in blk:
        sys.exit(f"  block pin not found for {level_name}: {blk_pin}")
    lx, ly = blk[blk_pin]
    if kind == 'H':                          # a: LEFT (in) / RIGHT (out); Y aligned, M4 tall pad
        y = snap(gridpos(blk_idx) + ly)
        if io == 'in': x, edge, L = INSET, 'LEFT', 'M4'
        else:          x, edge, L = DIE - INSET, 'RIGHT', 'M4'
        pw, ph, loc = 0.164, 1.8, (x, y)
    else:                                    # vertical: BOTTOM (in) / TOP (out); X aligned, M5
        x = snap(gridpos(blk_idx) + lx)
        if io == 'in': y, edge, L = INSET, 'BOTTOM', 'M5'
        else:          y, edge, L = DIE - INSET, 'TOP', 'M5'
        pw, ph, loc = 0.096, 0.164, (x, y)
    summ[edge] += 1
    lines.append(f"place_pin -pin_name {{{level_name}}} -layer {L} "
                 f"-location {{{loc[0]:.3f} {loc[1]:.3f}}} -pin_size {{{pw} {ph}}} -placed_status")

# a (horizontal): level row k -> block row r, local row i
for k in range(N * R):
    r, i = divmod(k, R)
    for b in range(A):
        emit(f"io_in_a_{k}[{b}]",  f"io_in_a_{i}[{b}]",  r, 'H', 'in')
        emit(f"io_out_a_{k}[{b}]", f"io_out_a_{i}[{b}]", r, 'H', 'out')
# vertical families: level column k -> block column c, local column j
for k in range(N * C):
    c, j = divmod(k, C)
    for b in range(B):
        emit(f"io_in_b_{k}[{b}]",  f"io_in_b_{j}[{b}]",  c, 'V', 'in')
        emit(f"io_out_b_{k}[{b}]", f"io_out_b_{j}[{b}]", c, 'V', 'out')
    for b in range(CD):
        emit(f"io_in_d_{k}[{b}]",  f"io_in_d_{j}[{b}]",  c, 'V', 'in')
        emit(f"io_out_c_{k}[{b}]", f"io_out_c_{j}[{b}]", c, 'V', 'out')
    for s in ('dataflow', 'propagate'):
        emit(f"io_in_control_{k}_{s}",  f"io_in_control_{j}_{s}",  c, 'V', 'in')
        emit(f"io_out_control_{k}_{s}", f"io_out_control_{j}_{s}", c, 'V', 'out')
    for b in range(SH):
        emit(f"io_in_control_{k}_shift[{b}]",  f"io_in_control_{j}_shift[{b}]",  c, 'V', 'in')
        emit(f"io_out_control_{k}_shift[{b}]", f"io_out_control_{j}_shift[{b}]", c, 'V', 'out')
    for b in range(ID):
        emit(f"io_in_id_{k}[{b}]",  f"io_in_id_{j}[{b}]",  c, 'V', 'in')
        emit(f"io_out_id_{k}[{b}]", f"io_out_id_{j}[{b}]", c, 'V', 'out')
    emit(f"io_in_last_{k}",   f"io_in_last_{j}",   c, 'V', 'in')
    emit(f"io_out_last_{k}",  f"io_out_last_{j}",  c, 'V', 'out')
    emit(f"io_in_valid_{k}",  f"io_in_valid_{j}",  c, 'V', 'in')
    emit(f"io_out_valid_{k}", f"io_out_valid_{j}", c, 'V', 'out')

with open(out, 'w') as f:
    f.write("\n".join(lines) + "\n")
    if odb:
        f.write("# POST_IO_PLACEMENT runs AFTER 3_2 is written, so save the pins back:\n")
        f.write(f"orfs_write_db {odb}\n")
print(f"  wrote {out}: {len(lines)} level boundary pins  OFF={OFF} PITCH={PITCH} DIE={DIE}  ({N*R} rows x {N*C} cols)")
print(f"  per edge: {summ}")
