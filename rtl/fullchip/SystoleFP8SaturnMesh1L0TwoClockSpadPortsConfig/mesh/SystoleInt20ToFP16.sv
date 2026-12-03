// Systole full-chip glue (2026-11-15): a signed 20-bit integer to IEEE 754 binary16 (FP16), round to nearest
// even, overflow to infinity. Combinational; the Mesh wrapper registers its output.
// Used on the hardened integer array's c and b outputs, so the frozen FP16 accumulator receives FP16 values.
// Exact for magnitudes up to 2048 (11 significant bits); above that the result is rounded; at or above
// 65520 (after rounding) it is infinity. Zero gives +0.
module SystoleInt20ToFP16(
  input  [19:0] in,
  output [15:0] out
);
  wire        sign = in[19];
  wire [19:0] mag  = sign ? (~in + 20'd1) : in;   // |-524288| = 524288 fits in 20 bits unsigned

  // position of the leading one (0..19)
  reg  [4:0] lead;
  integer i;
  always @* begin
    lead = 5'd0;
    for (i = 0; i < 20; i = i + 1)
      if (mag[i]) lead = i[4:0];
  end

  // normalize so the leading one sits at bit 19, then the 10 fraction bits are [18:9],
  // the guard bit is [8] and the sticky bits are [7:0]
  wire [19:0] norm   = mag << (5'd19 - lead);
  wire [9:0]  frac   = norm[18:9];
  wire        guard  = norm[8];
  wire        sticky = |norm[7:0];
  wire        round_up = guard & (sticky | frac[0]);
  wire [10:0] frac_r = {1'b0, frac} + {10'd0, round_up};       // a carry out means the mantissa overflowed
  wire [5:0]  exp_r  = {1'b0, lead} + 6'd15 + {5'd0, frac_r[10]};
  wire        is_zero = (mag == 20'd0);
  wire        is_inf  = (exp_r >= 6'd31);

  assign out = is_zero ? 16'h0000 :
               is_inf  ? {sign, 5'h1f, 10'h000} :
                         {sign, exp_r[4:0], frac_r[9:0]};
endmodule
