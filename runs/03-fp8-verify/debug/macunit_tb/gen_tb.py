#!/usr/bin/env python3
"""Generate an iverilog testbench for the FP8 MacUnit (E4M3 in, FP16 accumulate).
Drives io_in_a/b (E4M3), io_in_c (FP16), checks io_out_d (FP16) against an exact golden.
Only exactly-representable operands/results are used, so out_d must match bit-exactly."""

def enc(v, expW, sigW):
    mantBits = sigW - 1
    bias = (1 << (expW - 1)) - 1
    if v == 0.0:
        return 0
    sign = 1 if v < 0 else 0
    a = abs(v); e = 0
    while a >= 2.0: a /= 2.0; e += 1
    while a < 1.0:  a *= 2.0; e -= 1
    mant = round((a - 1.0) * (1 << mantBits))
    be = e + bias
    assert 1 <= be <= (1 << expW) - 2, f"exp out of range for {v}"
    return (sign << (expW + mantBits)) | (be << mantBits) | mant

# (a, b, c) with a,b in E4M3 range, results exact in FP16
VECS = [
    (2.0, 3.0, 1.0),    # 7
    (1.5, 2.0, 0.5),    # 3.5
    (-2.0, 3.0, 4.0),   # -2
    (4.0, 4.0, 0.0),    # 16
    (0.5, 0.5, 1.0),    # 1.25
    (7.0, 2.0, -3.0),   # 11
    (0.0, 5.0, 3.0),    # 3
    (1.0, 1.0, 1.0),    # 2
    (-1.5, -2.0, 0.0),  # 3
    (3.0, 0.25, 0.5),   # 1.25
    (6.0, 4.0, -8.0),   # 16
    (0.25, 0.5, 0.125), # 0.25
    (-4.0, 2.0, 10.0),  # 2
    (5.0, 5.0, 0.0),    # 25
]

lines = []
lines.append("module tb;")
lines.append("  reg [7:0] a, b; reg [15:0] c; wire [15:0] d; integer errors = 0;")
lines.append("  MacUnit dut(.io_in_a_bits(a), .io_in_b_bits(b), .io_in_c_bits(c), .io_out_d_bits(d));")
lines.append("  task chk(input [7:0] ta, input [7:0] tb, input [15:0] tc, input [15:0] exp,")
lines.append("           input [255:0] nm); begin")
lines.append("    a=ta; b=tb; c=tc; #2;")
lines.append("    if (d === exp) $display(\"PASS %0s  out=%h\", nm, d);")
lines.append("    else begin $display(\"FAIL %0s  a=%h b=%h c=%h got=%h exp=%h\", nm, ta,tb,tc,d,exp); errors=errors+1; end")
lines.append("  end endtask")
lines.append("  initial begin")
for (a, b, c) in VECS:
    ea, eb, ec = enc(a, 4, 4), enc(b, 4, 4), enc(c, 5, 11)
    gold = enc(c + a * b, 5, 11)
    nm = f"{a}*{b}+{c}={c + a*b}"
    lines.append(f'    chk(8\'h{ea:02x}, 8\'h{eb:02x}, 16\'h{ec:04x}, 16\'h{gold:04x}, "{nm}");')
lines.append(f'    if (errors==0) $display("\\n==== ALL {len(VECS)} FP8 MAC VECTORS PASS ====");')
lines.append('    else $display("\\n==== %0d FAILURES ====", errors);')
lines.append("    $finish; end")
lines.append("endmodule")

with open("tb.v", "w") as f:
    f.write("\n".join(lines) + "\n")
print(f"wrote tb.v with {len(VECS)} vectors")
