#!/usr/bin/env python3
"""GENERIC block tiler for the integer systolic hierarchy: tile any hardened block NxN.

Takes a block that exposes R horizontal a-rows and C vertical columns (the C1 cluster exposes
R=C=4; a tiled level exposes N*R and N*C), and produces a Verilog module instantiating N*N
copies of it wired with the Gemmini systolic interconnect, a blackbox stub for the block, and a
grid-placement tcl. The OUTPUT exposes N*R rows and N*C columns with the SAME port naming as
the input block, so this same script re-tiles the result at the next rung:
    C1 (4x4 PEs) --N=4--> C2 = 16x16 Tile --N=4--> C3 = 64x64 --N=2--> Mesh = 128x128

REGISTER_BOUNDARIES (default on) puts a flop on every block output, exactly as the C1 generator
does on every Processing Element output. The logic depth never needed it (a block-to-block hop is
one PE hop), which is why the first version left it out, but the TIMING does: a macro's arcs are
measured from its own clock pin, so the child's internal clock insertion delay is inside its
clock-to-output arc. At the 64x64 those two arcs cost 646 + 419 = 1065 ps of a 1349 ps cycle,
which is more than the 16x16's entire period. A flop in the channel splits that into
646 + 30 and 50 + 419, so the cycle is set by the larger half instead of their sum.
Cost: one pipeline stage per rung on an array that is already a pipeline.

Port naming (per row i / column j, constant widths a=8, b=20, d/c=20, shift=5, id=3):
  io_in_a_<i>, io_out_a_<i>                                   (horizontal, per row)
  io_in_b_<j>, io_out_b_<j>, io_in_d_<j>, io_out_c_<j>          (vertical, per column)
  io_in_control_<j>_{dataflow,propagate,shift}, io_out_control_<j>_{...}
  io_in_id_<j>, io_out_id_<j>, io_in_last_<j>, io_out_last_<j>, io_in_valid_<j>, io_out_valid_<j>
Wiring: block(r,c).out_a_i -> block(r,c+1).in_a_i ; block(r,c).out_<v>_j -> block(r+1,c).in_<v>_j
(out_c feeds in_d). Level row k = r*R + i ; level column k = c*C + j. Rows increase UPWARD.

Usage: gen_tile.py <block_name> <R> <C> <N> <block_size_um> <channel_um> <out_name> <outdir> [noreg] [edge_margin_um]
Writes: <outdir>/<out_name>.v, <outdir>/<block_name>_bb.v, <outdir>/grid.tcl
"""
import sys, os

blk, R, C, N, SIZE, CH, out_name, OUT = (sys.argv[1], int(sys.argv[2]), int(sys.argv[3]),
                                         int(sys.argv[4]), float(sys.argv[5]), float(sys.argv[6]),
                                         sys.argv[7], sys.argv[8])
REG = (len(sys.argv) < 10) or (sys.argv[9] != 'noreg')   # register every block output
os.makedirs(OUT, exist_ok=True)
A, B, CD, SH, ID = 8, 20, 20, 5, 3

def port_decls(rows, cols, indent="  "):
    """Port declaration lines for a block/level with `rows` a-rows and `cols` vertical columns."""
    L = [f"{indent}input clock,"]
    for i in range(rows):
        L.append(f"{indent}input  [{A-1}:0] io_in_a_{i}, output [{A-1}:0] io_out_a_{i},")
    for j in range(cols):
        L.append(f"{indent}input  [{B-1}:0] io_in_b_{j}, output [{B-1}:0] io_out_b_{j},")
        L.append(f"{indent}input  [{CD-1}:0] io_in_d_{j}, output [{CD-1}:0] io_out_c_{j},")
        L.append(f"{indent}input  io_in_control_{j}_dataflow, input io_in_control_{j}_propagate, input [{SH-1}:0] io_in_control_{j}_shift,")
        L.append(f"{indent}output io_out_control_{j}_dataflow, output io_out_control_{j}_propagate, output [{SH-1}:0] io_out_control_{j}_shift,")
        L.append(f"{indent}input  [{ID-1}:0] io_in_id_{j}, output [{ID-1}:0] io_out_id_{j},")
        L.append(f"{indent}input  io_in_last_{j},  output io_out_last_{j},")
        L.append(f"{indent}input  io_in_valid_{j}, output io_out_valid_{j}" + ("," if j < cols - 1 else ""))
    return L

# ---- 1. blackbox stub for the block being tiled ----
bb = [f"// Auto-generated blackbox stub for {blk} (ports only) - for the synth frontend.",
      f"module {blk}("] + port_decls(R, C) + [");", "endmodule"]
open(f"{OUT}/{blk}_bb.v", "w").write("\n".join(bb) + "\n")

# ---- 2. tiled level RTL ----
# vertical families threaded per column: (level-port stem, block out wire stem, block in port, block out port, width)
VERT = [("b",       "b",   "io_in_b",                 "io_out_b",                 B),
        ("d",       "cc",  "io_in_d",                 "io_out_c",                 CD),   # partial sum: out_c -> in_d
        ("cdf",     "cdf", "io_in_control_dataflow",  "io_out_control_dataflow",  1),
        ("cpr",     "cpr", "io_in_control_propagate", "io_out_control_propagate", 1),
        ("csh",     "csh", "io_in_control_shift",     "io_out_control_shift",     SH),
        ("id",      "id",  "io_in_id",                "io_out_id",                ID),
        ("la",      "la",  "io_in_last",              "io_out_last",              1),
        ("va",      "va",  "io_in_valid",             "io_out_valid",             1)]
# level-port name for a vertical family stem at column k
def lvl_in(stem, k):
    return {"b": f"io_in_b_{k}", "d": f"io_in_d_{k}", "cdf": f"io_in_control_{k}_dataflow",
            "cpr": f"io_in_control_{k}_propagate", "csh": f"io_in_control_{k}_shift",
            "id": f"io_in_id_{k}", "la": f"io_in_last_{k}", "va": f"io_in_valid_{k}"}[stem]
def lvl_out(stem, k):
    return {"b": f"io_out_b_{k}", "d": f"io_out_c_{k}", "cdf": f"io_out_control_{k}_dataflow",
            "cpr": f"io_out_control_{k}_propagate", "csh": f"io_out_control_{k}_shift",
            "id": f"io_out_id_{k}", "la": f"io_out_last_{k}", "va": f"io_out_valid_{k}"}[stem]
def wdecl(w):
    return f"[{w-1}:0] " if w > 1 else ""

L = [f"// Auto-generated {N}x{N} tiling of {blk} (each {R} rows x {C} cols) -> {N*R} rows x {N*C} cols.",
     f"// blk_r_c at grid (col c, row r), row 0 at bottom. Pure abutment: no registers added here",
     f"// (every PE output is already registered inside the C1 cluster).",
     f"module {out_name}("] + port_decls(N * R, N * C) + [");"]
# internal wires: each block's outputs
for r in range(N):
    for c in range(N):
        s = f"{r}_{c}"
        for i in range(R):
            L.append(f"  wire [{A-1}:0] a_{s}_{i};")
            if REG: L.append(f"  reg  [{A-1}:0] aq_{s}_{i};")
        for stem, w_stem, _, _, w in VERT:
            for j in range(C):
                L.append(f"  wire {wdecl(w)}{w_stem}_{s}_{j};")
                if REG: L.append(f"  reg  {wdecl(w)}{w_stem}q_{s}_{j};")
# one flop on every block output (see REGISTER_BOUNDARIES above)
if REG:
    L.append("  always @(posedge clock) begin")
    for r in range(N):
        for c in range(N):
            s = f"{r}_{c}"
            for i in range(R):
                L.append(f"    aq_{s}_{i} <= a_{s}_{i};")
            for stem, w_stem, _, _, _ in VERT:
                for j in range(C):
                    L.append(f"    {w_stem}q_{s}_{j} <= {w_stem}_{s}_{j};")
    L.append("  end")
Q = "q" if REG else ""
# instantiate blocks
for r in range(N):
    for c in range(N):
        s = f"{r}_{c}"
        conn = [".clock(clock)"]
        for i in range(R):
            ina = lvl_in("a", 0) if False else (f"io_in_a_{r*R+i}" if c == 0 else f"a{Q}_{r}_{c-1}_{i}")
            conn.append(f".io_in_a_{i}({ina})"); conn.append(f".io_out_a_{i}(a_{s}_{i})")
        for stem, w_stem, in_port, out_port, w in VERT:
            for j in range(C):
                inv = lvl_in(stem, c*C+j) if r == 0 else f"{w_stem}{Q}_{r-1}_{c}_{j}"
                # block port names carry the column index: e.g. io_in_b_<j>, io_in_control_<j>_shift
                bip = in_port.replace("io_in_control_", f"io_in_control_{j}_") if "control" in in_port else f"{in_port}_{j}"
                bop = out_port.replace("io_out_control_", f"io_out_control_{j}_") if "control" in out_port else f"{out_port}_{j}"
                conn.append(f".{bip}({inv})"); conn.append(f".{bop}({w_stem}_{s}_{j})")
        L.append(f"  {blk} blk_{s}(" + ",".join(conn) + ");")
# level outputs: a from the last column, vertical from the top row
for r in range(N):
    for i in range(R):
        L.append(f"  assign io_out_a_{r*R+i} = a{Q}_{r}_{N-1}_{i};")
for c in range(N):
    for stem, w_stem, _, _, _ in VERT:
        for j in range(C):
            L.append(f"  assign {lvl_out(stem, c*C+j)} = {w_stem}{Q}_{N-1}_{c}_{j};")
L.append("endmodule")
open(f"{OUT}/{out_name}.v", "w").write("\n".join(L) + "\n")

# ---- 3. grid placement ----
PITCH = SIZE + CH
# Margin between the die edge and the first macro. It defaults to the channel width, because the
# edge margin is a channel too: the bottom row's macros carry their clock pins on their BOTTOM
# edge, and with a 2um margin there is nowhere to put the buffer that drives them. At the 128x128
# that left every clock buffer stranded in the one interior channel, driving a 1.3mm wire to reach
# a clock pin, and the transition came out at 10.9 NANOseconds against a 160 ps limit.
OFF = float(sys.argv[9]) if len(sys.argv) > 9 and sys.argv[9] not in ("noreg",) else CH
g = ["# grid placement: blk_r_c at physical (col c, row r); row 0 at bottom so chain flows up"]
for r in range(N):
    for c in range(N):
        g.append(f"place_macro -macro_name {{blk_{r}_{c}}} -location {{{OFF + c*PITCH:.3f} {OFF + r*PITCH:.3f}}} -orientation R0")
open(f"{OUT}/grid.tcl", "w").write("\n".join(g) + "\n")

span = OFF + N * PITCH + OFF
print(f"  wrote {out_name}.v ({N*N} x {blk}, {N*R} rows x {N*C} cols), {blk}_bb.v, grid.tcl")
print(f"  grid span ~{span:.1f}um (die ~{span+8:.0f}um), pitch {PITCH:.3f}um, {CH}um channels")
