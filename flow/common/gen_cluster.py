#!/usr/bin/env python3
"""Generate an NxN PE-cluster: a Verilog module that instantiates N*N PE_16384 macros
(black boxes) wired with the Gemmini systolic interconnect (from Tile.scala's foldLeft),
plus a PE blackbox stub and a grid-placement tcl. Parameterized by N, so PE->4x4->8x8->
16x16 is one knob. Pin families match the PE so align_pins.py aligns every level.

Dataflow (Tile.scala): a threads across COLUMNS per row (horizontal, in LEFT/out RIGHT);
b, c/d, control, id, last, valid thread down each COLUMN (vertical). Rows increase UPWARD
(PE[0] at bottom). in_d[c] enters at row 0, each PE emits out_c into the next PE's in_d.

Usage: gen_cluster.py <N> <outdir> <pe_lef_dir>
Writes: <outdir>/PEClusterN.v, <outdir>/PE_16384_bb.v, <outdir>/cluster_grid.tcl
"""
import sys, os

N = int(sys.argv[1])
OUT = sys.argv[2]
os.makedirs(OUT, exist_ok=True)
NAME = f"PECluster{N}"

# PE port widths (from PE_16384.sv)
A, B, CD, SH, ID = 8, 16, 16, 4, 3   # a, b, c/d, control.shift, id widths

# ---- 1. PE blackbox stub (ports only) ----
bb = f"""// Auto-generated blackbox stub for PE_16384 (ports only) - for the synth frontend.
module PE_16384(
  input clock, input reset,
  input  [{A-1}:0] io_in_a_bits,  input  [{B-1}:0] io_in_b_bits,  input  [{CD-1}:0] io_in_d_bits,
  output [{A-1}:0] io_out_a_bits, output [{B-1}:0] io_out_b_bits, output [{CD-1}:0] io_out_c_bits,
  input  io_in_control_dataflow,  input  io_in_control_propagate,  input  [{SH-1}:0] io_in_control_shift,
  output io_out_control_dataflow, output io_out_control_propagate, output [{SH-1}:0] io_out_control_shift,
  input  [{ID-1}:0] io_in_id,  output [{ID-1}:0] io_out_id,
  input  io_in_last,  output io_out_last,  input  io_in_valid, output io_out_valid
);
endmodule
"""
open(f"{OUT}/PE_16384_bb.v", "w").write(bb)

# ---- 2. Cluster RTL ----
L = []
L.append(f"// Auto-generated {N}x{N} PE cluster. PE[r][c] = pe_r_c, row 0 at bottom.")
L.append(f"module {NAME}(")
L.append("  input clock, input reset,")
# horizontal a: per row
for r in range(N):
    L.append(f"  input  [{A-1}:0] io_in_a_{r}_bits, output [{A-1}:0] io_out_a_{r}_bits,")
# vertical: per column
for c in range(N):
    L.append(f"  input  [{B-1}:0] io_in_b_{c}_bits, output [{B-1}:0] io_out_b_{c}_bits,")
    L.append(f"  input  [{CD-1}:0] io_in_d_{c}_bits, output [{CD-1}:0] io_out_c_{c}_bits,")
    L.append(f"  input  io_in_control_{c}_dataflow, input io_in_control_{c}_propagate, input [{SH-1}:0] io_in_control_{c}_shift,")
    L.append(f"  output io_out_control_{c}_dataflow, output io_out_control_{c}_propagate, output [{SH-1}:0] io_out_control_{c}_shift,")
    L.append(f"  input  [{ID-1}:0] io_in_id_{c}, output [{ID-1}:0] io_out_id_{c},")
    L.append(f"  input  io_in_last_{c},  output io_out_last_{c},")
    L.append(f"  input  io_in_valid_{c}, output io_out_valid_{c}" + ("," if c < N - 1 else ""))
L.append(");")
# internal wires for each PE's outputs
for r in range(N):
    for c in range(N):
        L.append(f"  wire [{A-1}:0] a_{r}_{c}; wire [{B-1}:0] b_{r}_{c}; wire [{CD-1}:0] cc_{r}_{c};")
        L.append(f"  wire cdf_{r}_{c}, cpr_{r}_{c}; wire [{SH-1}:0] csh_{r}_{c}; wire [{ID-1}:0] id_{r}_{c}; wire la_{r}_{c}, va_{r}_{c};")
# instantiate PEs
for r in range(N):
    for c in range(N):
        ina  = f"io_in_a_{r}_bits" if c == 0 else f"a_{r}_{c-1}"
        inb  = f"io_in_b_{c}_bits" if r == 0 else f"b_{r-1}_{c}"
        ind  = f"io_in_d_{c}_bits" if r == 0 else f"cc_{r-1}_{c}"
        icdf = f"io_in_control_{c}_dataflow"  if r == 0 else f"cdf_{r-1}_{c}"
        icpr = f"io_in_control_{c}_propagate" if r == 0 else f"cpr_{r-1}_{c}"
        icsh = f"io_in_control_{c}_shift"     if r == 0 else f"csh_{r-1}_{c}"
        iid  = f"io_in_id_{c}"    if r == 0 else f"id_{r-1}_{c}"
        ila  = f"io_in_last_{c}"  if r == 0 else f"la_{r-1}_{c}"
        iva  = f"io_in_valid_{c}" if r == 0 else f"va_{r-1}_{c}"
        L.append(f"  PE_16384 pe_{r}_{c}(.clock(clock),.reset(reset),")
        L.append(f"    .io_in_a_bits({ina}),.io_in_b_bits({inb}),.io_in_d_bits({ind}),")
        L.append(f"    .io_out_a_bits(a_{r}_{c}),.io_out_b_bits(b_{r}_{c}),.io_out_c_bits(cc_{r}_{c}),")
        L.append(f"    .io_in_control_dataflow({icdf}),.io_in_control_propagate({icpr}),.io_in_control_shift({icsh}),")
        L.append(f"    .io_out_control_dataflow(cdf_{r}_{c}),.io_out_control_propagate(cpr_{r}_{c}),.io_out_control_shift(csh_{r}_{c}),")
        L.append(f"    .io_in_id({iid}),.io_out_id(id_{r}_{c}),.io_in_last({ila}),.io_out_last(la_{r}_{c}),")
        L.append(f"    .io_in_valid({iva}),.io_out_valid(va_{r}_{c}));")
# boundary outputs: a from last column, vertical from top row (N-1)
for r in range(N):
    L.append(f"  assign io_out_a_{r}_bits = a_{r}_{N-1};")
for c in range(N):
    t = N - 1
    L.append(f"  assign io_out_b_{c}_bits = b_{t}_{c}; assign io_out_c_{c}_bits = cc_{t}_{c};")
    L.append(f"  assign io_out_control_{c}_dataflow = cdf_{t}_{c}; assign io_out_control_{c}_propagate = cpr_{t}_{c}; assign io_out_control_{c}_shift = csh_{t}_{c};")
    L.append(f"  assign io_out_id_{c} = id_{t}_{c}; assign io_out_last_{c} = la_{t}_{c}; assign io_out_valid_{c} = va_{t}_{c};")
L.append("endmodule")
open(f"{OUT}/{NAME}.v", "w").write("\n".join(L) + "\n")

# ---- 3. grid placement tcl (PE[r][c] at slot (c,r), row 0 bottom) ----
PE = 30.599
CH = 2.0                       # tight 2um channel between PEs (room for abutment escape)
PITCH = PE + CH
OFF = 2.0
g = ["# grid placement: pe_r_c at physical (col c, row r); row 0 at bottom so chain flows up"]
for r in range(N):
    for c in range(N):
        x = OFF + c * PITCH
        y = OFF + r * PITCH
        g.append(f"place_macro -macro_name {{pe_{r}_{c}}} -location {{{x:.3f} {y:.3f}}} -orientation R0")
open(f"{OUT}/cluster_grid.tcl", "w").write("\n".join(g) + "\n")

span = OFF + N * PITCH + OFF
print(f"  wrote {NAME}.v ({N*N} PEs), PE_16384_bb.v, cluster_grid.tcl")
print(f"  grid span ~{span:.0f}um  (die ~{span+10:.0f}um), PE pitch {PITCH:.2f}um, {CH}um channels")
