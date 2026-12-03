#!/usr/bin/env python3
"""Generate an NxN INTEGER PE-cluster with REGISTERED PE BOUNDARIES: a Verilog module that
instantiates N*N PE_256 macros (black boxes) wired with the Gemmini systolic interconnect, and
places a pipeline register on EVERY PE output before it reaches the next PE (or the cluster
boundary). Plus a PE_256 blackbox stub and a grid-placement tcl.

WHY the boundary registers: Gemmini's PE passes the control signals (dataflow, propagate,
shift, id, last, valid) through COMBINATIONALLY (out = in). With PEs directly abutted, that
chains N PEs of logic into one clock cycle (the unregistered 4x4 measured a 4-PE-deep
propagate chain at ~2000 ps). Gemmini's own Mesh registers every inter-tile signal, and with
tileRows=1 that is a register per PE hop, so this cluster reproduces the native Mesh timing:
every PE-to-PE hop is register -> wire -> PE -> register, and the critical path collapses to one
PE's internal path. Because EVERY threaded signal (data and control) is delayed uniformly per
hop, the systolic wave stays coherent; no special control compensation is needed.

Int PE_256: plain port names (no _bits), no reset, widths a=8, b=20, d/c=20, shift=5, id=3.
Size 19.647um. Dataflow: a threads across COLUMNS per row (in LEFT/out RIGHT); b, c/d, control,
id, last, valid thread down each COLUMN. Rows increase UPWARD (PE[0] at bottom).

Usage: gen_cluster_int.py <N> <outdir>
Writes: <outdir>/PEClusterIntN.v, <outdir>/PE_256_bb.v, <outdir>/cluster_grid.tcl
"""
import sys, os

N = int(sys.argv[1])
OUT = sys.argv[2]
os.makedirs(OUT, exist_ok=True)
NAME = f"PEClusterInt{N}"

A, B, CD, SH, ID = 8, 20, 20, 5, 3   # int PE_256 widths

# ---- 1. PE_256 blackbox stub (ports only, no reset) ----
bb = f"""// Auto-generated blackbox stub for the integer PE_256 (ports only) - for the synth frontend.
module PE_256(
  input clock,
  input  [{A-1}:0] io_in_a,  input  [{B-1}:0] io_in_b,  input  [{CD-1}:0] io_in_d,
  output [{A-1}:0] io_out_a, output [{B-1}:0] io_out_b, output [{CD-1}:0] io_out_c,
  input  io_in_control_dataflow,  input  io_in_control_propagate,  input  [{SH-1}:0] io_in_control_shift,
  output io_out_control_dataflow, output io_out_control_propagate, output [{SH-1}:0] io_out_control_shift,
  input  [{ID-1}:0] io_in_id,  output [{ID-1}:0] io_out_id,
  input  io_in_last,  output io_out_last,  input  io_in_valid, output io_out_valid
);
endmodule
"""
open(f"{OUT}/PE_256_bb.v", "w").write(bb)

# ---- 2. Cluster RTL (registered boundaries) ----
L = []
L.append(f"// Auto-generated {N}x{N} INTEGER PE cluster with REGISTERED PE boundaries.")
L.append(f"// PE[r][c] = pe_r_c, row 0 at bottom. Every PE output is registered (aq/bq/...) before")
L.append(f"// it feeds the next PE or the cluster boundary, so each hop is reg->wire->PE->reg.")
L.append(f"module {NAME}(")
L.append("  input clock,")
for r in range(N):
    L.append(f"  input  [{A-1}:0] io_in_a_{r}, output [{A-1}:0] io_out_a_{r},")
for c in range(N):
    L.append(f"  input  [{B-1}:0] io_in_b_{c}, output [{B-1}:0] io_out_b_{c},")
    L.append(f"  input  [{CD-1}:0] io_in_d_{c}, output [{CD-1}:0] io_out_c_{c},")
    L.append(f"  input  io_in_control_{c}_dataflow, input io_in_control_{c}_propagate, input [{SH-1}:0] io_in_control_{c}_shift,")
    L.append(f"  output io_out_control_{c}_dataflow, output io_out_control_{c}_propagate, output [{SH-1}:0] io_out_control_{c}_shift,")
    L.append(f"  input  [{ID-1}:0] io_in_id_{c}, output [{ID-1}:0] io_out_id_{c},")
    L.append(f"  input  io_in_last_{c},  output io_out_last_{c},")
    L.append(f"  input  io_in_valid_{c}, output io_out_valid_{c}" + ("," if c < N - 1 else ""))
L.append(");")

# raw PE outputs (wires) and their registered copies (regs)
for r in range(N):
    for c in range(N):
        s = f"{r}_{c}"
        L.append(f"  wire [{A-1}:0] a_{s}; wire [{B-1}:0] b_{s}; wire [{CD-1}:0] cc_{s};")
        L.append(f"  wire cdf_{s}, cpr_{s}; wire [{SH-1}:0] csh_{s}; wire [{ID-1}:0] id_{s}; wire la_{s}, va_{s};")
        L.append(f"  reg  [{A-1}:0] aq_{s}; reg  [{B-1}:0] bq_{s}; reg  [{CD-1}:0] ccq_{s};")
        L.append(f"  reg  cdfq_{s}, cprq_{s}; reg  [{SH-1}:0] cshq_{s}; reg  [{ID-1}:0] idq_{s}; reg  laq_{s}, vaq_{s};")

# boundary registers: one flop stage on every PE output
L.append("  always @(posedge clock) begin")
for r in range(N):
    for c in range(N):
        s = f"{r}_{c}"
        L.append(f"    aq_{s} <= a_{s}; bq_{s} <= b_{s}; ccq_{s} <= cc_{s};")
        L.append(f"    cdfq_{s} <= cdf_{s}; cprq_{s} <= cpr_{s}; cshq_{s} <= csh_{s}; idq_{s} <= id_{s}; laq_{s} <= la_{s}; vaq_{s} <= va_{s};")
L.append("  end")

# instantiate PEs; inputs come from the REGISTERED outputs of the upstream PE
for r in range(N):
    for c in range(N):
        s = f"{r}_{c}"
        ina  = f"io_in_a_{r}" if c == 0 else f"aq_{r}_{c-1}"
        inb  = f"io_in_b_{c}" if r == 0 else f"bq_{r-1}_{c}"
        ind  = f"io_in_d_{c}" if r == 0 else f"ccq_{r-1}_{c}"
        icdf = f"io_in_control_{c}_dataflow"  if r == 0 else f"cdfq_{r-1}_{c}"
        icpr = f"io_in_control_{c}_propagate" if r == 0 else f"cprq_{r-1}_{c}"
        icsh = f"io_in_control_{c}_shift"     if r == 0 else f"cshq_{r-1}_{c}"
        iid  = f"io_in_id_{c}"    if r == 0 else f"idq_{r-1}_{c}"
        ila  = f"io_in_last_{c}"  if r == 0 else f"laq_{r-1}_{c}"
        iva  = f"io_in_valid_{c}" if r == 0 else f"vaq_{r-1}_{c}"
        L.append(f"  PE_256 pe_{s}(.clock(clock),")
        L.append(f"    .io_in_a({ina}),.io_in_b({inb}),.io_in_d({ind}),")
        L.append(f"    .io_out_a(a_{s}),.io_out_b(b_{s}),.io_out_c(cc_{s}),")
        L.append(f"    .io_in_control_dataflow({icdf}),.io_in_control_propagate({icpr}),.io_in_control_shift({icsh}),")
        L.append(f"    .io_out_control_dataflow(cdf_{s}),.io_out_control_propagate(cpr_{s}),.io_out_control_shift(csh_{s}),")
        L.append(f"    .io_in_id({iid}),.io_out_id(id_{s}),.io_in_last({ila}),.io_out_last(la_{s}),")
        L.append(f"    .io_in_valid({iva}),.io_out_valid(va_{s}));")

# cluster outputs are the REGISTERED edge-PE outputs (so the next level sees a registered boundary)
for r in range(N):
    L.append(f"  assign io_out_a_{r} = aq_{r}_{N-1};")
for c in range(N):
    t = N - 1
    L.append(f"  assign io_out_b_{c} = bq_{t}_{c}; assign io_out_c_{c} = ccq_{t}_{c};")
    L.append(f"  assign io_out_control_{c}_dataflow = cdfq_{t}_{c}; assign io_out_control_{c}_propagate = cprq_{t}_{c}; assign io_out_control_{c}_shift = cshq_{t}_{c};")
    L.append(f"  assign io_out_id_{c} = idq_{t}_{c}; assign io_out_last_{c} = laq_{t}_{c}; assign io_out_valid_{c} = vaq_{t}_{c};")
L.append("endmodule")
open(f"{OUT}/{NAME}.v", "w").write("\n".join(L) + "\n")

# ---- 3. grid placement tcl (PE[r][c] at slot (c,r), row 0 bottom) ----
PE = 19.647
CH = 2.0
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
print(f"  wrote {NAME}.v ({N*N} PE_256, registered boundaries), PE_256_bb.v, cluster_grid.tcl")
print(f"  grid span ~{span:.0f}um (die ~{span+8:.0f}um), PE pitch {PITCH:.2f}um, {CH}um channels")
