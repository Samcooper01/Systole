// Auto-generated 4x4 PE cluster. PE[r][c] = pe_r_c, row 0 at bottom.
module PECluster4(
  input clock, input reset,
  input  [7:0] io_in_a_0_bits, output [7:0] io_out_a_0_bits,
  input  [7:0] io_in_a_1_bits, output [7:0] io_out_a_1_bits,
  input  [7:0] io_in_a_2_bits, output [7:0] io_out_a_2_bits,
  input  [7:0] io_in_a_3_bits, output [7:0] io_out_a_3_bits,
  input  [15:0] io_in_b_0_bits, output [15:0] io_out_b_0_bits,
  input  [15:0] io_in_d_0_bits, output [15:0] io_out_c_0_bits,
  input  io_in_control_0_dataflow, input io_in_control_0_propagate, input [3:0] io_in_control_0_shift,
  output io_out_control_0_dataflow, output io_out_control_0_propagate, output [3:0] io_out_control_0_shift,
  input  [2:0] io_in_id_0, output [2:0] io_out_id_0,
  input  io_in_last_0,  output io_out_last_0,
  input  io_in_valid_0, output io_out_valid_0,
  input  [15:0] io_in_b_1_bits, output [15:0] io_out_b_1_bits,
  input  [15:0] io_in_d_1_bits, output [15:0] io_out_c_1_bits,
  input  io_in_control_1_dataflow, input io_in_control_1_propagate, input [3:0] io_in_control_1_shift,
  output io_out_control_1_dataflow, output io_out_control_1_propagate, output [3:0] io_out_control_1_shift,
  input  [2:0] io_in_id_1, output [2:0] io_out_id_1,
  input  io_in_last_1,  output io_out_last_1,
  input  io_in_valid_1, output io_out_valid_1,
  input  [15:0] io_in_b_2_bits, output [15:0] io_out_b_2_bits,
  input  [15:0] io_in_d_2_bits, output [15:0] io_out_c_2_bits,
  input  io_in_control_2_dataflow, input io_in_control_2_propagate, input [3:0] io_in_control_2_shift,
  output io_out_control_2_dataflow, output io_out_control_2_propagate, output [3:0] io_out_control_2_shift,
  input  [2:0] io_in_id_2, output [2:0] io_out_id_2,
  input  io_in_last_2,  output io_out_last_2,
  input  io_in_valid_2, output io_out_valid_2,
  input  [15:0] io_in_b_3_bits, output [15:0] io_out_b_3_bits,
  input  [15:0] io_in_d_3_bits, output [15:0] io_out_c_3_bits,
  input  io_in_control_3_dataflow, input io_in_control_3_propagate, input [3:0] io_in_control_3_shift,
  output io_out_control_3_dataflow, output io_out_control_3_propagate, output [3:0] io_out_control_3_shift,
  input  [2:0] io_in_id_3, output [2:0] io_out_id_3,
  input  io_in_last_3,  output io_out_last_3,
  input  io_in_valid_3, output io_out_valid_3
);
  wire [7:0] a_0_0; wire [15:0] b_0_0; wire [15:0] cc_0_0;
  wire cdf_0_0, cpr_0_0; wire [3:0] csh_0_0; wire [2:0] id_0_0; wire la_0_0, va_0_0;
  wire [7:0] a_0_1; wire [15:0] b_0_1; wire [15:0] cc_0_1;
  wire cdf_0_1, cpr_0_1; wire [3:0] csh_0_1; wire [2:0] id_0_1; wire la_0_1, va_0_1;
  wire [7:0] a_0_2; wire [15:0] b_0_2; wire [15:0] cc_0_2;
  wire cdf_0_2, cpr_0_2; wire [3:0] csh_0_2; wire [2:0] id_0_2; wire la_0_2, va_0_2;
  wire [7:0] a_0_3; wire [15:0] b_0_3; wire [15:0] cc_0_3;
  wire cdf_0_3, cpr_0_3; wire [3:0] csh_0_3; wire [2:0] id_0_3; wire la_0_3, va_0_3;
  wire [7:0] a_1_0; wire [15:0] b_1_0; wire [15:0] cc_1_0;
  wire cdf_1_0, cpr_1_0; wire [3:0] csh_1_0; wire [2:0] id_1_0; wire la_1_0, va_1_0;
  wire [7:0] a_1_1; wire [15:0] b_1_1; wire [15:0] cc_1_1;
  wire cdf_1_1, cpr_1_1; wire [3:0] csh_1_1; wire [2:0] id_1_1; wire la_1_1, va_1_1;
  wire [7:0] a_1_2; wire [15:0] b_1_2; wire [15:0] cc_1_2;
  wire cdf_1_2, cpr_1_2; wire [3:0] csh_1_2; wire [2:0] id_1_2; wire la_1_2, va_1_2;
  wire [7:0] a_1_3; wire [15:0] b_1_3; wire [15:0] cc_1_3;
  wire cdf_1_3, cpr_1_3; wire [3:0] csh_1_3; wire [2:0] id_1_3; wire la_1_3, va_1_3;
  wire [7:0] a_2_0; wire [15:0] b_2_0; wire [15:0] cc_2_0;
  wire cdf_2_0, cpr_2_0; wire [3:0] csh_2_0; wire [2:0] id_2_0; wire la_2_0, va_2_0;
  wire [7:0] a_2_1; wire [15:0] b_2_1; wire [15:0] cc_2_1;
  wire cdf_2_1, cpr_2_1; wire [3:0] csh_2_1; wire [2:0] id_2_1; wire la_2_1, va_2_1;
  wire [7:0] a_2_2; wire [15:0] b_2_2; wire [15:0] cc_2_2;
  wire cdf_2_2, cpr_2_2; wire [3:0] csh_2_2; wire [2:0] id_2_2; wire la_2_2, va_2_2;
  wire [7:0] a_2_3; wire [15:0] b_2_3; wire [15:0] cc_2_3;
  wire cdf_2_3, cpr_2_3; wire [3:0] csh_2_3; wire [2:0] id_2_3; wire la_2_3, va_2_3;
  wire [7:0] a_3_0; wire [15:0] b_3_0; wire [15:0] cc_3_0;
  wire cdf_3_0, cpr_3_0; wire [3:0] csh_3_0; wire [2:0] id_3_0; wire la_3_0, va_3_0;
  wire [7:0] a_3_1; wire [15:0] b_3_1; wire [15:0] cc_3_1;
  wire cdf_3_1, cpr_3_1; wire [3:0] csh_3_1; wire [2:0] id_3_1; wire la_3_1, va_3_1;
  wire [7:0] a_3_2; wire [15:0] b_3_2; wire [15:0] cc_3_2;
  wire cdf_3_2, cpr_3_2; wire [3:0] csh_3_2; wire [2:0] id_3_2; wire la_3_2, va_3_2;
  wire [7:0] a_3_3; wire [15:0] b_3_3; wire [15:0] cc_3_3;
  wire cdf_3_3, cpr_3_3; wire [3:0] csh_3_3; wire [2:0] id_3_3; wire la_3_3, va_3_3;
  PE_16384 pe_0_0(.clock(clock),.reset(reset),
    .io_in_a_bits(io_in_a_0_bits),.io_in_b_bits(io_in_b_0_bits),.io_in_d_bits(io_in_d_0_bits),
    .io_out_a_bits(a_0_0),.io_out_b_bits(b_0_0),.io_out_c_bits(cc_0_0),
    .io_in_control_dataflow(io_in_control_0_dataflow),.io_in_control_propagate(io_in_control_0_propagate),.io_in_control_shift(io_in_control_0_shift),
    .io_out_control_dataflow(cdf_0_0),.io_out_control_propagate(cpr_0_0),.io_out_control_shift(csh_0_0),
    .io_in_id(io_in_id_0),.io_out_id(id_0_0),.io_in_last(io_in_last_0),.io_out_last(la_0_0),
    .io_in_valid(io_in_valid_0),.io_out_valid(va_0_0));
  PE_16384 pe_0_1(.clock(clock),.reset(reset),
    .io_in_a_bits(a_0_0),.io_in_b_bits(io_in_b_1_bits),.io_in_d_bits(io_in_d_1_bits),
    .io_out_a_bits(a_0_1),.io_out_b_bits(b_0_1),.io_out_c_bits(cc_0_1),
    .io_in_control_dataflow(io_in_control_1_dataflow),.io_in_control_propagate(io_in_control_1_propagate),.io_in_control_shift(io_in_control_1_shift),
    .io_out_control_dataflow(cdf_0_1),.io_out_control_propagate(cpr_0_1),.io_out_control_shift(csh_0_1),
    .io_in_id(io_in_id_1),.io_out_id(id_0_1),.io_in_last(io_in_last_1),.io_out_last(la_0_1),
    .io_in_valid(io_in_valid_1),.io_out_valid(va_0_1));
  PE_16384 pe_0_2(.clock(clock),.reset(reset),
    .io_in_a_bits(a_0_1),.io_in_b_bits(io_in_b_2_bits),.io_in_d_bits(io_in_d_2_bits),
    .io_out_a_bits(a_0_2),.io_out_b_bits(b_0_2),.io_out_c_bits(cc_0_2),
    .io_in_control_dataflow(io_in_control_2_dataflow),.io_in_control_propagate(io_in_control_2_propagate),.io_in_control_shift(io_in_control_2_shift),
    .io_out_control_dataflow(cdf_0_2),.io_out_control_propagate(cpr_0_2),.io_out_control_shift(csh_0_2),
    .io_in_id(io_in_id_2),.io_out_id(id_0_2),.io_in_last(io_in_last_2),.io_out_last(la_0_2),
    .io_in_valid(io_in_valid_2),.io_out_valid(va_0_2));
  PE_16384 pe_0_3(.clock(clock),.reset(reset),
    .io_in_a_bits(a_0_2),.io_in_b_bits(io_in_b_3_bits),.io_in_d_bits(io_in_d_3_bits),
    .io_out_a_bits(a_0_3),.io_out_b_bits(b_0_3),.io_out_c_bits(cc_0_3),
    .io_in_control_dataflow(io_in_control_3_dataflow),.io_in_control_propagate(io_in_control_3_propagate),.io_in_control_shift(io_in_control_3_shift),
    .io_out_control_dataflow(cdf_0_3),.io_out_control_propagate(cpr_0_3),.io_out_control_shift(csh_0_3),
    .io_in_id(io_in_id_3),.io_out_id(id_0_3),.io_in_last(io_in_last_3),.io_out_last(la_0_3),
    .io_in_valid(io_in_valid_3),.io_out_valid(va_0_3));
  PE_16384 pe_1_0(.clock(clock),.reset(reset),
    .io_in_a_bits(io_in_a_1_bits),.io_in_b_bits(b_0_0),.io_in_d_bits(cc_0_0),
    .io_out_a_bits(a_1_0),.io_out_b_bits(b_1_0),.io_out_c_bits(cc_1_0),
    .io_in_control_dataflow(cdf_0_0),.io_in_control_propagate(cpr_0_0),.io_in_control_shift(csh_0_0),
    .io_out_control_dataflow(cdf_1_0),.io_out_control_propagate(cpr_1_0),.io_out_control_shift(csh_1_0),
    .io_in_id(id_0_0),.io_out_id(id_1_0),.io_in_last(la_0_0),.io_out_last(la_1_0),
    .io_in_valid(va_0_0),.io_out_valid(va_1_0));
  PE_16384 pe_1_1(.clock(clock),.reset(reset),
    .io_in_a_bits(a_1_0),.io_in_b_bits(b_0_1),.io_in_d_bits(cc_0_1),
    .io_out_a_bits(a_1_1),.io_out_b_bits(b_1_1),.io_out_c_bits(cc_1_1),
    .io_in_control_dataflow(cdf_0_1),.io_in_control_propagate(cpr_0_1),.io_in_control_shift(csh_0_1),
    .io_out_control_dataflow(cdf_1_1),.io_out_control_propagate(cpr_1_1),.io_out_control_shift(csh_1_1),
    .io_in_id(id_0_1),.io_out_id(id_1_1),.io_in_last(la_0_1),.io_out_last(la_1_1),
    .io_in_valid(va_0_1),.io_out_valid(va_1_1));
  PE_16384 pe_1_2(.clock(clock),.reset(reset),
    .io_in_a_bits(a_1_1),.io_in_b_bits(b_0_2),.io_in_d_bits(cc_0_2),
    .io_out_a_bits(a_1_2),.io_out_b_bits(b_1_2),.io_out_c_bits(cc_1_2),
    .io_in_control_dataflow(cdf_0_2),.io_in_control_propagate(cpr_0_2),.io_in_control_shift(csh_0_2),
    .io_out_control_dataflow(cdf_1_2),.io_out_control_propagate(cpr_1_2),.io_out_control_shift(csh_1_2),
    .io_in_id(id_0_2),.io_out_id(id_1_2),.io_in_last(la_0_2),.io_out_last(la_1_2),
    .io_in_valid(va_0_2),.io_out_valid(va_1_2));
  PE_16384 pe_1_3(.clock(clock),.reset(reset),
    .io_in_a_bits(a_1_2),.io_in_b_bits(b_0_3),.io_in_d_bits(cc_0_3),
    .io_out_a_bits(a_1_3),.io_out_b_bits(b_1_3),.io_out_c_bits(cc_1_3),
    .io_in_control_dataflow(cdf_0_3),.io_in_control_propagate(cpr_0_3),.io_in_control_shift(csh_0_3),
    .io_out_control_dataflow(cdf_1_3),.io_out_control_propagate(cpr_1_3),.io_out_control_shift(csh_1_3),
    .io_in_id(id_0_3),.io_out_id(id_1_3),.io_in_last(la_0_3),.io_out_last(la_1_3),
    .io_in_valid(va_0_3),.io_out_valid(va_1_3));
  PE_16384 pe_2_0(.clock(clock),.reset(reset),
    .io_in_a_bits(io_in_a_2_bits),.io_in_b_bits(b_1_0),.io_in_d_bits(cc_1_0),
    .io_out_a_bits(a_2_0),.io_out_b_bits(b_2_0),.io_out_c_bits(cc_2_0),
    .io_in_control_dataflow(cdf_1_0),.io_in_control_propagate(cpr_1_0),.io_in_control_shift(csh_1_0),
    .io_out_control_dataflow(cdf_2_0),.io_out_control_propagate(cpr_2_0),.io_out_control_shift(csh_2_0),
    .io_in_id(id_1_0),.io_out_id(id_2_0),.io_in_last(la_1_0),.io_out_last(la_2_0),
    .io_in_valid(va_1_0),.io_out_valid(va_2_0));
  PE_16384 pe_2_1(.clock(clock),.reset(reset),
    .io_in_a_bits(a_2_0),.io_in_b_bits(b_1_1),.io_in_d_bits(cc_1_1),
    .io_out_a_bits(a_2_1),.io_out_b_bits(b_2_1),.io_out_c_bits(cc_2_1),
    .io_in_control_dataflow(cdf_1_1),.io_in_control_propagate(cpr_1_1),.io_in_control_shift(csh_1_1),
    .io_out_control_dataflow(cdf_2_1),.io_out_control_propagate(cpr_2_1),.io_out_control_shift(csh_2_1),
    .io_in_id(id_1_1),.io_out_id(id_2_1),.io_in_last(la_1_1),.io_out_last(la_2_1),
    .io_in_valid(va_1_1),.io_out_valid(va_2_1));
  PE_16384 pe_2_2(.clock(clock),.reset(reset),
    .io_in_a_bits(a_2_1),.io_in_b_bits(b_1_2),.io_in_d_bits(cc_1_2),
    .io_out_a_bits(a_2_2),.io_out_b_bits(b_2_2),.io_out_c_bits(cc_2_2),
    .io_in_control_dataflow(cdf_1_2),.io_in_control_propagate(cpr_1_2),.io_in_control_shift(csh_1_2),
    .io_out_control_dataflow(cdf_2_2),.io_out_control_propagate(cpr_2_2),.io_out_control_shift(csh_2_2),
    .io_in_id(id_1_2),.io_out_id(id_2_2),.io_in_last(la_1_2),.io_out_last(la_2_2),
    .io_in_valid(va_1_2),.io_out_valid(va_2_2));
  PE_16384 pe_2_3(.clock(clock),.reset(reset),
    .io_in_a_bits(a_2_2),.io_in_b_bits(b_1_3),.io_in_d_bits(cc_1_3),
    .io_out_a_bits(a_2_3),.io_out_b_bits(b_2_3),.io_out_c_bits(cc_2_3),
    .io_in_control_dataflow(cdf_1_3),.io_in_control_propagate(cpr_1_3),.io_in_control_shift(csh_1_3),
    .io_out_control_dataflow(cdf_2_3),.io_out_control_propagate(cpr_2_3),.io_out_control_shift(csh_2_3),
    .io_in_id(id_1_3),.io_out_id(id_2_3),.io_in_last(la_1_3),.io_out_last(la_2_3),
    .io_in_valid(va_1_3),.io_out_valid(va_2_3));
  PE_16384 pe_3_0(.clock(clock),.reset(reset),
    .io_in_a_bits(io_in_a_3_bits),.io_in_b_bits(b_2_0),.io_in_d_bits(cc_2_0),
    .io_out_a_bits(a_3_0),.io_out_b_bits(b_3_0),.io_out_c_bits(cc_3_0),
    .io_in_control_dataflow(cdf_2_0),.io_in_control_propagate(cpr_2_0),.io_in_control_shift(csh_2_0),
    .io_out_control_dataflow(cdf_3_0),.io_out_control_propagate(cpr_3_0),.io_out_control_shift(csh_3_0),
    .io_in_id(id_2_0),.io_out_id(id_3_0),.io_in_last(la_2_0),.io_out_last(la_3_0),
    .io_in_valid(va_2_0),.io_out_valid(va_3_0));
  PE_16384 pe_3_1(.clock(clock),.reset(reset),
    .io_in_a_bits(a_3_0),.io_in_b_bits(b_2_1),.io_in_d_bits(cc_2_1),
    .io_out_a_bits(a_3_1),.io_out_b_bits(b_3_1),.io_out_c_bits(cc_3_1),
    .io_in_control_dataflow(cdf_2_1),.io_in_control_propagate(cpr_2_1),.io_in_control_shift(csh_2_1),
    .io_out_control_dataflow(cdf_3_1),.io_out_control_propagate(cpr_3_1),.io_out_control_shift(csh_3_1),
    .io_in_id(id_2_1),.io_out_id(id_3_1),.io_in_last(la_2_1),.io_out_last(la_3_1),
    .io_in_valid(va_2_1),.io_out_valid(va_3_1));
  PE_16384 pe_3_2(.clock(clock),.reset(reset),
    .io_in_a_bits(a_3_1),.io_in_b_bits(b_2_2),.io_in_d_bits(cc_2_2),
    .io_out_a_bits(a_3_2),.io_out_b_bits(b_3_2),.io_out_c_bits(cc_3_2),
    .io_in_control_dataflow(cdf_2_2),.io_in_control_propagate(cpr_2_2),.io_in_control_shift(csh_2_2),
    .io_out_control_dataflow(cdf_3_2),.io_out_control_propagate(cpr_3_2),.io_out_control_shift(csh_3_2),
    .io_in_id(id_2_2),.io_out_id(id_3_2),.io_in_last(la_2_2),.io_out_last(la_3_2),
    .io_in_valid(va_2_2),.io_out_valid(va_3_2));
  PE_16384 pe_3_3(.clock(clock),.reset(reset),
    .io_in_a_bits(a_3_2),.io_in_b_bits(b_2_3),.io_in_d_bits(cc_2_3),
    .io_out_a_bits(a_3_3),.io_out_b_bits(b_3_3),.io_out_c_bits(cc_3_3),
    .io_in_control_dataflow(cdf_2_3),.io_in_control_propagate(cpr_2_3),.io_in_control_shift(csh_2_3),
    .io_out_control_dataflow(cdf_3_3),.io_out_control_propagate(cpr_3_3),.io_out_control_shift(csh_3_3),
    .io_in_id(id_2_3),.io_out_id(id_3_3),.io_in_last(la_2_3),.io_out_last(la_3_3),
    .io_in_valid(va_2_3),.io_out_valid(va_3_3));
  assign io_out_a_0_bits = a_0_3;
  assign io_out_a_1_bits = a_1_3;
  assign io_out_a_2_bits = a_2_3;
  assign io_out_a_3_bits = a_3_3;
  assign io_out_b_0_bits = b_3_0; assign io_out_c_0_bits = cc_3_0;
  assign io_out_control_0_dataflow = cdf_3_0; assign io_out_control_0_propagate = cpr_3_0; assign io_out_control_0_shift = csh_3_0;
  assign io_out_id_0 = id_3_0; assign io_out_last_0 = la_3_0; assign io_out_valid_0 = va_3_0;
  assign io_out_b_1_bits = b_3_1; assign io_out_c_1_bits = cc_3_1;
  assign io_out_control_1_dataflow = cdf_3_1; assign io_out_control_1_propagate = cpr_3_1; assign io_out_control_1_shift = csh_3_1;
  assign io_out_id_1 = id_3_1; assign io_out_last_1 = la_3_1; assign io_out_valid_1 = va_3_1;
  assign io_out_b_2_bits = b_3_2; assign io_out_c_2_bits = cc_3_2;
  assign io_out_control_2_dataflow = cdf_3_2; assign io_out_control_2_propagate = cpr_3_2; assign io_out_control_2_shift = csh_3_2;
  assign io_out_id_2 = id_3_2; assign io_out_last_2 = la_3_2; assign io_out_valid_2 = va_3_2;
  assign io_out_b_3_bits = b_3_3; assign io_out_c_3_bits = cc_3_3;
  assign io_out_control_3_dataflow = cdf_3_3; assign io_out_control_3_propagate = cpr_3_3; assign io_out_control_3_shift = csh_3_3;
  assign io_out_id_3 = id_3_3; assign io_out_last_3 = la_3_3; assign io_out_valid_3 = va_3_3;
endmodule
