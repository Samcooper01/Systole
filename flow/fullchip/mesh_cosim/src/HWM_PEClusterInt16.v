// Auto-generated 4x4 tiling of HWM_PEClusterInt4 (each 4 rows x 4 cols) -> 16 rows x 16 cols.
// blk_r_c at grid (col c, row r), row 0 at bottom. Pure abutment: no registers added here
// (every PE output is already registered inside the C1 cluster).
module HWM_PEClusterInt16(
  input clock,
  input  [7:0] io_in_a_0, output [7:0] io_out_a_0,
  input  [7:0] io_in_a_1, output [7:0] io_out_a_1,
  input  [7:0] io_in_a_2, output [7:0] io_out_a_2,
  input  [7:0] io_in_a_3, output [7:0] io_out_a_3,
  input  [7:0] io_in_a_4, output [7:0] io_out_a_4,
  input  [7:0] io_in_a_5, output [7:0] io_out_a_5,
  input  [7:0] io_in_a_6, output [7:0] io_out_a_6,
  input  [7:0] io_in_a_7, output [7:0] io_out_a_7,
  input  [7:0] io_in_a_8, output [7:0] io_out_a_8,
  input  [7:0] io_in_a_9, output [7:0] io_out_a_9,
  input  [7:0] io_in_a_10, output [7:0] io_out_a_10,
  input  [7:0] io_in_a_11, output [7:0] io_out_a_11,
  input  [7:0] io_in_a_12, output [7:0] io_out_a_12,
  input  [7:0] io_in_a_13, output [7:0] io_out_a_13,
  input  [7:0] io_in_a_14, output [7:0] io_out_a_14,
  input  [7:0] io_in_a_15, output [7:0] io_out_a_15,
  input  [19:0] io_in_b_0, output [19:0] io_out_b_0,
  input  [19:0] io_in_d_0, output [19:0] io_out_c_0,
  input  io_in_control_0_dataflow, input io_in_control_0_propagate, input [4:0] io_in_control_0_shift,
  output io_out_control_0_dataflow, output io_out_control_0_propagate, output [4:0] io_out_control_0_shift,
  input  [2:0] io_in_id_0, output [2:0] io_out_id_0,
  input  io_in_last_0,  output io_out_last_0,
  input  io_in_valid_0, output io_out_valid_0,
  input  [19:0] io_in_b_1, output [19:0] io_out_b_1,
  input  [19:0] io_in_d_1, output [19:0] io_out_c_1,
  input  io_in_control_1_dataflow, input io_in_control_1_propagate, input [4:0] io_in_control_1_shift,
  output io_out_control_1_dataflow, output io_out_control_1_propagate, output [4:0] io_out_control_1_shift,
  input  [2:0] io_in_id_1, output [2:0] io_out_id_1,
  input  io_in_last_1,  output io_out_last_1,
  input  io_in_valid_1, output io_out_valid_1,
  input  [19:0] io_in_b_2, output [19:0] io_out_b_2,
  input  [19:0] io_in_d_2, output [19:0] io_out_c_2,
  input  io_in_control_2_dataflow, input io_in_control_2_propagate, input [4:0] io_in_control_2_shift,
  output io_out_control_2_dataflow, output io_out_control_2_propagate, output [4:0] io_out_control_2_shift,
  input  [2:0] io_in_id_2, output [2:0] io_out_id_2,
  input  io_in_last_2,  output io_out_last_2,
  input  io_in_valid_2, output io_out_valid_2,
  input  [19:0] io_in_b_3, output [19:0] io_out_b_3,
  input  [19:0] io_in_d_3, output [19:0] io_out_c_3,
  input  io_in_control_3_dataflow, input io_in_control_3_propagate, input [4:0] io_in_control_3_shift,
  output io_out_control_3_dataflow, output io_out_control_3_propagate, output [4:0] io_out_control_3_shift,
  input  [2:0] io_in_id_3, output [2:0] io_out_id_3,
  input  io_in_last_3,  output io_out_last_3,
  input  io_in_valid_3, output io_out_valid_3,
  input  [19:0] io_in_b_4, output [19:0] io_out_b_4,
  input  [19:0] io_in_d_4, output [19:0] io_out_c_4,
  input  io_in_control_4_dataflow, input io_in_control_4_propagate, input [4:0] io_in_control_4_shift,
  output io_out_control_4_dataflow, output io_out_control_4_propagate, output [4:0] io_out_control_4_shift,
  input  [2:0] io_in_id_4, output [2:0] io_out_id_4,
  input  io_in_last_4,  output io_out_last_4,
  input  io_in_valid_4, output io_out_valid_4,
  input  [19:0] io_in_b_5, output [19:0] io_out_b_5,
  input  [19:0] io_in_d_5, output [19:0] io_out_c_5,
  input  io_in_control_5_dataflow, input io_in_control_5_propagate, input [4:0] io_in_control_5_shift,
  output io_out_control_5_dataflow, output io_out_control_5_propagate, output [4:0] io_out_control_5_shift,
  input  [2:0] io_in_id_5, output [2:0] io_out_id_5,
  input  io_in_last_5,  output io_out_last_5,
  input  io_in_valid_5, output io_out_valid_5,
  input  [19:0] io_in_b_6, output [19:0] io_out_b_6,
  input  [19:0] io_in_d_6, output [19:0] io_out_c_6,
  input  io_in_control_6_dataflow, input io_in_control_6_propagate, input [4:0] io_in_control_6_shift,
  output io_out_control_6_dataflow, output io_out_control_6_propagate, output [4:0] io_out_control_6_shift,
  input  [2:0] io_in_id_6, output [2:0] io_out_id_6,
  input  io_in_last_6,  output io_out_last_6,
  input  io_in_valid_6, output io_out_valid_6,
  input  [19:0] io_in_b_7, output [19:0] io_out_b_7,
  input  [19:0] io_in_d_7, output [19:0] io_out_c_7,
  input  io_in_control_7_dataflow, input io_in_control_7_propagate, input [4:0] io_in_control_7_shift,
  output io_out_control_7_dataflow, output io_out_control_7_propagate, output [4:0] io_out_control_7_shift,
  input  [2:0] io_in_id_7, output [2:0] io_out_id_7,
  input  io_in_last_7,  output io_out_last_7,
  input  io_in_valid_7, output io_out_valid_7,
  input  [19:0] io_in_b_8, output [19:0] io_out_b_8,
  input  [19:0] io_in_d_8, output [19:0] io_out_c_8,
  input  io_in_control_8_dataflow, input io_in_control_8_propagate, input [4:0] io_in_control_8_shift,
  output io_out_control_8_dataflow, output io_out_control_8_propagate, output [4:0] io_out_control_8_shift,
  input  [2:0] io_in_id_8, output [2:0] io_out_id_8,
  input  io_in_last_8,  output io_out_last_8,
  input  io_in_valid_8, output io_out_valid_8,
  input  [19:0] io_in_b_9, output [19:0] io_out_b_9,
  input  [19:0] io_in_d_9, output [19:0] io_out_c_9,
  input  io_in_control_9_dataflow, input io_in_control_9_propagate, input [4:0] io_in_control_9_shift,
  output io_out_control_9_dataflow, output io_out_control_9_propagate, output [4:0] io_out_control_9_shift,
  input  [2:0] io_in_id_9, output [2:0] io_out_id_9,
  input  io_in_last_9,  output io_out_last_9,
  input  io_in_valid_9, output io_out_valid_9,
  input  [19:0] io_in_b_10, output [19:0] io_out_b_10,
  input  [19:0] io_in_d_10, output [19:0] io_out_c_10,
  input  io_in_control_10_dataflow, input io_in_control_10_propagate, input [4:0] io_in_control_10_shift,
  output io_out_control_10_dataflow, output io_out_control_10_propagate, output [4:0] io_out_control_10_shift,
  input  [2:0] io_in_id_10, output [2:0] io_out_id_10,
  input  io_in_last_10,  output io_out_last_10,
  input  io_in_valid_10, output io_out_valid_10,
  input  [19:0] io_in_b_11, output [19:0] io_out_b_11,
  input  [19:0] io_in_d_11, output [19:0] io_out_c_11,
  input  io_in_control_11_dataflow, input io_in_control_11_propagate, input [4:0] io_in_control_11_shift,
  output io_out_control_11_dataflow, output io_out_control_11_propagate, output [4:0] io_out_control_11_shift,
  input  [2:0] io_in_id_11, output [2:0] io_out_id_11,
  input  io_in_last_11,  output io_out_last_11,
  input  io_in_valid_11, output io_out_valid_11,
  input  [19:0] io_in_b_12, output [19:0] io_out_b_12,
  input  [19:0] io_in_d_12, output [19:0] io_out_c_12,
  input  io_in_control_12_dataflow, input io_in_control_12_propagate, input [4:0] io_in_control_12_shift,
  output io_out_control_12_dataflow, output io_out_control_12_propagate, output [4:0] io_out_control_12_shift,
  input  [2:0] io_in_id_12, output [2:0] io_out_id_12,
  input  io_in_last_12,  output io_out_last_12,
  input  io_in_valid_12, output io_out_valid_12,
  input  [19:0] io_in_b_13, output [19:0] io_out_b_13,
  input  [19:0] io_in_d_13, output [19:0] io_out_c_13,
  input  io_in_control_13_dataflow, input io_in_control_13_propagate, input [4:0] io_in_control_13_shift,
  output io_out_control_13_dataflow, output io_out_control_13_propagate, output [4:0] io_out_control_13_shift,
  input  [2:0] io_in_id_13, output [2:0] io_out_id_13,
  input  io_in_last_13,  output io_out_last_13,
  input  io_in_valid_13, output io_out_valid_13,
  input  [19:0] io_in_b_14, output [19:0] io_out_b_14,
  input  [19:0] io_in_d_14, output [19:0] io_out_c_14,
  input  io_in_control_14_dataflow, input io_in_control_14_propagate, input [4:0] io_in_control_14_shift,
  output io_out_control_14_dataflow, output io_out_control_14_propagate, output [4:0] io_out_control_14_shift,
  input  [2:0] io_in_id_14, output [2:0] io_out_id_14,
  input  io_in_last_14,  output io_out_last_14,
  input  io_in_valid_14, output io_out_valid_14,
  input  [19:0] io_in_b_15, output [19:0] io_out_b_15,
  input  [19:0] io_in_d_15, output [19:0] io_out_c_15,
  input  io_in_control_15_dataflow, input io_in_control_15_propagate, input [4:0] io_in_control_15_shift,
  output io_out_control_15_dataflow, output io_out_control_15_propagate, output [4:0] io_out_control_15_shift,
  input  [2:0] io_in_id_15, output [2:0] io_out_id_15,
  input  io_in_last_15,  output io_out_last_15,
  input  io_in_valid_15, output io_out_valid_15
);
  wire [7:0] a_0_0_0;
  wire [7:0] a_0_0_1;
  wire [7:0] a_0_0_2;
  wire [7:0] a_0_0_3;
  wire [19:0] b_0_0_0;
  wire [19:0] b_0_0_1;
  wire [19:0] b_0_0_2;
  wire [19:0] b_0_0_3;
  wire [19:0] cc_0_0_0;
  wire [19:0] cc_0_0_1;
  wire [19:0] cc_0_0_2;
  wire [19:0] cc_0_0_3;
  wire cdf_0_0_0;
  wire cdf_0_0_1;
  wire cdf_0_0_2;
  wire cdf_0_0_3;
  wire cpr_0_0_0;
  wire cpr_0_0_1;
  wire cpr_0_0_2;
  wire cpr_0_0_3;
  wire [4:0] csh_0_0_0;
  wire [4:0] csh_0_0_1;
  wire [4:0] csh_0_0_2;
  wire [4:0] csh_0_0_3;
  wire [2:0] id_0_0_0;
  wire [2:0] id_0_0_1;
  wire [2:0] id_0_0_2;
  wire [2:0] id_0_0_3;
  wire la_0_0_0;
  wire la_0_0_1;
  wire la_0_0_2;
  wire la_0_0_3;
  wire va_0_0_0;
  wire va_0_0_1;
  wire va_0_0_2;
  wire va_0_0_3;
  wire [7:0] a_0_1_0;
  wire [7:0] a_0_1_1;
  wire [7:0] a_0_1_2;
  wire [7:0] a_0_1_3;
  wire [19:0] b_0_1_0;
  wire [19:0] b_0_1_1;
  wire [19:0] b_0_1_2;
  wire [19:0] b_0_1_3;
  wire [19:0] cc_0_1_0;
  wire [19:0] cc_0_1_1;
  wire [19:0] cc_0_1_2;
  wire [19:0] cc_0_1_3;
  wire cdf_0_1_0;
  wire cdf_0_1_1;
  wire cdf_0_1_2;
  wire cdf_0_1_3;
  wire cpr_0_1_0;
  wire cpr_0_1_1;
  wire cpr_0_1_2;
  wire cpr_0_1_3;
  wire [4:0] csh_0_1_0;
  wire [4:0] csh_0_1_1;
  wire [4:0] csh_0_1_2;
  wire [4:0] csh_0_1_3;
  wire [2:0] id_0_1_0;
  wire [2:0] id_0_1_1;
  wire [2:0] id_0_1_2;
  wire [2:0] id_0_1_3;
  wire la_0_1_0;
  wire la_0_1_1;
  wire la_0_1_2;
  wire la_0_1_3;
  wire va_0_1_0;
  wire va_0_1_1;
  wire va_0_1_2;
  wire va_0_1_3;
  wire [7:0] a_0_2_0;
  wire [7:0] a_0_2_1;
  wire [7:0] a_0_2_2;
  wire [7:0] a_0_2_3;
  wire [19:0] b_0_2_0;
  wire [19:0] b_0_2_1;
  wire [19:0] b_0_2_2;
  wire [19:0] b_0_2_3;
  wire [19:0] cc_0_2_0;
  wire [19:0] cc_0_2_1;
  wire [19:0] cc_0_2_2;
  wire [19:0] cc_0_2_3;
  wire cdf_0_2_0;
  wire cdf_0_2_1;
  wire cdf_0_2_2;
  wire cdf_0_2_3;
  wire cpr_0_2_0;
  wire cpr_0_2_1;
  wire cpr_0_2_2;
  wire cpr_0_2_3;
  wire [4:0] csh_0_2_0;
  wire [4:0] csh_0_2_1;
  wire [4:0] csh_0_2_2;
  wire [4:0] csh_0_2_3;
  wire [2:0] id_0_2_0;
  wire [2:0] id_0_2_1;
  wire [2:0] id_0_2_2;
  wire [2:0] id_0_2_3;
  wire la_0_2_0;
  wire la_0_2_1;
  wire la_0_2_2;
  wire la_0_2_3;
  wire va_0_2_0;
  wire va_0_2_1;
  wire va_0_2_2;
  wire va_0_2_3;
  wire [7:0] a_0_3_0;
  wire [7:0] a_0_3_1;
  wire [7:0] a_0_3_2;
  wire [7:0] a_0_3_3;
  wire [19:0] b_0_3_0;
  wire [19:0] b_0_3_1;
  wire [19:0] b_0_3_2;
  wire [19:0] b_0_3_3;
  wire [19:0] cc_0_3_0;
  wire [19:0] cc_0_3_1;
  wire [19:0] cc_0_3_2;
  wire [19:0] cc_0_3_3;
  wire cdf_0_3_0;
  wire cdf_0_3_1;
  wire cdf_0_3_2;
  wire cdf_0_3_3;
  wire cpr_0_3_0;
  wire cpr_0_3_1;
  wire cpr_0_3_2;
  wire cpr_0_3_3;
  wire [4:0] csh_0_3_0;
  wire [4:0] csh_0_3_1;
  wire [4:0] csh_0_3_2;
  wire [4:0] csh_0_3_3;
  wire [2:0] id_0_3_0;
  wire [2:0] id_0_3_1;
  wire [2:0] id_0_3_2;
  wire [2:0] id_0_3_3;
  wire la_0_3_0;
  wire la_0_3_1;
  wire la_0_3_2;
  wire la_0_3_3;
  wire va_0_3_0;
  wire va_0_3_1;
  wire va_0_3_2;
  wire va_0_3_3;
  wire [7:0] a_1_0_0;
  wire [7:0] a_1_0_1;
  wire [7:0] a_1_0_2;
  wire [7:0] a_1_0_3;
  wire [19:0] b_1_0_0;
  wire [19:0] b_1_0_1;
  wire [19:0] b_1_0_2;
  wire [19:0] b_1_0_3;
  wire [19:0] cc_1_0_0;
  wire [19:0] cc_1_0_1;
  wire [19:0] cc_1_0_2;
  wire [19:0] cc_1_0_3;
  wire cdf_1_0_0;
  wire cdf_1_0_1;
  wire cdf_1_0_2;
  wire cdf_1_0_3;
  wire cpr_1_0_0;
  wire cpr_1_0_1;
  wire cpr_1_0_2;
  wire cpr_1_0_3;
  wire [4:0] csh_1_0_0;
  wire [4:0] csh_1_0_1;
  wire [4:0] csh_1_0_2;
  wire [4:0] csh_1_0_3;
  wire [2:0] id_1_0_0;
  wire [2:0] id_1_0_1;
  wire [2:0] id_1_0_2;
  wire [2:0] id_1_0_3;
  wire la_1_0_0;
  wire la_1_0_1;
  wire la_1_0_2;
  wire la_1_0_3;
  wire va_1_0_0;
  wire va_1_0_1;
  wire va_1_0_2;
  wire va_1_0_3;
  wire [7:0] a_1_1_0;
  wire [7:0] a_1_1_1;
  wire [7:0] a_1_1_2;
  wire [7:0] a_1_1_3;
  wire [19:0] b_1_1_0;
  wire [19:0] b_1_1_1;
  wire [19:0] b_1_1_2;
  wire [19:0] b_1_1_3;
  wire [19:0] cc_1_1_0;
  wire [19:0] cc_1_1_1;
  wire [19:0] cc_1_1_2;
  wire [19:0] cc_1_1_3;
  wire cdf_1_1_0;
  wire cdf_1_1_1;
  wire cdf_1_1_2;
  wire cdf_1_1_3;
  wire cpr_1_1_0;
  wire cpr_1_1_1;
  wire cpr_1_1_2;
  wire cpr_1_1_3;
  wire [4:0] csh_1_1_0;
  wire [4:0] csh_1_1_1;
  wire [4:0] csh_1_1_2;
  wire [4:0] csh_1_1_3;
  wire [2:0] id_1_1_0;
  wire [2:0] id_1_1_1;
  wire [2:0] id_1_1_2;
  wire [2:0] id_1_1_3;
  wire la_1_1_0;
  wire la_1_1_1;
  wire la_1_1_2;
  wire la_1_1_3;
  wire va_1_1_0;
  wire va_1_1_1;
  wire va_1_1_2;
  wire va_1_1_3;
  wire [7:0] a_1_2_0;
  wire [7:0] a_1_2_1;
  wire [7:0] a_1_2_2;
  wire [7:0] a_1_2_3;
  wire [19:0] b_1_2_0;
  wire [19:0] b_1_2_1;
  wire [19:0] b_1_2_2;
  wire [19:0] b_1_2_3;
  wire [19:0] cc_1_2_0;
  wire [19:0] cc_1_2_1;
  wire [19:0] cc_1_2_2;
  wire [19:0] cc_1_2_3;
  wire cdf_1_2_0;
  wire cdf_1_2_1;
  wire cdf_1_2_2;
  wire cdf_1_2_3;
  wire cpr_1_2_0;
  wire cpr_1_2_1;
  wire cpr_1_2_2;
  wire cpr_1_2_3;
  wire [4:0] csh_1_2_0;
  wire [4:0] csh_1_2_1;
  wire [4:0] csh_1_2_2;
  wire [4:0] csh_1_2_3;
  wire [2:0] id_1_2_0;
  wire [2:0] id_1_2_1;
  wire [2:0] id_1_2_2;
  wire [2:0] id_1_2_3;
  wire la_1_2_0;
  wire la_1_2_1;
  wire la_1_2_2;
  wire la_1_2_3;
  wire va_1_2_0;
  wire va_1_2_1;
  wire va_1_2_2;
  wire va_1_2_3;
  wire [7:0] a_1_3_0;
  wire [7:0] a_1_3_1;
  wire [7:0] a_1_3_2;
  wire [7:0] a_1_3_3;
  wire [19:0] b_1_3_0;
  wire [19:0] b_1_3_1;
  wire [19:0] b_1_3_2;
  wire [19:0] b_1_3_3;
  wire [19:0] cc_1_3_0;
  wire [19:0] cc_1_3_1;
  wire [19:0] cc_1_3_2;
  wire [19:0] cc_1_3_3;
  wire cdf_1_3_0;
  wire cdf_1_3_1;
  wire cdf_1_3_2;
  wire cdf_1_3_3;
  wire cpr_1_3_0;
  wire cpr_1_3_1;
  wire cpr_1_3_2;
  wire cpr_1_3_3;
  wire [4:0] csh_1_3_0;
  wire [4:0] csh_1_3_1;
  wire [4:0] csh_1_3_2;
  wire [4:0] csh_1_3_3;
  wire [2:0] id_1_3_0;
  wire [2:0] id_1_3_1;
  wire [2:0] id_1_3_2;
  wire [2:0] id_1_3_3;
  wire la_1_3_0;
  wire la_1_3_1;
  wire la_1_3_2;
  wire la_1_3_3;
  wire va_1_3_0;
  wire va_1_3_1;
  wire va_1_3_2;
  wire va_1_3_3;
  wire [7:0] a_2_0_0;
  wire [7:0] a_2_0_1;
  wire [7:0] a_2_0_2;
  wire [7:0] a_2_0_3;
  wire [19:0] b_2_0_0;
  wire [19:0] b_2_0_1;
  wire [19:0] b_2_0_2;
  wire [19:0] b_2_0_3;
  wire [19:0] cc_2_0_0;
  wire [19:0] cc_2_0_1;
  wire [19:0] cc_2_0_2;
  wire [19:0] cc_2_0_3;
  wire cdf_2_0_0;
  wire cdf_2_0_1;
  wire cdf_2_0_2;
  wire cdf_2_0_3;
  wire cpr_2_0_0;
  wire cpr_2_0_1;
  wire cpr_2_0_2;
  wire cpr_2_0_3;
  wire [4:0] csh_2_0_0;
  wire [4:0] csh_2_0_1;
  wire [4:0] csh_2_0_2;
  wire [4:0] csh_2_0_3;
  wire [2:0] id_2_0_0;
  wire [2:0] id_2_0_1;
  wire [2:0] id_2_0_2;
  wire [2:0] id_2_0_3;
  wire la_2_0_0;
  wire la_2_0_1;
  wire la_2_0_2;
  wire la_2_0_3;
  wire va_2_0_0;
  wire va_2_0_1;
  wire va_2_0_2;
  wire va_2_0_3;
  wire [7:0] a_2_1_0;
  wire [7:0] a_2_1_1;
  wire [7:0] a_2_1_2;
  wire [7:0] a_2_1_3;
  wire [19:0] b_2_1_0;
  wire [19:0] b_2_1_1;
  wire [19:0] b_2_1_2;
  wire [19:0] b_2_1_3;
  wire [19:0] cc_2_1_0;
  wire [19:0] cc_2_1_1;
  wire [19:0] cc_2_1_2;
  wire [19:0] cc_2_1_3;
  wire cdf_2_1_0;
  wire cdf_2_1_1;
  wire cdf_2_1_2;
  wire cdf_2_1_3;
  wire cpr_2_1_0;
  wire cpr_2_1_1;
  wire cpr_2_1_2;
  wire cpr_2_1_3;
  wire [4:0] csh_2_1_0;
  wire [4:0] csh_2_1_1;
  wire [4:0] csh_2_1_2;
  wire [4:0] csh_2_1_3;
  wire [2:0] id_2_1_0;
  wire [2:0] id_2_1_1;
  wire [2:0] id_2_1_2;
  wire [2:0] id_2_1_3;
  wire la_2_1_0;
  wire la_2_1_1;
  wire la_2_1_2;
  wire la_2_1_3;
  wire va_2_1_0;
  wire va_2_1_1;
  wire va_2_1_2;
  wire va_2_1_3;
  wire [7:0] a_2_2_0;
  wire [7:0] a_2_2_1;
  wire [7:0] a_2_2_2;
  wire [7:0] a_2_2_3;
  wire [19:0] b_2_2_0;
  wire [19:0] b_2_2_1;
  wire [19:0] b_2_2_2;
  wire [19:0] b_2_2_3;
  wire [19:0] cc_2_2_0;
  wire [19:0] cc_2_2_1;
  wire [19:0] cc_2_2_2;
  wire [19:0] cc_2_2_3;
  wire cdf_2_2_0;
  wire cdf_2_2_1;
  wire cdf_2_2_2;
  wire cdf_2_2_3;
  wire cpr_2_2_0;
  wire cpr_2_2_1;
  wire cpr_2_2_2;
  wire cpr_2_2_3;
  wire [4:0] csh_2_2_0;
  wire [4:0] csh_2_2_1;
  wire [4:0] csh_2_2_2;
  wire [4:0] csh_2_2_3;
  wire [2:0] id_2_2_0;
  wire [2:0] id_2_2_1;
  wire [2:0] id_2_2_2;
  wire [2:0] id_2_2_3;
  wire la_2_2_0;
  wire la_2_2_1;
  wire la_2_2_2;
  wire la_2_2_3;
  wire va_2_2_0;
  wire va_2_2_1;
  wire va_2_2_2;
  wire va_2_2_3;
  wire [7:0] a_2_3_0;
  wire [7:0] a_2_3_1;
  wire [7:0] a_2_3_2;
  wire [7:0] a_2_3_3;
  wire [19:0] b_2_3_0;
  wire [19:0] b_2_3_1;
  wire [19:0] b_2_3_2;
  wire [19:0] b_2_3_3;
  wire [19:0] cc_2_3_0;
  wire [19:0] cc_2_3_1;
  wire [19:0] cc_2_3_2;
  wire [19:0] cc_2_3_3;
  wire cdf_2_3_0;
  wire cdf_2_3_1;
  wire cdf_2_3_2;
  wire cdf_2_3_3;
  wire cpr_2_3_0;
  wire cpr_2_3_1;
  wire cpr_2_3_2;
  wire cpr_2_3_3;
  wire [4:0] csh_2_3_0;
  wire [4:0] csh_2_3_1;
  wire [4:0] csh_2_3_2;
  wire [4:0] csh_2_3_3;
  wire [2:0] id_2_3_0;
  wire [2:0] id_2_3_1;
  wire [2:0] id_2_3_2;
  wire [2:0] id_2_3_3;
  wire la_2_3_0;
  wire la_2_3_1;
  wire la_2_3_2;
  wire la_2_3_3;
  wire va_2_3_0;
  wire va_2_3_1;
  wire va_2_3_2;
  wire va_2_3_3;
  wire [7:0] a_3_0_0;
  wire [7:0] a_3_0_1;
  wire [7:0] a_3_0_2;
  wire [7:0] a_3_0_3;
  wire [19:0] b_3_0_0;
  wire [19:0] b_3_0_1;
  wire [19:0] b_3_0_2;
  wire [19:0] b_3_0_3;
  wire [19:0] cc_3_0_0;
  wire [19:0] cc_3_0_1;
  wire [19:0] cc_3_0_2;
  wire [19:0] cc_3_0_3;
  wire cdf_3_0_0;
  wire cdf_3_0_1;
  wire cdf_3_0_2;
  wire cdf_3_0_3;
  wire cpr_3_0_0;
  wire cpr_3_0_1;
  wire cpr_3_0_2;
  wire cpr_3_0_3;
  wire [4:0] csh_3_0_0;
  wire [4:0] csh_3_0_1;
  wire [4:0] csh_3_0_2;
  wire [4:0] csh_3_0_3;
  wire [2:0] id_3_0_0;
  wire [2:0] id_3_0_1;
  wire [2:0] id_3_0_2;
  wire [2:0] id_3_0_3;
  wire la_3_0_0;
  wire la_3_0_1;
  wire la_3_0_2;
  wire la_3_0_3;
  wire va_3_0_0;
  wire va_3_0_1;
  wire va_3_0_2;
  wire va_3_0_3;
  wire [7:0] a_3_1_0;
  wire [7:0] a_3_1_1;
  wire [7:0] a_3_1_2;
  wire [7:0] a_3_1_3;
  wire [19:0] b_3_1_0;
  wire [19:0] b_3_1_1;
  wire [19:0] b_3_1_2;
  wire [19:0] b_3_1_3;
  wire [19:0] cc_3_1_0;
  wire [19:0] cc_3_1_1;
  wire [19:0] cc_3_1_2;
  wire [19:0] cc_3_1_3;
  wire cdf_3_1_0;
  wire cdf_3_1_1;
  wire cdf_3_1_2;
  wire cdf_3_1_3;
  wire cpr_3_1_0;
  wire cpr_3_1_1;
  wire cpr_3_1_2;
  wire cpr_3_1_3;
  wire [4:0] csh_3_1_0;
  wire [4:0] csh_3_1_1;
  wire [4:0] csh_3_1_2;
  wire [4:0] csh_3_1_3;
  wire [2:0] id_3_1_0;
  wire [2:0] id_3_1_1;
  wire [2:0] id_3_1_2;
  wire [2:0] id_3_1_3;
  wire la_3_1_0;
  wire la_3_1_1;
  wire la_3_1_2;
  wire la_3_1_3;
  wire va_3_1_0;
  wire va_3_1_1;
  wire va_3_1_2;
  wire va_3_1_3;
  wire [7:0] a_3_2_0;
  wire [7:0] a_3_2_1;
  wire [7:0] a_3_2_2;
  wire [7:0] a_3_2_3;
  wire [19:0] b_3_2_0;
  wire [19:0] b_3_2_1;
  wire [19:0] b_3_2_2;
  wire [19:0] b_3_2_3;
  wire [19:0] cc_3_2_0;
  wire [19:0] cc_3_2_1;
  wire [19:0] cc_3_2_2;
  wire [19:0] cc_3_2_3;
  wire cdf_3_2_0;
  wire cdf_3_2_1;
  wire cdf_3_2_2;
  wire cdf_3_2_3;
  wire cpr_3_2_0;
  wire cpr_3_2_1;
  wire cpr_3_2_2;
  wire cpr_3_2_3;
  wire [4:0] csh_3_2_0;
  wire [4:0] csh_3_2_1;
  wire [4:0] csh_3_2_2;
  wire [4:0] csh_3_2_3;
  wire [2:0] id_3_2_0;
  wire [2:0] id_3_2_1;
  wire [2:0] id_3_2_2;
  wire [2:0] id_3_2_3;
  wire la_3_2_0;
  wire la_3_2_1;
  wire la_3_2_2;
  wire la_3_2_3;
  wire va_3_2_0;
  wire va_3_2_1;
  wire va_3_2_2;
  wire va_3_2_3;
  wire [7:0] a_3_3_0;
  wire [7:0] a_3_3_1;
  wire [7:0] a_3_3_2;
  wire [7:0] a_3_3_3;
  wire [19:0] b_3_3_0;
  wire [19:0] b_3_3_1;
  wire [19:0] b_3_3_2;
  wire [19:0] b_3_3_3;
  wire [19:0] cc_3_3_0;
  wire [19:0] cc_3_3_1;
  wire [19:0] cc_3_3_2;
  wire [19:0] cc_3_3_3;
  wire cdf_3_3_0;
  wire cdf_3_3_1;
  wire cdf_3_3_2;
  wire cdf_3_3_3;
  wire cpr_3_3_0;
  wire cpr_3_3_1;
  wire cpr_3_3_2;
  wire cpr_3_3_3;
  wire [4:0] csh_3_3_0;
  wire [4:0] csh_3_3_1;
  wire [4:0] csh_3_3_2;
  wire [4:0] csh_3_3_3;
  wire [2:0] id_3_3_0;
  wire [2:0] id_3_3_1;
  wire [2:0] id_3_3_2;
  wire [2:0] id_3_3_3;
  wire la_3_3_0;
  wire la_3_3_1;
  wire la_3_3_2;
  wire la_3_3_3;
  wire va_3_3_0;
  wire va_3_3_1;
  wire va_3_3_2;
  wire va_3_3_3;
  HWM_PEClusterInt4 blk_0_0(.clock(clock),.io_in_a_0(io_in_a_0),.io_out_a_0(a_0_0_0),.io_in_a_1(io_in_a_1),.io_out_a_1(a_0_0_1),.io_in_a_2(io_in_a_2),.io_out_a_2(a_0_0_2),.io_in_a_3(io_in_a_3),.io_out_a_3(a_0_0_3),.io_in_b_0(io_in_b_0),.io_out_b_0(b_0_0_0),.io_in_b_1(io_in_b_1),.io_out_b_1(b_0_0_1),.io_in_b_2(io_in_b_2),.io_out_b_2(b_0_0_2),.io_in_b_3(io_in_b_3),.io_out_b_3(b_0_0_3),.io_in_d_0(io_in_d_0),.io_out_c_0(cc_0_0_0),.io_in_d_1(io_in_d_1),.io_out_c_1(cc_0_0_1),.io_in_d_2(io_in_d_2),.io_out_c_2(cc_0_0_2),.io_in_d_3(io_in_d_3),.io_out_c_3(cc_0_0_3),.io_in_control_0_dataflow(io_in_control_0_dataflow),.io_out_control_0_dataflow(cdf_0_0_0),.io_in_control_1_dataflow(io_in_control_1_dataflow),.io_out_control_1_dataflow(cdf_0_0_1),.io_in_control_2_dataflow(io_in_control_2_dataflow),.io_out_control_2_dataflow(cdf_0_0_2),.io_in_control_3_dataflow(io_in_control_3_dataflow),.io_out_control_3_dataflow(cdf_0_0_3),.io_in_control_0_propagate(io_in_control_0_propagate),.io_out_control_0_propagate(cpr_0_0_0),.io_in_control_1_propagate(io_in_control_1_propagate),.io_out_control_1_propagate(cpr_0_0_1),.io_in_control_2_propagate(io_in_control_2_propagate),.io_out_control_2_propagate(cpr_0_0_2),.io_in_control_3_propagate(io_in_control_3_propagate),.io_out_control_3_propagate(cpr_0_0_3),.io_in_control_0_shift(io_in_control_0_shift),.io_out_control_0_shift(csh_0_0_0),.io_in_control_1_shift(io_in_control_1_shift),.io_out_control_1_shift(csh_0_0_1),.io_in_control_2_shift(io_in_control_2_shift),.io_out_control_2_shift(csh_0_0_2),.io_in_control_3_shift(io_in_control_3_shift),.io_out_control_3_shift(csh_0_0_3),.io_in_id_0(io_in_id_0),.io_out_id_0(id_0_0_0),.io_in_id_1(io_in_id_1),.io_out_id_1(id_0_0_1),.io_in_id_2(io_in_id_2),.io_out_id_2(id_0_0_2),.io_in_id_3(io_in_id_3),.io_out_id_3(id_0_0_3),.io_in_last_0(io_in_last_0),.io_out_last_0(la_0_0_0),.io_in_last_1(io_in_last_1),.io_out_last_1(la_0_0_1),.io_in_last_2(io_in_last_2),.io_out_last_2(la_0_0_2),.io_in_last_3(io_in_last_3),.io_out_last_3(la_0_0_3),.io_in_valid_0(io_in_valid_0),.io_out_valid_0(va_0_0_0),.io_in_valid_1(io_in_valid_1),.io_out_valid_1(va_0_0_1),.io_in_valid_2(io_in_valid_2),.io_out_valid_2(va_0_0_2),.io_in_valid_3(io_in_valid_3),.io_out_valid_3(va_0_0_3));
  HWM_PEClusterInt4 blk_0_1(.clock(clock),.io_in_a_0(a_0_0_0),.io_out_a_0(a_0_1_0),.io_in_a_1(a_0_0_1),.io_out_a_1(a_0_1_1),.io_in_a_2(a_0_0_2),.io_out_a_2(a_0_1_2),.io_in_a_3(a_0_0_3),.io_out_a_3(a_0_1_3),.io_in_b_0(io_in_b_4),.io_out_b_0(b_0_1_0),.io_in_b_1(io_in_b_5),.io_out_b_1(b_0_1_1),.io_in_b_2(io_in_b_6),.io_out_b_2(b_0_1_2),.io_in_b_3(io_in_b_7),.io_out_b_3(b_0_1_3),.io_in_d_0(io_in_d_4),.io_out_c_0(cc_0_1_0),.io_in_d_1(io_in_d_5),.io_out_c_1(cc_0_1_1),.io_in_d_2(io_in_d_6),.io_out_c_2(cc_0_1_2),.io_in_d_3(io_in_d_7),.io_out_c_3(cc_0_1_3),.io_in_control_0_dataflow(io_in_control_4_dataflow),.io_out_control_0_dataflow(cdf_0_1_0),.io_in_control_1_dataflow(io_in_control_5_dataflow),.io_out_control_1_dataflow(cdf_0_1_1),.io_in_control_2_dataflow(io_in_control_6_dataflow),.io_out_control_2_dataflow(cdf_0_1_2),.io_in_control_3_dataflow(io_in_control_7_dataflow),.io_out_control_3_dataflow(cdf_0_1_3),.io_in_control_0_propagate(io_in_control_4_propagate),.io_out_control_0_propagate(cpr_0_1_0),.io_in_control_1_propagate(io_in_control_5_propagate),.io_out_control_1_propagate(cpr_0_1_1),.io_in_control_2_propagate(io_in_control_6_propagate),.io_out_control_2_propagate(cpr_0_1_2),.io_in_control_3_propagate(io_in_control_7_propagate),.io_out_control_3_propagate(cpr_0_1_3),.io_in_control_0_shift(io_in_control_4_shift),.io_out_control_0_shift(csh_0_1_0),.io_in_control_1_shift(io_in_control_5_shift),.io_out_control_1_shift(csh_0_1_1),.io_in_control_2_shift(io_in_control_6_shift),.io_out_control_2_shift(csh_0_1_2),.io_in_control_3_shift(io_in_control_7_shift),.io_out_control_3_shift(csh_0_1_3),.io_in_id_0(io_in_id_4),.io_out_id_0(id_0_1_0),.io_in_id_1(io_in_id_5),.io_out_id_1(id_0_1_1),.io_in_id_2(io_in_id_6),.io_out_id_2(id_0_1_2),.io_in_id_3(io_in_id_7),.io_out_id_3(id_0_1_3),.io_in_last_0(io_in_last_4),.io_out_last_0(la_0_1_0),.io_in_last_1(io_in_last_5),.io_out_last_1(la_0_1_1),.io_in_last_2(io_in_last_6),.io_out_last_2(la_0_1_2),.io_in_last_3(io_in_last_7),.io_out_last_3(la_0_1_3),.io_in_valid_0(io_in_valid_4),.io_out_valid_0(va_0_1_0),.io_in_valid_1(io_in_valid_5),.io_out_valid_1(va_0_1_1),.io_in_valid_2(io_in_valid_6),.io_out_valid_2(va_0_1_2),.io_in_valid_3(io_in_valid_7),.io_out_valid_3(va_0_1_3));
  HWM_PEClusterInt4 blk_0_2(.clock(clock),.io_in_a_0(a_0_1_0),.io_out_a_0(a_0_2_0),.io_in_a_1(a_0_1_1),.io_out_a_1(a_0_2_1),.io_in_a_2(a_0_1_2),.io_out_a_2(a_0_2_2),.io_in_a_3(a_0_1_3),.io_out_a_3(a_0_2_3),.io_in_b_0(io_in_b_8),.io_out_b_0(b_0_2_0),.io_in_b_1(io_in_b_9),.io_out_b_1(b_0_2_1),.io_in_b_2(io_in_b_10),.io_out_b_2(b_0_2_2),.io_in_b_3(io_in_b_11),.io_out_b_3(b_0_2_3),.io_in_d_0(io_in_d_8),.io_out_c_0(cc_0_2_0),.io_in_d_1(io_in_d_9),.io_out_c_1(cc_0_2_1),.io_in_d_2(io_in_d_10),.io_out_c_2(cc_0_2_2),.io_in_d_3(io_in_d_11),.io_out_c_3(cc_0_2_3),.io_in_control_0_dataflow(io_in_control_8_dataflow),.io_out_control_0_dataflow(cdf_0_2_0),.io_in_control_1_dataflow(io_in_control_9_dataflow),.io_out_control_1_dataflow(cdf_0_2_1),.io_in_control_2_dataflow(io_in_control_10_dataflow),.io_out_control_2_dataflow(cdf_0_2_2),.io_in_control_3_dataflow(io_in_control_11_dataflow),.io_out_control_3_dataflow(cdf_0_2_3),.io_in_control_0_propagate(io_in_control_8_propagate),.io_out_control_0_propagate(cpr_0_2_0),.io_in_control_1_propagate(io_in_control_9_propagate),.io_out_control_1_propagate(cpr_0_2_1),.io_in_control_2_propagate(io_in_control_10_propagate),.io_out_control_2_propagate(cpr_0_2_2),.io_in_control_3_propagate(io_in_control_11_propagate),.io_out_control_3_propagate(cpr_0_2_3),.io_in_control_0_shift(io_in_control_8_shift),.io_out_control_0_shift(csh_0_2_0),.io_in_control_1_shift(io_in_control_9_shift),.io_out_control_1_shift(csh_0_2_1),.io_in_control_2_shift(io_in_control_10_shift),.io_out_control_2_shift(csh_0_2_2),.io_in_control_3_shift(io_in_control_11_shift),.io_out_control_3_shift(csh_0_2_3),.io_in_id_0(io_in_id_8),.io_out_id_0(id_0_2_0),.io_in_id_1(io_in_id_9),.io_out_id_1(id_0_2_1),.io_in_id_2(io_in_id_10),.io_out_id_2(id_0_2_2),.io_in_id_3(io_in_id_11),.io_out_id_3(id_0_2_3),.io_in_last_0(io_in_last_8),.io_out_last_0(la_0_2_0),.io_in_last_1(io_in_last_9),.io_out_last_1(la_0_2_1),.io_in_last_2(io_in_last_10),.io_out_last_2(la_0_2_2),.io_in_last_3(io_in_last_11),.io_out_last_3(la_0_2_3),.io_in_valid_0(io_in_valid_8),.io_out_valid_0(va_0_2_0),.io_in_valid_1(io_in_valid_9),.io_out_valid_1(va_0_2_1),.io_in_valid_2(io_in_valid_10),.io_out_valid_2(va_0_2_2),.io_in_valid_3(io_in_valid_11),.io_out_valid_3(va_0_2_3));
  HWM_PEClusterInt4 blk_0_3(.clock(clock),.io_in_a_0(a_0_2_0),.io_out_a_0(a_0_3_0),.io_in_a_1(a_0_2_1),.io_out_a_1(a_0_3_1),.io_in_a_2(a_0_2_2),.io_out_a_2(a_0_3_2),.io_in_a_3(a_0_2_3),.io_out_a_3(a_0_3_3),.io_in_b_0(io_in_b_12),.io_out_b_0(b_0_3_0),.io_in_b_1(io_in_b_13),.io_out_b_1(b_0_3_1),.io_in_b_2(io_in_b_14),.io_out_b_2(b_0_3_2),.io_in_b_3(io_in_b_15),.io_out_b_3(b_0_3_3),.io_in_d_0(io_in_d_12),.io_out_c_0(cc_0_3_0),.io_in_d_1(io_in_d_13),.io_out_c_1(cc_0_3_1),.io_in_d_2(io_in_d_14),.io_out_c_2(cc_0_3_2),.io_in_d_3(io_in_d_15),.io_out_c_3(cc_0_3_3),.io_in_control_0_dataflow(io_in_control_12_dataflow),.io_out_control_0_dataflow(cdf_0_3_0),.io_in_control_1_dataflow(io_in_control_13_dataflow),.io_out_control_1_dataflow(cdf_0_3_1),.io_in_control_2_dataflow(io_in_control_14_dataflow),.io_out_control_2_dataflow(cdf_0_3_2),.io_in_control_3_dataflow(io_in_control_15_dataflow),.io_out_control_3_dataflow(cdf_0_3_3),.io_in_control_0_propagate(io_in_control_12_propagate),.io_out_control_0_propagate(cpr_0_3_0),.io_in_control_1_propagate(io_in_control_13_propagate),.io_out_control_1_propagate(cpr_0_3_1),.io_in_control_2_propagate(io_in_control_14_propagate),.io_out_control_2_propagate(cpr_0_3_2),.io_in_control_3_propagate(io_in_control_15_propagate),.io_out_control_3_propagate(cpr_0_3_3),.io_in_control_0_shift(io_in_control_12_shift),.io_out_control_0_shift(csh_0_3_0),.io_in_control_1_shift(io_in_control_13_shift),.io_out_control_1_shift(csh_0_3_1),.io_in_control_2_shift(io_in_control_14_shift),.io_out_control_2_shift(csh_0_3_2),.io_in_control_3_shift(io_in_control_15_shift),.io_out_control_3_shift(csh_0_3_3),.io_in_id_0(io_in_id_12),.io_out_id_0(id_0_3_0),.io_in_id_1(io_in_id_13),.io_out_id_1(id_0_3_1),.io_in_id_2(io_in_id_14),.io_out_id_2(id_0_3_2),.io_in_id_3(io_in_id_15),.io_out_id_3(id_0_3_3),.io_in_last_0(io_in_last_12),.io_out_last_0(la_0_3_0),.io_in_last_1(io_in_last_13),.io_out_last_1(la_0_3_1),.io_in_last_2(io_in_last_14),.io_out_last_2(la_0_3_2),.io_in_last_3(io_in_last_15),.io_out_last_3(la_0_3_3),.io_in_valid_0(io_in_valid_12),.io_out_valid_0(va_0_3_0),.io_in_valid_1(io_in_valid_13),.io_out_valid_1(va_0_3_1),.io_in_valid_2(io_in_valid_14),.io_out_valid_2(va_0_3_2),.io_in_valid_3(io_in_valid_15),.io_out_valid_3(va_0_3_3));
  HWM_PEClusterInt4 blk_1_0(.clock(clock),.io_in_a_0(io_in_a_4),.io_out_a_0(a_1_0_0),.io_in_a_1(io_in_a_5),.io_out_a_1(a_1_0_1),.io_in_a_2(io_in_a_6),.io_out_a_2(a_1_0_2),.io_in_a_3(io_in_a_7),.io_out_a_3(a_1_0_3),.io_in_b_0(b_0_0_0),.io_out_b_0(b_1_0_0),.io_in_b_1(b_0_0_1),.io_out_b_1(b_1_0_1),.io_in_b_2(b_0_0_2),.io_out_b_2(b_1_0_2),.io_in_b_3(b_0_0_3),.io_out_b_3(b_1_0_3),.io_in_d_0(cc_0_0_0),.io_out_c_0(cc_1_0_0),.io_in_d_1(cc_0_0_1),.io_out_c_1(cc_1_0_1),.io_in_d_2(cc_0_0_2),.io_out_c_2(cc_1_0_2),.io_in_d_3(cc_0_0_3),.io_out_c_3(cc_1_0_3),.io_in_control_0_dataflow(cdf_0_0_0),.io_out_control_0_dataflow(cdf_1_0_0),.io_in_control_1_dataflow(cdf_0_0_1),.io_out_control_1_dataflow(cdf_1_0_1),.io_in_control_2_dataflow(cdf_0_0_2),.io_out_control_2_dataflow(cdf_1_0_2),.io_in_control_3_dataflow(cdf_0_0_3),.io_out_control_3_dataflow(cdf_1_0_3),.io_in_control_0_propagate(cpr_0_0_0),.io_out_control_0_propagate(cpr_1_0_0),.io_in_control_1_propagate(cpr_0_0_1),.io_out_control_1_propagate(cpr_1_0_1),.io_in_control_2_propagate(cpr_0_0_2),.io_out_control_2_propagate(cpr_1_0_2),.io_in_control_3_propagate(cpr_0_0_3),.io_out_control_3_propagate(cpr_1_0_3),.io_in_control_0_shift(csh_0_0_0),.io_out_control_0_shift(csh_1_0_0),.io_in_control_1_shift(csh_0_0_1),.io_out_control_1_shift(csh_1_0_1),.io_in_control_2_shift(csh_0_0_2),.io_out_control_2_shift(csh_1_0_2),.io_in_control_3_shift(csh_0_0_3),.io_out_control_3_shift(csh_1_0_3),.io_in_id_0(id_0_0_0),.io_out_id_0(id_1_0_0),.io_in_id_1(id_0_0_1),.io_out_id_1(id_1_0_1),.io_in_id_2(id_0_0_2),.io_out_id_2(id_1_0_2),.io_in_id_3(id_0_0_3),.io_out_id_3(id_1_0_3),.io_in_last_0(la_0_0_0),.io_out_last_0(la_1_0_0),.io_in_last_1(la_0_0_1),.io_out_last_1(la_1_0_1),.io_in_last_2(la_0_0_2),.io_out_last_2(la_1_0_2),.io_in_last_3(la_0_0_3),.io_out_last_3(la_1_0_3),.io_in_valid_0(va_0_0_0),.io_out_valid_0(va_1_0_0),.io_in_valid_1(va_0_0_1),.io_out_valid_1(va_1_0_1),.io_in_valid_2(va_0_0_2),.io_out_valid_2(va_1_0_2),.io_in_valid_3(va_0_0_3),.io_out_valid_3(va_1_0_3));
  HWM_PEClusterInt4 blk_1_1(.clock(clock),.io_in_a_0(a_1_0_0),.io_out_a_0(a_1_1_0),.io_in_a_1(a_1_0_1),.io_out_a_1(a_1_1_1),.io_in_a_2(a_1_0_2),.io_out_a_2(a_1_1_2),.io_in_a_3(a_1_0_3),.io_out_a_3(a_1_1_3),.io_in_b_0(b_0_1_0),.io_out_b_0(b_1_1_0),.io_in_b_1(b_0_1_1),.io_out_b_1(b_1_1_1),.io_in_b_2(b_0_1_2),.io_out_b_2(b_1_1_2),.io_in_b_3(b_0_1_3),.io_out_b_3(b_1_1_3),.io_in_d_0(cc_0_1_0),.io_out_c_0(cc_1_1_0),.io_in_d_1(cc_0_1_1),.io_out_c_1(cc_1_1_1),.io_in_d_2(cc_0_1_2),.io_out_c_2(cc_1_1_2),.io_in_d_3(cc_0_1_3),.io_out_c_3(cc_1_1_3),.io_in_control_0_dataflow(cdf_0_1_0),.io_out_control_0_dataflow(cdf_1_1_0),.io_in_control_1_dataflow(cdf_0_1_1),.io_out_control_1_dataflow(cdf_1_1_1),.io_in_control_2_dataflow(cdf_0_1_2),.io_out_control_2_dataflow(cdf_1_1_2),.io_in_control_3_dataflow(cdf_0_1_3),.io_out_control_3_dataflow(cdf_1_1_3),.io_in_control_0_propagate(cpr_0_1_0),.io_out_control_0_propagate(cpr_1_1_0),.io_in_control_1_propagate(cpr_0_1_1),.io_out_control_1_propagate(cpr_1_1_1),.io_in_control_2_propagate(cpr_0_1_2),.io_out_control_2_propagate(cpr_1_1_2),.io_in_control_3_propagate(cpr_0_1_3),.io_out_control_3_propagate(cpr_1_1_3),.io_in_control_0_shift(csh_0_1_0),.io_out_control_0_shift(csh_1_1_0),.io_in_control_1_shift(csh_0_1_1),.io_out_control_1_shift(csh_1_1_1),.io_in_control_2_shift(csh_0_1_2),.io_out_control_2_shift(csh_1_1_2),.io_in_control_3_shift(csh_0_1_3),.io_out_control_3_shift(csh_1_1_3),.io_in_id_0(id_0_1_0),.io_out_id_0(id_1_1_0),.io_in_id_1(id_0_1_1),.io_out_id_1(id_1_1_1),.io_in_id_2(id_0_1_2),.io_out_id_2(id_1_1_2),.io_in_id_3(id_0_1_3),.io_out_id_3(id_1_1_3),.io_in_last_0(la_0_1_0),.io_out_last_0(la_1_1_0),.io_in_last_1(la_0_1_1),.io_out_last_1(la_1_1_1),.io_in_last_2(la_0_1_2),.io_out_last_2(la_1_1_2),.io_in_last_3(la_0_1_3),.io_out_last_3(la_1_1_3),.io_in_valid_0(va_0_1_0),.io_out_valid_0(va_1_1_0),.io_in_valid_1(va_0_1_1),.io_out_valid_1(va_1_1_1),.io_in_valid_2(va_0_1_2),.io_out_valid_2(va_1_1_2),.io_in_valid_3(va_0_1_3),.io_out_valid_3(va_1_1_3));
  HWM_PEClusterInt4 blk_1_2(.clock(clock),.io_in_a_0(a_1_1_0),.io_out_a_0(a_1_2_0),.io_in_a_1(a_1_1_1),.io_out_a_1(a_1_2_1),.io_in_a_2(a_1_1_2),.io_out_a_2(a_1_2_2),.io_in_a_3(a_1_1_3),.io_out_a_3(a_1_2_3),.io_in_b_0(b_0_2_0),.io_out_b_0(b_1_2_0),.io_in_b_1(b_0_2_1),.io_out_b_1(b_1_2_1),.io_in_b_2(b_0_2_2),.io_out_b_2(b_1_2_2),.io_in_b_3(b_0_2_3),.io_out_b_3(b_1_2_3),.io_in_d_0(cc_0_2_0),.io_out_c_0(cc_1_2_0),.io_in_d_1(cc_0_2_1),.io_out_c_1(cc_1_2_1),.io_in_d_2(cc_0_2_2),.io_out_c_2(cc_1_2_2),.io_in_d_3(cc_0_2_3),.io_out_c_3(cc_1_2_3),.io_in_control_0_dataflow(cdf_0_2_0),.io_out_control_0_dataflow(cdf_1_2_0),.io_in_control_1_dataflow(cdf_0_2_1),.io_out_control_1_dataflow(cdf_1_2_1),.io_in_control_2_dataflow(cdf_0_2_2),.io_out_control_2_dataflow(cdf_1_2_2),.io_in_control_3_dataflow(cdf_0_2_3),.io_out_control_3_dataflow(cdf_1_2_3),.io_in_control_0_propagate(cpr_0_2_0),.io_out_control_0_propagate(cpr_1_2_0),.io_in_control_1_propagate(cpr_0_2_1),.io_out_control_1_propagate(cpr_1_2_1),.io_in_control_2_propagate(cpr_0_2_2),.io_out_control_2_propagate(cpr_1_2_2),.io_in_control_3_propagate(cpr_0_2_3),.io_out_control_3_propagate(cpr_1_2_3),.io_in_control_0_shift(csh_0_2_0),.io_out_control_0_shift(csh_1_2_0),.io_in_control_1_shift(csh_0_2_1),.io_out_control_1_shift(csh_1_2_1),.io_in_control_2_shift(csh_0_2_2),.io_out_control_2_shift(csh_1_2_2),.io_in_control_3_shift(csh_0_2_3),.io_out_control_3_shift(csh_1_2_3),.io_in_id_0(id_0_2_0),.io_out_id_0(id_1_2_0),.io_in_id_1(id_0_2_1),.io_out_id_1(id_1_2_1),.io_in_id_2(id_0_2_2),.io_out_id_2(id_1_2_2),.io_in_id_3(id_0_2_3),.io_out_id_3(id_1_2_3),.io_in_last_0(la_0_2_0),.io_out_last_0(la_1_2_0),.io_in_last_1(la_0_2_1),.io_out_last_1(la_1_2_1),.io_in_last_2(la_0_2_2),.io_out_last_2(la_1_2_2),.io_in_last_3(la_0_2_3),.io_out_last_3(la_1_2_3),.io_in_valid_0(va_0_2_0),.io_out_valid_0(va_1_2_0),.io_in_valid_1(va_0_2_1),.io_out_valid_1(va_1_2_1),.io_in_valid_2(va_0_2_2),.io_out_valid_2(va_1_2_2),.io_in_valid_3(va_0_2_3),.io_out_valid_3(va_1_2_3));
  HWM_PEClusterInt4 blk_1_3(.clock(clock),.io_in_a_0(a_1_2_0),.io_out_a_0(a_1_3_0),.io_in_a_1(a_1_2_1),.io_out_a_1(a_1_3_1),.io_in_a_2(a_1_2_2),.io_out_a_2(a_1_3_2),.io_in_a_3(a_1_2_3),.io_out_a_3(a_1_3_3),.io_in_b_0(b_0_3_0),.io_out_b_0(b_1_3_0),.io_in_b_1(b_0_3_1),.io_out_b_1(b_1_3_1),.io_in_b_2(b_0_3_2),.io_out_b_2(b_1_3_2),.io_in_b_3(b_0_3_3),.io_out_b_3(b_1_3_3),.io_in_d_0(cc_0_3_0),.io_out_c_0(cc_1_3_0),.io_in_d_1(cc_0_3_1),.io_out_c_1(cc_1_3_1),.io_in_d_2(cc_0_3_2),.io_out_c_2(cc_1_3_2),.io_in_d_3(cc_0_3_3),.io_out_c_3(cc_1_3_3),.io_in_control_0_dataflow(cdf_0_3_0),.io_out_control_0_dataflow(cdf_1_3_0),.io_in_control_1_dataflow(cdf_0_3_1),.io_out_control_1_dataflow(cdf_1_3_1),.io_in_control_2_dataflow(cdf_0_3_2),.io_out_control_2_dataflow(cdf_1_3_2),.io_in_control_3_dataflow(cdf_0_3_3),.io_out_control_3_dataflow(cdf_1_3_3),.io_in_control_0_propagate(cpr_0_3_0),.io_out_control_0_propagate(cpr_1_3_0),.io_in_control_1_propagate(cpr_0_3_1),.io_out_control_1_propagate(cpr_1_3_1),.io_in_control_2_propagate(cpr_0_3_2),.io_out_control_2_propagate(cpr_1_3_2),.io_in_control_3_propagate(cpr_0_3_3),.io_out_control_3_propagate(cpr_1_3_3),.io_in_control_0_shift(csh_0_3_0),.io_out_control_0_shift(csh_1_3_0),.io_in_control_1_shift(csh_0_3_1),.io_out_control_1_shift(csh_1_3_1),.io_in_control_2_shift(csh_0_3_2),.io_out_control_2_shift(csh_1_3_2),.io_in_control_3_shift(csh_0_3_3),.io_out_control_3_shift(csh_1_3_3),.io_in_id_0(id_0_3_0),.io_out_id_0(id_1_3_0),.io_in_id_1(id_0_3_1),.io_out_id_1(id_1_3_1),.io_in_id_2(id_0_3_2),.io_out_id_2(id_1_3_2),.io_in_id_3(id_0_3_3),.io_out_id_3(id_1_3_3),.io_in_last_0(la_0_3_0),.io_out_last_0(la_1_3_0),.io_in_last_1(la_0_3_1),.io_out_last_1(la_1_3_1),.io_in_last_2(la_0_3_2),.io_out_last_2(la_1_3_2),.io_in_last_3(la_0_3_3),.io_out_last_3(la_1_3_3),.io_in_valid_0(va_0_3_0),.io_out_valid_0(va_1_3_0),.io_in_valid_1(va_0_3_1),.io_out_valid_1(va_1_3_1),.io_in_valid_2(va_0_3_2),.io_out_valid_2(va_1_3_2),.io_in_valid_3(va_0_3_3),.io_out_valid_3(va_1_3_3));
  HWM_PEClusterInt4 blk_2_0(.clock(clock),.io_in_a_0(io_in_a_8),.io_out_a_0(a_2_0_0),.io_in_a_1(io_in_a_9),.io_out_a_1(a_2_0_1),.io_in_a_2(io_in_a_10),.io_out_a_2(a_2_0_2),.io_in_a_3(io_in_a_11),.io_out_a_3(a_2_0_3),.io_in_b_0(b_1_0_0),.io_out_b_0(b_2_0_0),.io_in_b_1(b_1_0_1),.io_out_b_1(b_2_0_1),.io_in_b_2(b_1_0_2),.io_out_b_2(b_2_0_2),.io_in_b_3(b_1_0_3),.io_out_b_3(b_2_0_3),.io_in_d_0(cc_1_0_0),.io_out_c_0(cc_2_0_0),.io_in_d_1(cc_1_0_1),.io_out_c_1(cc_2_0_1),.io_in_d_2(cc_1_0_2),.io_out_c_2(cc_2_0_2),.io_in_d_3(cc_1_0_3),.io_out_c_3(cc_2_0_3),.io_in_control_0_dataflow(cdf_1_0_0),.io_out_control_0_dataflow(cdf_2_0_0),.io_in_control_1_dataflow(cdf_1_0_1),.io_out_control_1_dataflow(cdf_2_0_1),.io_in_control_2_dataflow(cdf_1_0_2),.io_out_control_2_dataflow(cdf_2_0_2),.io_in_control_3_dataflow(cdf_1_0_3),.io_out_control_3_dataflow(cdf_2_0_3),.io_in_control_0_propagate(cpr_1_0_0),.io_out_control_0_propagate(cpr_2_0_0),.io_in_control_1_propagate(cpr_1_0_1),.io_out_control_1_propagate(cpr_2_0_1),.io_in_control_2_propagate(cpr_1_0_2),.io_out_control_2_propagate(cpr_2_0_2),.io_in_control_3_propagate(cpr_1_0_3),.io_out_control_3_propagate(cpr_2_0_3),.io_in_control_0_shift(csh_1_0_0),.io_out_control_0_shift(csh_2_0_0),.io_in_control_1_shift(csh_1_0_1),.io_out_control_1_shift(csh_2_0_1),.io_in_control_2_shift(csh_1_0_2),.io_out_control_2_shift(csh_2_0_2),.io_in_control_3_shift(csh_1_0_3),.io_out_control_3_shift(csh_2_0_3),.io_in_id_0(id_1_0_0),.io_out_id_0(id_2_0_0),.io_in_id_1(id_1_0_1),.io_out_id_1(id_2_0_1),.io_in_id_2(id_1_0_2),.io_out_id_2(id_2_0_2),.io_in_id_3(id_1_0_3),.io_out_id_3(id_2_0_3),.io_in_last_0(la_1_0_0),.io_out_last_0(la_2_0_0),.io_in_last_1(la_1_0_1),.io_out_last_1(la_2_0_1),.io_in_last_2(la_1_0_2),.io_out_last_2(la_2_0_2),.io_in_last_3(la_1_0_3),.io_out_last_3(la_2_0_3),.io_in_valid_0(va_1_0_0),.io_out_valid_0(va_2_0_0),.io_in_valid_1(va_1_0_1),.io_out_valid_1(va_2_0_1),.io_in_valid_2(va_1_0_2),.io_out_valid_2(va_2_0_2),.io_in_valid_3(va_1_0_3),.io_out_valid_3(va_2_0_3));
  HWM_PEClusterInt4 blk_2_1(.clock(clock),.io_in_a_0(a_2_0_0),.io_out_a_0(a_2_1_0),.io_in_a_1(a_2_0_1),.io_out_a_1(a_2_1_1),.io_in_a_2(a_2_0_2),.io_out_a_2(a_2_1_2),.io_in_a_3(a_2_0_3),.io_out_a_3(a_2_1_3),.io_in_b_0(b_1_1_0),.io_out_b_0(b_2_1_0),.io_in_b_1(b_1_1_1),.io_out_b_1(b_2_1_1),.io_in_b_2(b_1_1_2),.io_out_b_2(b_2_1_2),.io_in_b_3(b_1_1_3),.io_out_b_3(b_2_1_3),.io_in_d_0(cc_1_1_0),.io_out_c_0(cc_2_1_0),.io_in_d_1(cc_1_1_1),.io_out_c_1(cc_2_1_1),.io_in_d_2(cc_1_1_2),.io_out_c_2(cc_2_1_2),.io_in_d_3(cc_1_1_3),.io_out_c_3(cc_2_1_3),.io_in_control_0_dataflow(cdf_1_1_0),.io_out_control_0_dataflow(cdf_2_1_0),.io_in_control_1_dataflow(cdf_1_1_1),.io_out_control_1_dataflow(cdf_2_1_1),.io_in_control_2_dataflow(cdf_1_1_2),.io_out_control_2_dataflow(cdf_2_1_2),.io_in_control_3_dataflow(cdf_1_1_3),.io_out_control_3_dataflow(cdf_2_1_3),.io_in_control_0_propagate(cpr_1_1_0),.io_out_control_0_propagate(cpr_2_1_0),.io_in_control_1_propagate(cpr_1_1_1),.io_out_control_1_propagate(cpr_2_1_1),.io_in_control_2_propagate(cpr_1_1_2),.io_out_control_2_propagate(cpr_2_1_2),.io_in_control_3_propagate(cpr_1_1_3),.io_out_control_3_propagate(cpr_2_1_3),.io_in_control_0_shift(csh_1_1_0),.io_out_control_0_shift(csh_2_1_0),.io_in_control_1_shift(csh_1_1_1),.io_out_control_1_shift(csh_2_1_1),.io_in_control_2_shift(csh_1_1_2),.io_out_control_2_shift(csh_2_1_2),.io_in_control_3_shift(csh_1_1_3),.io_out_control_3_shift(csh_2_1_3),.io_in_id_0(id_1_1_0),.io_out_id_0(id_2_1_0),.io_in_id_1(id_1_1_1),.io_out_id_1(id_2_1_1),.io_in_id_2(id_1_1_2),.io_out_id_2(id_2_1_2),.io_in_id_3(id_1_1_3),.io_out_id_3(id_2_1_3),.io_in_last_0(la_1_1_0),.io_out_last_0(la_2_1_0),.io_in_last_1(la_1_1_1),.io_out_last_1(la_2_1_1),.io_in_last_2(la_1_1_2),.io_out_last_2(la_2_1_2),.io_in_last_3(la_1_1_3),.io_out_last_3(la_2_1_3),.io_in_valid_0(va_1_1_0),.io_out_valid_0(va_2_1_0),.io_in_valid_1(va_1_1_1),.io_out_valid_1(va_2_1_1),.io_in_valid_2(va_1_1_2),.io_out_valid_2(va_2_1_2),.io_in_valid_3(va_1_1_3),.io_out_valid_3(va_2_1_3));
  HWM_PEClusterInt4 blk_2_2(.clock(clock),.io_in_a_0(a_2_1_0),.io_out_a_0(a_2_2_0),.io_in_a_1(a_2_1_1),.io_out_a_1(a_2_2_1),.io_in_a_2(a_2_1_2),.io_out_a_2(a_2_2_2),.io_in_a_3(a_2_1_3),.io_out_a_3(a_2_2_3),.io_in_b_0(b_1_2_0),.io_out_b_0(b_2_2_0),.io_in_b_1(b_1_2_1),.io_out_b_1(b_2_2_1),.io_in_b_2(b_1_2_2),.io_out_b_2(b_2_2_2),.io_in_b_3(b_1_2_3),.io_out_b_3(b_2_2_3),.io_in_d_0(cc_1_2_0),.io_out_c_0(cc_2_2_0),.io_in_d_1(cc_1_2_1),.io_out_c_1(cc_2_2_1),.io_in_d_2(cc_1_2_2),.io_out_c_2(cc_2_2_2),.io_in_d_3(cc_1_2_3),.io_out_c_3(cc_2_2_3),.io_in_control_0_dataflow(cdf_1_2_0),.io_out_control_0_dataflow(cdf_2_2_0),.io_in_control_1_dataflow(cdf_1_2_1),.io_out_control_1_dataflow(cdf_2_2_1),.io_in_control_2_dataflow(cdf_1_2_2),.io_out_control_2_dataflow(cdf_2_2_2),.io_in_control_3_dataflow(cdf_1_2_3),.io_out_control_3_dataflow(cdf_2_2_3),.io_in_control_0_propagate(cpr_1_2_0),.io_out_control_0_propagate(cpr_2_2_0),.io_in_control_1_propagate(cpr_1_2_1),.io_out_control_1_propagate(cpr_2_2_1),.io_in_control_2_propagate(cpr_1_2_2),.io_out_control_2_propagate(cpr_2_2_2),.io_in_control_3_propagate(cpr_1_2_3),.io_out_control_3_propagate(cpr_2_2_3),.io_in_control_0_shift(csh_1_2_0),.io_out_control_0_shift(csh_2_2_0),.io_in_control_1_shift(csh_1_2_1),.io_out_control_1_shift(csh_2_2_1),.io_in_control_2_shift(csh_1_2_2),.io_out_control_2_shift(csh_2_2_2),.io_in_control_3_shift(csh_1_2_3),.io_out_control_3_shift(csh_2_2_3),.io_in_id_0(id_1_2_0),.io_out_id_0(id_2_2_0),.io_in_id_1(id_1_2_1),.io_out_id_1(id_2_2_1),.io_in_id_2(id_1_2_2),.io_out_id_2(id_2_2_2),.io_in_id_3(id_1_2_3),.io_out_id_3(id_2_2_3),.io_in_last_0(la_1_2_0),.io_out_last_0(la_2_2_0),.io_in_last_1(la_1_2_1),.io_out_last_1(la_2_2_1),.io_in_last_2(la_1_2_2),.io_out_last_2(la_2_2_2),.io_in_last_3(la_1_2_3),.io_out_last_3(la_2_2_3),.io_in_valid_0(va_1_2_0),.io_out_valid_0(va_2_2_0),.io_in_valid_1(va_1_2_1),.io_out_valid_1(va_2_2_1),.io_in_valid_2(va_1_2_2),.io_out_valid_2(va_2_2_2),.io_in_valid_3(va_1_2_3),.io_out_valid_3(va_2_2_3));
  HWM_PEClusterInt4 blk_2_3(.clock(clock),.io_in_a_0(a_2_2_0),.io_out_a_0(a_2_3_0),.io_in_a_1(a_2_2_1),.io_out_a_1(a_2_3_1),.io_in_a_2(a_2_2_2),.io_out_a_2(a_2_3_2),.io_in_a_3(a_2_2_3),.io_out_a_3(a_2_3_3),.io_in_b_0(b_1_3_0),.io_out_b_0(b_2_3_0),.io_in_b_1(b_1_3_1),.io_out_b_1(b_2_3_1),.io_in_b_2(b_1_3_2),.io_out_b_2(b_2_3_2),.io_in_b_3(b_1_3_3),.io_out_b_3(b_2_3_3),.io_in_d_0(cc_1_3_0),.io_out_c_0(cc_2_3_0),.io_in_d_1(cc_1_3_1),.io_out_c_1(cc_2_3_1),.io_in_d_2(cc_1_3_2),.io_out_c_2(cc_2_3_2),.io_in_d_3(cc_1_3_3),.io_out_c_3(cc_2_3_3),.io_in_control_0_dataflow(cdf_1_3_0),.io_out_control_0_dataflow(cdf_2_3_0),.io_in_control_1_dataflow(cdf_1_3_1),.io_out_control_1_dataflow(cdf_2_3_1),.io_in_control_2_dataflow(cdf_1_3_2),.io_out_control_2_dataflow(cdf_2_3_2),.io_in_control_3_dataflow(cdf_1_3_3),.io_out_control_3_dataflow(cdf_2_3_3),.io_in_control_0_propagate(cpr_1_3_0),.io_out_control_0_propagate(cpr_2_3_0),.io_in_control_1_propagate(cpr_1_3_1),.io_out_control_1_propagate(cpr_2_3_1),.io_in_control_2_propagate(cpr_1_3_2),.io_out_control_2_propagate(cpr_2_3_2),.io_in_control_3_propagate(cpr_1_3_3),.io_out_control_3_propagate(cpr_2_3_3),.io_in_control_0_shift(csh_1_3_0),.io_out_control_0_shift(csh_2_3_0),.io_in_control_1_shift(csh_1_3_1),.io_out_control_1_shift(csh_2_3_1),.io_in_control_2_shift(csh_1_3_2),.io_out_control_2_shift(csh_2_3_2),.io_in_control_3_shift(csh_1_3_3),.io_out_control_3_shift(csh_2_3_3),.io_in_id_0(id_1_3_0),.io_out_id_0(id_2_3_0),.io_in_id_1(id_1_3_1),.io_out_id_1(id_2_3_1),.io_in_id_2(id_1_3_2),.io_out_id_2(id_2_3_2),.io_in_id_3(id_1_3_3),.io_out_id_3(id_2_3_3),.io_in_last_0(la_1_3_0),.io_out_last_0(la_2_3_0),.io_in_last_1(la_1_3_1),.io_out_last_1(la_2_3_1),.io_in_last_2(la_1_3_2),.io_out_last_2(la_2_3_2),.io_in_last_3(la_1_3_3),.io_out_last_3(la_2_3_3),.io_in_valid_0(va_1_3_0),.io_out_valid_0(va_2_3_0),.io_in_valid_1(va_1_3_1),.io_out_valid_1(va_2_3_1),.io_in_valid_2(va_1_3_2),.io_out_valid_2(va_2_3_2),.io_in_valid_3(va_1_3_3),.io_out_valid_3(va_2_3_3));
  HWM_PEClusterInt4 blk_3_0(.clock(clock),.io_in_a_0(io_in_a_12),.io_out_a_0(a_3_0_0),.io_in_a_1(io_in_a_13),.io_out_a_1(a_3_0_1),.io_in_a_2(io_in_a_14),.io_out_a_2(a_3_0_2),.io_in_a_3(io_in_a_15),.io_out_a_3(a_3_0_3),.io_in_b_0(b_2_0_0),.io_out_b_0(b_3_0_0),.io_in_b_1(b_2_0_1),.io_out_b_1(b_3_0_1),.io_in_b_2(b_2_0_2),.io_out_b_2(b_3_0_2),.io_in_b_3(b_2_0_3),.io_out_b_3(b_3_0_3),.io_in_d_0(cc_2_0_0),.io_out_c_0(cc_3_0_0),.io_in_d_1(cc_2_0_1),.io_out_c_1(cc_3_0_1),.io_in_d_2(cc_2_0_2),.io_out_c_2(cc_3_0_2),.io_in_d_3(cc_2_0_3),.io_out_c_3(cc_3_0_3),.io_in_control_0_dataflow(cdf_2_0_0),.io_out_control_0_dataflow(cdf_3_0_0),.io_in_control_1_dataflow(cdf_2_0_1),.io_out_control_1_dataflow(cdf_3_0_1),.io_in_control_2_dataflow(cdf_2_0_2),.io_out_control_2_dataflow(cdf_3_0_2),.io_in_control_3_dataflow(cdf_2_0_3),.io_out_control_3_dataflow(cdf_3_0_3),.io_in_control_0_propagate(cpr_2_0_0),.io_out_control_0_propagate(cpr_3_0_0),.io_in_control_1_propagate(cpr_2_0_1),.io_out_control_1_propagate(cpr_3_0_1),.io_in_control_2_propagate(cpr_2_0_2),.io_out_control_2_propagate(cpr_3_0_2),.io_in_control_3_propagate(cpr_2_0_3),.io_out_control_3_propagate(cpr_3_0_3),.io_in_control_0_shift(csh_2_0_0),.io_out_control_0_shift(csh_3_0_0),.io_in_control_1_shift(csh_2_0_1),.io_out_control_1_shift(csh_3_0_1),.io_in_control_2_shift(csh_2_0_2),.io_out_control_2_shift(csh_3_0_2),.io_in_control_3_shift(csh_2_0_3),.io_out_control_3_shift(csh_3_0_3),.io_in_id_0(id_2_0_0),.io_out_id_0(id_3_0_0),.io_in_id_1(id_2_0_1),.io_out_id_1(id_3_0_1),.io_in_id_2(id_2_0_2),.io_out_id_2(id_3_0_2),.io_in_id_3(id_2_0_3),.io_out_id_3(id_3_0_3),.io_in_last_0(la_2_0_0),.io_out_last_0(la_3_0_0),.io_in_last_1(la_2_0_1),.io_out_last_1(la_3_0_1),.io_in_last_2(la_2_0_2),.io_out_last_2(la_3_0_2),.io_in_last_3(la_2_0_3),.io_out_last_3(la_3_0_3),.io_in_valid_0(va_2_0_0),.io_out_valid_0(va_3_0_0),.io_in_valid_1(va_2_0_1),.io_out_valid_1(va_3_0_1),.io_in_valid_2(va_2_0_2),.io_out_valid_2(va_3_0_2),.io_in_valid_3(va_2_0_3),.io_out_valid_3(va_3_0_3));
  HWM_PEClusterInt4 blk_3_1(.clock(clock),.io_in_a_0(a_3_0_0),.io_out_a_0(a_3_1_0),.io_in_a_1(a_3_0_1),.io_out_a_1(a_3_1_1),.io_in_a_2(a_3_0_2),.io_out_a_2(a_3_1_2),.io_in_a_3(a_3_0_3),.io_out_a_3(a_3_1_3),.io_in_b_0(b_2_1_0),.io_out_b_0(b_3_1_0),.io_in_b_1(b_2_1_1),.io_out_b_1(b_3_1_1),.io_in_b_2(b_2_1_2),.io_out_b_2(b_3_1_2),.io_in_b_3(b_2_1_3),.io_out_b_3(b_3_1_3),.io_in_d_0(cc_2_1_0),.io_out_c_0(cc_3_1_0),.io_in_d_1(cc_2_1_1),.io_out_c_1(cc_3_1_1),.io_in_d_2(cc_2_1_2),.io_out_c_2(cc_3_1_2),.io_in_d_3(cc_2_1_3),.io_out_c_3(cc_3_1_3),.io_in_control_0_dataflow(cdf_2_1_0),.io_out_control_0_dataflow(cdf_3_1_0),.io_in_control_1_dataflow(cdf_2_1_1),.io_out_control_1_dataflow(cdf_3_1_1),.io_in_control_2_dataflow(cdf_2_1_2),.io_out_control_2_dataflow(cdf_3_1_2),.io_in_control_3_dataflow(cdf_2_1_3),.io_out_control_3_dataflow(cdf_3_1_3),.io_in_control_0_propagate(cpr_2_1_0),.io_out_control_0_propagate(cpr_3_1_0),.io_in_control_1_propagate(cpr_2_1_1),.io_out_control_1_propagate(cpr_3_1_1),.io_in_control_2_propagate(cpr_2_1_2),.io_out_control_2_propagate(cpr_3_1_2),.io_in_control_3_propagate(cpr_2_1_3),.io_out_control_3_propagate(cpr_3_1_3),.io_in_control_0_shift(csh_2_1_0),.io_out_control_0_shift(csh_3_1_0),.io_in_control_1_shift(csh_2_1_1),.io_out_control_1_shift(csh_3_1_1),.io_in_control_2_shift(csh_2_1_2),.io_out_control_2_shift(csh_3_1_2),.io_in_control_3_shift(csh_2_1_3),.io_out_control_3_shift(csh_3_1_3),.io_in_id_0(id_2_1_0),.io_out_id_0(id_3_1_0),.io_in_id_1(id_2_1_1),.io_out_id_1(id_3_1_1),.io_in_id_2(id_2_1_2),.io_out_id_2(id_3_1_2),.io_in_id_3(id_2_1_3),.io_out_id_3(id_3_1_3),.io_in_last_0(la_2_1_0),.io_out_last_0(la_3_1_0),.io_in_last_1(la_2_1_1),.io_out_last_1(la_3_1_1),.io_in_last_2(la_2_1_2),.io_out_last_2(la_3_1_2),.io_in_last_3(la_2_1_3),.io_out_last_3(la_3_1_3),.io_in_valid_0(va_2_1_0),.io_out_valid_0(va_3_1_0),.io_in_valid_1(va_2_1_1),.io_out_valid_1(va_3_1_1),.io_in_valid_2(va_2_1_2),.io_out_valid_2(va_3_1_2),.io_in_valid_3(va_2_1_3),.io_out_valid_3(va_3_1_3));
  HWM_PEClusterInt4 blk_3_2(.clock(clock),.io_in_a_0(a_3_1_0),.io_out_a_0(a_3_2_0),.io_in_a_1(a_3_1_1),.io_out_a_1(a_3_2_1),.io_in_a_2(a_3_1_2),.io_out_a_2(a_3_2_2),.io_in_a_3(a_3_1_3),.io_out_a_3(a_3_2_3),.io_in_b_0(b_2_2_0),.io_out_b_0(b_3_2_0),.io_in_b_1(b_2_2_1),.io_out_b_1(b_3_2_1),.io_in_b_2(b_2_2_2),.io_out_b_2(b_3_2_2),.io_in_b_3(b_2_2_3),.io_out_b_3(b_3_2_3),.io_in_d_0(cc_2_2_0),.io_out_c_0(cc_3_2_0),.io_in_d_1(cc_2_2_1),.io_out_c_1(cc_3_2_1),.io_in_d_2(cc_2_2_2),.io_out_c_2(cc_3_2_2),.io_in_d_3(cc_2_2_3),.io_out_c_3(cc_3_2_3),.io_in_control_0_dataflow(cdf_2_2_0),.io_out_control_0_dataflow(cdf_3_2_0),.io_in_control_1_dataflow(cdf_2_2_1),.io_out_control_1_dataflow(cdf_3_2_1),.io_in_control_2_dataflow(cdf_2_2_2),.io_out_control_2_dataflow(cdf_3_2_2),.io_in_control_3_dataflow(cdf_2_2_3),.io_out_control_3_dataflow(cdf_3_2_3),.io_in_control_0_propagate(cpr_2_2_0),.io_out_control_0_propagate(cpr_3_2_0),.io_in_control_1_propagate(cpr_2_2_1),.io_out_control_1_propagate(cpr_3_2_1),.io_in_control_2_propagate(cpr_2_2_2),.io_out_control_2_propagate(cpr_3_2_2),.io_in_control_3_propagate(cpr_2_2_3),.io_out_control_3_propagate(cpr_3_2_3),.io_in_control_0_shift(csh_2_2_0),.io_out_control_0_shift(csh_3_2_0),.io_in_control_1_shift(csh_2_2_1),.io_out_control_1_shift(csh_3_2_1),.io_in_control_2_shift(csh_2_2_2),.io_out_control_2_shift(csh_3_2_2),.io_in_control_3_shift(csh_2_2_3),.io_out_control_3_shift(csh_3_2_3),.io_in_id_0(id_2_2_0),.io_out_id_0(id_3_2_0),.io_in_id_1(id_2_2_1),.io_out_id_1(id_3_2_1),.io_in_id_2(id_2_2_2),.io_out_id_2(id_3_2_2),.io_in_id_3(id_2_2_3),.io_out_id_3(id_3_2_3),.io_in_last_0(la_2_2_0),.io_out_last_0(la_3_2_0),.io_in_last_1(la_2_2_1),.io_out_last_1(la_3_2_1),.io_in_last_2(la_2_2_2),.io_out_last_2(la_3_2_2),.io_in_last_3(la_2_2_3),.io_out_last_3(la_3_2_3),.io_in_valid_0(va_2_2_0),.io_out_valid_0(va_3_2_0),.io_in_valid_1(va_2_2_1),.io_out_valid_1(va_3_2_1),.io_in_valid_2(va_2_2_2),.io_out_valid_2(va_3_2_2),.io_in_valid_3(va_2_2_3),.io_out_valid_3(va_3_2_3));
  HWM_PEClusterInt4 blk_3_3(.clock(clock),.io_in_a_0(a_3_2_0),.io_out_a_0(a_3_3_0),.io_in_a_1(a_3_2_1),.io_out_a_1(a_3_3_1),.io_in_a_2(a_3_2_2),.io_out_a_2(a_3_3_2),.io_in_a_3(a_3_2_3),.io_out_a_3(a_3_3_3),.io_in_b_0(b_2_3_0),.io_out_b_0(b_3_3_0),.io_in_b_1(b_2_3_1),.io_out_b_1(b_3_3_1),.io_in_b_2(b_2_3_2),.io_out_b_2(b_3_3_2),.io_in_b_3(b_2_3_3),.io_out_b_3(b_3_3_3),.io_in_d_0(cc_2_3_0),.io_out_c_0(cc_3_3_0),.io_in_d_1(cc_2_3_1),.io_out_c_1(cc_3_3_1),.io_in_d_2(cc_2_3_2),.io_out_c_2(cc_3_3_2),.io_in_d_3(cc_2_3_3),.io_out_c_3(cc_3_3_3),.io_in_control_0_dataflow(cdf_2_3_0),.io_out_control_0_dataflow(cdf_3_3_0),.io_in_control_1_dataflow(cdf_2_3_1),.io_out_control_1_dataflow(cdf_3_3_1),.io_in_control_2_dataflow(cdf_2_3_2),.io_out_control_2_dataflow(cdf_3_3_2),.io_in_control_3_dataflow(cdf_2_3_3),.io_out_control_3_dataflow(cdf_3_3_3),.io_in_control_0_propagate(cpr_2_3_0),.io_out_control_0_propagate(cpr_3_3_0),.io_in_control_1_propagate(cpr_2_3_1),.io_out_control_1_propagate(cpr_3_3_1),.io_in_control_2_propagate(cpr_2_3_2),.io_out_control_2_propagate(cpr_3_3_2),.io_in_control_3_propagate(cpr_2_3_3),.io_out_control_3_propagate(cpr_3_3_3),.io_in_control_0_shift(csh_2_3_0),.io_out_control_0_shift(csh_3_3_0),.io_in_control_1_shift(csh_2_3_1),.io_out_control_1_shift(csh_3_3_1),.io_in_control_2_shift(csh_2_3_2),.io_out_control_2_shift(csh_3_3_2),.io_in_control_3_shift(csh_2_3_3),.io_out_control_3_shift(csh_3_3_3),.io_in_id_0(id_2_3_0),.io_out_id_0(id_3_3_0),.io_in_id_1(id_2_3_1),.io_out_id_1(id_3_3_1),.io_in_id_2(id_2_3_2),.io_out_id_2(id_3_3_2),.io_in_id_3(id_2_3_3),.io_out_id_3(id_3_3_3),.io_in_last_0(la_2_3_0),.io_out_last_0(la_3_3_0),.io_in_last_1(la_2_3_1),.io_out_last_1(la_3_3_1),.io_in_last_2(la_2_3_2),.io_out_last_2(la_3_3_2),.io_in_last_3(la_2_3_3),.io_out_last_3(la_3_3_3),.io_in_valid_0(va_2_3_0),.io_out_valid_0(va_3_3_0),.io_in_valid_1(va_2_3_1),.io_out_valid_1(va_3_3_1),.io_in_valid_2(va_2_3_2),.io_out_valid_2(va_3_3_2),.io_in_valid_3(va_2_3_3),.io_out_valid_3(va_3_3_3));
  assign io_out_a_0 = a_0_3_0;
  assign io_out_a_1 = a_0_3_1;
  assign io_out_a_2 = a_0_3_2;
  assign io_out_a_3 = a_0_3_3;
  assign io_out_a_4 = a_1_3_0;
  assign io_out_a_5 = a_1_3_1;
  assign io_out_a_6 = a_1_3_2;
  assign io_out_a_7 = a_1_3_3;
  assign io_out_a_8 = a_2_3_0;
  assign io_out_a_9 = a_2_3_1;
  assign io_out_a_10 = a_2_3_2;
  assign io_out_a_11 = a_2_3_3;
  assign io_out_a_12 = a_3_3_0;
  assign io_out_a_13 = a_3_3_1;
  assign io_out_a_14 = a_3_3_2;
  assign io_out_a_15 = a_3_3_3;
  assign io_out_b_0 = b_3_0_0;
  assign io_out_b_1 = b_3_0_1;
  assign io_out_b_2 = b_3_0_2;
  assign io_out_b_3 = b_3_0_3;
  assign io_out_c_0 = cc_3_0_0;
  assign io_out_c_1 = cc_3_0_1;
  assign io_out_c_2 = cc_3_0_2;
  assign io_out_c_3 = cc_3_0_3;
  assign io_out_control_0_dataflow = cdf_3_0_0;
  assign io_out_control_1_dataflow = cdf_3_0_1;
  assign io_out_control_2_dataflow = cdf_3_0_2;
  assign io_out_control_3_dataflow = cdf_3_0_3;
  assign io_out_control_0_propagate = cpr_3_0_0;
  assign io_out_control_1_propagate = cpr_3_0_1;
  assign io_out_control_2_propagate = cpr_3_0_2;
  assign io_out_control_3_propagate = cpr_3_0_3;
  assign io_out_control_0_shift = csh_3_0_0;
  assign io_out_control_1_shift = csh_3_0_1;
  assign io_out_control_2_shift = csh_3_0_2;
  assign io_out_control_3_shift = csh_3_0_3;
  assign io_out_id_0 = id_3_0_0;
  assign io_out_id_1 = id_3_0_1;
  assign io_out_id_2 = id_3_0_2;
  assign io_out_id_3 = id_3_0_3;
  assign io_out_last_0 = la_3_0_0;
  assign io_out_last_1 = la_3_0_1;
  assign io_out_last_2 = la_3_0_2;
  assign io_out_last_3 = la_3_0_3;
  assign io_out_valid_0 = va_3_0_0;
  assign io_out_valid_1 = va_3_0_1;
  assign io_out_valid_2 = va_3_0_2;
  assign io_out_valid_3 = va_3_0_3;
  assign io_out_b_4 = b_3_1_0;
  assign io_out_b_5 = b_3_1_1;
  assign io_out_b_6 = b_3_1_2;
  assign io_out_b_7 = b_3_1_3;
  assign io_out_c_4 = cc_3_1_0;
  assign io_out_c_5 = cc_3_1_1;
  assign io_out_c_6 = cc_3_1_2;
  assign io_out_c_7 = cc_3_1_3;
  assign io_out_control_4_dataflow = cdf_3_1_0;
  assign io_out_control_5_dataflow = cdf_3_1_1;
  assign io_out_control_6_dataflow = cdf_3_1_2;
  assign io_out_control_7_dataflow = cdf_3_1_3;
  assign io_out_control_4_propagate = cpr_3_1_0;
  assign io_out_control_5_propagate = cpr_3_1_1;
  assign io_out_control_6_propagate = cpr_3_1_2;
  assign io_out_control_7_propagate = cpr_3_1_3;
  assign io_out_control_4_shift = csh_3_1_0;
  assign io_out_control_5_shift = csh_3_1_1;
  assign io_out_control_6_shift = csh_3_1_2;
  assign io_out_control_7_shift = csh_3_1_3;
  assign io_out_id_4 = id_3_1_0;
  assign io_out_id_5 = id_3_1_1;
  assign io_out_id_6 = id_3_1_2;
  assign io_out_id_7 = id_3_1_3;
  assign io_out_last_4 = la_3_1_0;
  assign io_out_last_5 = la_3_1_1;
  assign io_out_last_6 = la_3_1_2;
  assign io_out_last_7 = la_3_1_3;
  assign io_out_valid_4 = va_3_1_0;
  assign io_out_valid_5 = va_3_1_1;
  assign io_out_valid_6 = va_3_1_2;
  assign io_out_valid_7 = va_3_1_3;
  assign io_out_b_8 = b_3_2_0;
  assign io_out_b_9 = b_3_2_1;
  assign io_out_b_10 = b_3_2_2;
  assign io_out_b_11 = b_3_2_3;
  assign io_out_c_8 = cc_3_2_0;
  assign io_out_c_9 = cc_3_2_1;
  assign io_out_c_10 = cc_3_2_2;
  assign io_out_c_11 = cc_3_2_3;
  assign io_out_control_8_dataflow = cdf_3_2_0;
  assign io_out_control_9_dataflow = cdf_3_2_1;
  assign io_out_control_10_dataflow = cdf_3_2_2;
  assign io_out_control_11_dataflow = cdf_3_2_3;
  assign io_out_control_8_propagate = cpr_3_2_0;
  assign io_out_control_9_propagate = cpr_3_2_1;
  assign io_out_control_10_propagate = cpr_3_2_2;
  assign io_out_control_11_propagate = cpr_3_2_3;
  assign io_out_control_8_shift = csh_3_2_0;
  assign io_out_control_9_shift = csh_3_2_1;
  assign io_out_control_10_shift = csh_3_2_2;
  assign io_out_control_11_shift = csh_3_2_3;
  assign io_out_id_8 = id_3_2_0;
  assign io_out_id_9 = id_3_2_1;
  assign io_out_id_10 = id_3_2_2;
  assign io_out_id_11 = id_3_2_3;
  assign io_out_last_8 = la_3_2_0;
  assign io_out_last_9 = la_3_2_1;
  assign io_out_last_10 = la_3_2_2;
  assign io_out_last_11 = la_3_2_3;
  assign io_out_valid_8 = va_3_2_0;
  assign io_out_valid_9 = va_3_2_1;
  assign io_out_valid_10 = va_3_2_2;
  assign io_out_valid_11 = va_3_2_3;
  assign io_out_b_12 = b_3_3_0;
  assign io_out_b_13 = b_3_3_1;
  assign io_out_b_14 = b_3_3_2;
  assign io_out_b_15 = b_3_3_3;
  assign io_out_c_12 = cc_3_3_0;
  assign io_out_c_13 = cc_3_3_1;
  assign io_out_c_14 = cc_3_3_2;
  assign io_out_c_15 = cc_3_3_3;
  assign io_out_control_12_dataflow = cdf_3_3_0;
  assign io_out_control_13_dataflow = cdf_3_3_1;
  assign io_out_control_14_dataflow = cdf_3_3_2;
  assign io_out_control_15_dataflow = cdf_3_3_3;
  assign io_out_control_12_propagate = cpr_3_3_0;
  assign io_out_control_13_propagate = cpr_3_3_1;
  assign io_out_control_14_propagate = cpr_3_3_2;
  assign io_out_control_15_propagate = cpr_3_3_3;
  assign io_out_control_12_shift = csh_3_3_0;
  assign io_out_control_13_shift = csh_3_3_1;
  assign io_out_control_14_shift = csh_3_3_2;
  assign io_out_control_15_shift = csh_3_3_3;
  assign io_out_id_12 = id_3_3_0;
  assign io_out_id_13 = id_3_3_1;
  assign io_out_id_14 = id_3_3_2;
  assign io_out_id_15 = id_3_3_3;
  assign io_out_last_12 = la_3_3_0;
  assign io_out_last_13 = la_3_3_1;
  assign io_out_last_14 = la_3_3_2;
  assign io_out_last_15 = la_3_3_3;
  assign io_out_valid_12 = va_3_3_0;
  assign io_out_valid_13 = va_3_3_1;
  assign io_out_valid_14 = va_3_3_2;
  assign io_out_valid_15 = va_3_3_3;
endmodule
