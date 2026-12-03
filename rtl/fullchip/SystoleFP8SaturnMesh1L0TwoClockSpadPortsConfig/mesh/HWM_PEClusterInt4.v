// Auto-generated 4x4 INTEGER PE cluster with REGISTERED PE boundaries.
// PE[r][c] = pe_r_c, row 0 at bottom. Every PE output is registered (aq/bq/...) before
// it feeds the next PE or the cluster boundary, so each hop is reg->wire->PE->reg.
module HWM_PEClusterInt4(
  input clock,
  input  [7:0] io_in_a_0, output [7:0] io_out_a_0,
  input  [7:0] io_in_a_1, output [7:0] io_out_a_1,
  input  [7:0] io_in_a_2, output [7:0] io_out_a_2,
  input  [7:0] io_in_a_3, output [7:0] io_out_a_3,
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
  input  io_in_valid_3, output io_out_valid_3
);
  wire [7:0] a_0_0; wire [19:0] b_0_0; wire [19:0] cc_0_0;
  wire cdf_0_0, cpr_0_0; wire [4:0] csh_0_0; wire [2:0] id_0_0; wire la_0_0, va_0_0;
  reg  [7:0] aq_0_0; reg  [19:0] bq_0_0; reg  [19:0] ccq_0_0;
  reg  cdfq_0_0, cprq_0_0; reg  [4:0] cshq_0_0; reg  [2:0] idq_0_0; reg  laq_0_0, vaq_0_0;
  wire [7:0] a_0_1; wire [19:0] b_0_1; wire [19:0] cc_0_1;
  wire cdf_0_1, cpr_0_1; wire [4:0] csh_0_1; wire [2:0] id_0_1; wire la_0_1, va_0_1;
  reg  [7:0] aq_0_1; reg  [19:0] bq_0_1; reg  [19:0] ccq_0_1;
  reg  cdfq_0_1, cprq_0_1; reg  [4:0] cshq_0_1; reg  [2:0] idq_0_1; reg  laq_0_1, vaq_0_1;
  wire [7:0] a_0_2; wire [19:0] b_0_2; wire [19:0] cc_0_2;
  wire cdf_0_2, cpr_0_2; wire [4:0] csh_0_2; wire [2:0] id_0_2; wire la_0_2, va_0_2;
  reg  [7:0] aq_0_2; reg  [19:0] bq_0_2; reg  [19:0] ccq_0_2;
  reg  cdfq_0_2, cprq_0_2; reg  [4:0] cshq_0_2; reg  [2:0] idq_0_2; reg  laq_0_2, vaq_0_2;
  wire [7:0] a_0_3; wire [19:0] b_0_3; wire [19:0] cc_0_3;
  wire cdf_0_3, cpr_0_3; wire [4:0] csh_0_3; wire [2:0] id_0_3; wire la_0_3, va_0_3;
  reg  [7:0] aq_0_3; reg  [19:0] bq_0_3; reg  [19:0] ccq_0_3;
  reg  cdfq_0_3, cprq_0_3; reg  [4:0] cshq_0_3; reg  [2:0] idq_0_3; reg  laq_0_3, vaq_0_3;
  wire [7:0] a_1_0; wire [19:0] b_1_0; wire [19:0] cc_1_0;
  wire cdf_1_0, cpr_1_0; wire [4:0] csh_1_0; wire [2:0] id_1_0; wire la_1_0, va_1_0;
  reg  [7:0] aq_1_0; reg  [19:0] bq_1_0; reg  [19:0] ccq_1_0;
  reg  cdfq_1_0, cprq_1_0; reg  [4:0] cshq_1_0; reg  [2:0] idq_1_0; reg  laq_1_0, vaq_1_0;
  wire [7:0] a_1_1; wire [19:0] b_1_1; wire [19:0] cc_1_1;
  wire cdf_1_1, cpr_1_1; wire [4:0] csh_1_1; wire [2:0] id_1_1; wire la_1_1, va_1_1;
  reg  [7:0] aq_1_1; reg  [19:0] bq_1_1; reg  [19:0] ccq_1_1;
  reg  cdfq_1_1, cprq_1_1; reg  [4:0] cshq_1_1; reg  [2:0] idq_1_1; reg  laq_1_1, vaq_1_1;
  wire [7:0] a_1_2; wire [19:0] b_1_2; wire [19:0] cc_1_2;
  wire cdf_1_2, cpr_1_2; wire [4:0] csh_1_2; wire [2:0] id_1_2; wire la_1_2, va_1_2;
  reg  [7:0] aq_1_2; reg  [19:0] bq_1_2; reg  [19:0] ccq_1_2;
  reg  cdfq_1_2, cprq_1_2; reg  [4:0] cshq_1_2; reg  [2:0] idq_1_2; reg  laq_1_2, vaq_1_2;
  wire [7:0] a_1_3; wire [19:0] b_1_3; wire [19:0] cc_1_3;
  wire cdf_1_3, cpr_1_3; wire [4:0] csh_1_3; wire [2:0] id_1_3; wire la_1_3, va_1_3;
  reg  [7:0] aq_1_3; reg  [19:0] bq_1_3; reg  [19:0] ccq_1_3;
  reg  cdfq_1_3, cprq_1_3; reg  [4:0] cshq_1_3; reg  [2:0] idq_1_3; reg  laq_1_3, vaq_1_3;
  wire [7:0] a_2_0; wire [19:0] b_2_0; wire [19:0] cc_2_0;
  wire cdf_2_0, cpr_2_0; wire [4:0] csh_2_0; wire [2:0] id_2_0; wire la_2_0, va_2_0;
  reg  [7:0] aq_2_0; reg  [19:0] bq_2_0; reg  [19:0] ccq_2_0;
  reg  cdfq_2_0, cprq_2_0; reg  [4:0] cshq_2_0; reg  [2:0] idq_2_0; reg  laq_2_0, vaq_2_0;
  wire [7:0] a_2_1; wire [19:0] b_2_1; wire [19:0] cc_2_1;
  wire cdf_2_1, cpr_2_1; wire [4:0] csh_2_1; wire [2:0] id_2_1; wire la_2_1, va_2_1;
  reg  [7:0] aq_2_1; reg  [19:0] bq_2_1; reg  [19:0] ccq_2_1;
  reg  cdfq_2_1, cprq_2_1; reg  [4:0] cshq_2_1; reg  [2:0] idq_2_1; reg  laq_2_1, vaq_2_1;
  wire [7:0] a_2_2; wire [19:0] b_2_2; wire [19:0] cc_2_2;
  wire cdf_2_2, cpr_2_2; wire [4:0] csh_2_2; wire [2:0] id_2_2; wire la_2_2, va_2_2;
  reg  [7:0] aq_2_2; reg  [19:0] bq_2_2; reg  [19:0] ccq_2_2;
  reg  cdfq_2_2, cprq_2_2; reg  [4:0] cshq_2_2; reg  [2:0] idq_2_2; reg  laq_2_2, vaq_2_2;
  wire [7:0] a_2_3; wire [19:0] b_2_3; wire [19:0] cc_2_3;
  wire cdf_2_3, cpr_2_3; wire [4:0] csh_2_3; wire [2:0] id_2_3; wire la_2_3, va_2_3;
  reg  [7:0] aq_2_3; reg  [19:0] bq_2_3; reg  [19:0] ccq_2_3;
  reg  cdfq_2_3, cprq_2_3; reg  [4:0] cshq_2_3; reg  [2:0] idq_2_3; reg  laq_2_3, vaq_2_3;
  wire [7:0] a_3_0; wire [19:0] b_3_0; wire [19:0] cc_3_0;
  wire cdf_3_0, cpr_3_0; wire [4:0] csh_3_0; wire [2:0] id_3_0; wire la_3_0, va_3_0;
  reg  [7:0] aq_3_0; reg  [19:0] bq_3_0; reg  [19:0] ccq_3_0;
  reg  cdfq_3_0, cprq_3_0; reg  [4:0] cshq_3_0; reg  [2:0] idq_3_0; reg  laq_3_0, vaq_3_0;
  wire [7:0] a_3_1; wire [19:0] b_3_1; wire [19:0] cc_3_1;
  wire cdf_3_1, cpr_3_1; wire [4:0] csh_3_1; wire [2:0] id_3_1; wire la_3_1, va_3_1;
  reg  [7:0] aq_3_1; reg  [19:0] bq_3_1; reg  [19:0] ccq_3_1;
  reg  cdfq_3_1, cprq_3_1; reg  [4:0] cshq_3_1; reg  [2:0] idq_3_1; reg  laq_3_1, vaq_3_1;
  wire [7:0] a_3_2; wire [19:0] b_3_2; wire [19:0] cc_3_2;
  wire cdf_3_2, cpr_3_2; wire [4:0] csh_3_2; wire [2:0] id_3_2; wire la_3_2, va_3_2;
  reg  [7:0] aq_3_2; reg  [19:0] bq_3_2; reg  [19:0] ccq_3_2;
  reg  cdfq_3_2, cprq_3_2; reg  [4:0] cshq_3_2; reg  [2:0] idq_3_2; reg  laq_3_2, vaq_3_2;
  wire [7:0] a_3_3; wire [19:0] b_3_3; wire [19:0] cc_3_3;
  wire cdf_3_3, cpr_3_3; wire [4:0] csh_3_3; wire [2:0] id_3_3; wire la_3_3, va_3_3;
  reg  [7:0] aq_3_3; reg  [19:0] bq_3_3; reg  [19:0] ccq_3_3;
  reg  cdfq_3_3, cprq_3_3; reg  [4:0] cshq_3_3; reg  [2:0] idq_3_3; reg  laq_3_3, vaq_3_3;
  always @(posedge clock) begin
    aq_0_0 <= a_0_0; bq_0_0 <= b_0_0; ccq_0_0 <= cc_0_0;
    cdfq_0_0 <= cdf_0_0; cprq_0_0 <= cpr_0_0; cshq_0_0 <= csh_0_0; idq_0_0 <= id_0_0; laq_0_0 <= la_0_0; vaq_0_0 <= va_0_0;
    aq_0_1 <= a_0_1; bq_0_1 <= b_0_1; ccq_0_1 <= cc_0_1;
    cdfq_0_1 <= cdf_0_1; cprq_0_1 <= cpr_0_1; cshq_0_1 <= csh_0_1; idq_0_1 <= id_0_1; laq_0_1 <= la_0_1; vaq_0_1 <= va_0_1;
    aq_0_2 <= a_0_2; bq_0_2 <= b_0_2; ccq_0_2 <= cc_0_2;
    cdfq_0_2 <= cdf_0_2; cprq_0_2 <= cpr_0_2; cshq_0_2 <= csh_0_2; idq_0_2 <= id_0_2; laq_0_2 <= la_0_2; vaq_0_2 <= va_0_2;
    aq_0_3 <= a_0_3; bq_0_3 <= b_0_3; ccq_0_3 <= cc_0_3;
    cdfq_0_3 <= cdf_0_3; cprq_0_3 <= cpr_0_3; cshq_0_3 <= csh_0_3; idq_0_3 <= id_0_3; laq_0_3 <= la_0_3; vaq_0_3 <= va_0_3;
    aq_1_0 <= a_1_0; bq_1_0 <= b_1_0; ccq_1_0 <= cc_1_0;
    cdfq_1_0 <= cdf_1_0; cprq_1_0 <= cpr_1_0; cshq_1_0 <= csh_1_0; idq_1_0 <= id_1_0; laq_1_0 <= la_1_0; vaq_1_0 <= va_1_0;
    aq_1_1 <= a_1_1; bq_1_1 <= b_1_1; ccq_1_1 <= cc_1_1;
    cdfq_1_1 <= cdf_1_1; cprq_1_1 <= cpr_1_1; cshq_1_1 <= csh_1_1; idq_1_1 <= id_1_1; laq_1_1 <= la_1_1; vaq_1_1 <= va_1_1;
    aq_1_2 <= a_1_2; bq_1_2 <= b_1_2; ccq_1_2 <= cc_1_2;
    cdfq_1_2 <= cdf_1_2; cprq_1_2 <= cpr_1_2; cshq_1_2 <= csh_1_2; idq_1_2 <= id_1_2; laq_1_2 <= la_1_2; vaq_1_2 <= va_1_2;
    aq_1_3 <= a_1_3; bq_1_3 <= b_1_3; ccq_1_3 <= cc_1_3;
    cdfq_1_3 <= cdf_1_3; cprq_1_3 <= cpr_1_3; cshq_1_3 <= csh_1_3; idq_1_3 <= id_1_3; laq_1_3 <= la_1_3; vaq_1_3 <= va_1_3;
    aq_2_0 <= a_2_0; bq_2_0 <= b_2_0; ccq_2_0 <= cc_2_0;
    cdfq_2_0 <= cdf_2_0; cprq_2_0 <= cpr_2_0; cshq_2_0 <= csh_2_0; idq_2_0 <= id_2_0; laq_2_0 <= la_2_0; vaq_2_0 <= va_2_0;
    aq_2_1 <= a_2_1; bq_2_1 <= b_2_1; ccq_2_1 <= cc_2_1;
    cdfq_2_1 <= cdf_2_1; cprq_2_1 <= cpr_2_1; cshq_2_1 <= csh_2_1; idq_2_1 <= id_2_1; laq_2_1 <= la_2_1; vaq_2_1 <= va_2_1;
    aq_2_2 <= a_2_2; bq_2_2 <= b_2_2; ccq_2_2 <= cc_2_2;
    cdfq_2_2 <= cdf_2_2; cprq_2_2 <= cpr_2_2; cshq_2_2 <= csh_2_2; idq_2_2 <= id_2_2; laq_2_2 <= la_2_2; vaq_2_2 <= va_2_2;
    aq_2_3 <= a_2_3; bq_2_3 <= b_2_3; ccq_2_3 <= cc_2_3;
    cdfq_2_3 <= cdf_2_3; cprq_2_3 <= cpr_2_3; cshq_2_3 <= csh_2_3; idq_2_3 <= id_2_3; laq_2_3 <= la_2_3; vaq_2_3 <= va_2_3;
    aq_3_0 <= a_3_0; bq_3_0 <= b_3_0; ccq_3_0 <= cc_3_0;
    cdfq_3_0 <= cdf_3_0; cprq_3_0 <= cpr_3_0; cshq_3_0 <= csh_3_0; idq_3_0 <= id_3_0; laq_3_0 <= la_3_0; vaq_3_0 <= va_3_0;
    aq_3_1 <= a_3_1; bq_3_1 <= b_3_1; ccq_3_1 <= cc_3_1;
    cdfq_3_1 <= cdf_3_1; cprq_3_1 <= cpr_3_1; cshq_3_1 <= csh_3_1; idq_3_1 <= id_3_1; laq_3_1 <= la_3_1; vaq_3_1 <= va_3_1;
    aq_3_2 <= a_3_2; bq_3_2 <= b_3_2; ccq_3_2 <= cc_3_2;
    cdfq_3_2 <= cdf_3_2; cprq_3_2 <= cpr_3_2; cshq_3_2 <= csh_3_2; idq_3_2 <= id_3_2; laq_3_2 <= la_3_2; vaq_3_2 <= va_3_2;
    aq_3_3 <= a_3_3; bq_3_3 <= b_3_3; ccq_3_3 <= cc_3_3;
    cdfq_3_3 <= cdf_3_3; cprq_3_3 <= cpr_3_3; cshq_3_3 <= csh_3_3; idq_3_3 <= id_3_3; laq_3_3 <= la_3_3; vaq_3_3 <= va_3_3;
  end
  HWM_PE_256 pe_0_0(.clock(clock),
    .io_in_a(io_in_a_0),.io_in_b(io_in_b_0),.io_in_d(io_in_d_0),
    .io_out_a(a_0_0),.io_out_b(b_0_0),.io_out_c(cc_0_0),
    .io_in_control_dataflow(io_in_control_0_dataflow),.io_in_control_propagate(io_in_control_0_propagate),.io_in_control_shift(io_in_control_0_shift),
    .io_out_control_dataflow(cdf_0_0),.io_out_control_propagate(cpr_0_0),.io_out_control_shift(csh_0_0),
    .io_in_id(io_in_id_0),.io_out_id(id_0_0),.io_in_last(io_in_last_0),.io_out_last(la_0_0),
    .io_in_valid(io_in_valid_0),.io_out_valid(va_0_0));
  HWM_PE_256 pe_0_1(.clock(clock),
    .io_in_a(aq_0_0),.io_in_b(io_in_b_1),.io_in_d(io_in_d_1),
    .io_out_a(a_0_1),.io_out_b(b_0_1),.io_out_c(cc_0_1),
    .io_in_control_dataflow(io_in_control_1_dataflow),.io_in_control_propagate(io_in_control_1_propagate),.io_in_control_shift(io_in_control_1_shift),
    .io_out_control_dataflow(cdf_0_1),.io_out_control_propagate(cpr_0_1),.io_out_control_shift(csh_0_1),
    .io_in_id(io_in_id_1),.io_out_id(id_0_1),.io_in_last(io_in_last_1),.io_out_last(la_0_1),
    .io_in_valid(io_in_valid_1),.io_out_valid(va_0_1));
  HWM_PE_256 pe_0_2(.clock(clock),
    .io_in_a(aq_0_1),.io_in_b(io_in_b_2),.io_in_d(io_in_d_2),
    .io_out_a(a_0_2),.io_out_b(b_0_2),.io_out_c(cc_0_2),
    .io_in_control_dataflow(io_in_control_2_dataflow),.io_in_control_propagate(io_in_control_2_propagate),.io_in_control_shift(io_in_control_2_shift),
    .io_out_control_dataflow(cdf_0_2),.io_out_control_propagate(cpr_0_2),.io_out_control_shift(csh_0_2),
    .io_in_id(io_in_id_2),.io_out_id(id_0_2),.io_in_last(io_in_last_2),.io_out_last(la_0_2),
    .io_in_valid(io_in_valid_2),.io_out_valid(va_0_2));
  HWM_PE_256 pe_0_3(.clock(clock),
    .io_in_a(aq_0_2),.io_in_b(io_in_b_3),.io_in_d(io_in_d_3),
    .io_out_a(a_0_3),.io_out_b(b_0_3),.io_out_c(cc_0_3),
    .io_in_control_dataflow(io_in_control_3_dataflow),.io_in_control_propagate(io_in_control_3_propagate),.io_in_control_shift(io_in_control_3_shift),
    .io_out_control_dataflow(cdf_0_3),.io_out_control_propagate(cpr_0_3),.io_out_control_shift(csh_0_3),
    .io_in_id(io_in_id_3),.io_out_id(id_0_3),.io_in_last(io_in_last_3),.io_out_last(la_0_3),
    .io_in_valid(io_in_valid_3),.io_out_valid(va_0_3));
  HWM_PE_256 pe_1_0(.clock(clock),
    .io_in_a(io_in_a_1),.io_in_b(bq_0_0),.io_in_d(ccq_0_0),
    .io_out_a(a_1_0),.io_out_b(b_1_0),.io_out_c(cc_1_0),
    .io_in_control_dataflow(cdfq_0_0),.io_in_control_propagate(cprq_0_0),.io_in_control_shift(cshq_0_0),
    .io_out_control_dataflow(cdf_1_0),.io_out_control_propagate(cpr_1_0),.io_out_control_shift(csh_1_0),
    .io_in_id(idq_0_0),.io_out_id(id_1_0),.io_in_last(laq_0_0),.io_out_last(la_1_0),
    .io_in_valid(vaq_0_0),.io_out_valid(va_1_0));
  HWM_PE_256 pe_1_1(.clock(clock),
    .io_in_a(aq_1_0),.io_in_b(bq_0_1),.io_in_d(ccq_0_1),
    .io_out_a(a_1_1),.io_out_b(b_1_1),.io_out_c(cc_1_1),
    .io_in_control_dataflow(cdfq_0_1),.io_in_control_propagate(cprq_0_1),.io_in_control_shift(cshq_0_1),
    .io_out_control_dataflow(cdf_1_1),.io_out_control_propagate(cpr_1_1),.io_out_control_shift(csh_1_1),
    .io_in_id(idq_0_1),.io_out_id(id_1_1),.io_in_last(laq_0_1),.io_out_last(la_1_1),
    .io_in_valid(vaq_0_1),.io_out_valid(va_1_1));
  HWM_PE_256 pe_1_2(.clock(clock),
    .io_in_a(aq_1_1),.io_in_b(bq_0_2),.io_in_d(ccq_0_2),
    .io_out_a(a_1_2),.io_out_b(b_1_2),.io_out_c(cc_1_2),
    .io_in_control_dataflow(cdfq_0_2),.io_in_control_propagate(cprq_0_2),.io_in_control_shift(cshq_0_2),
    .io_out_control_dataflow(cdf_1_2),.io_out_control_propagate(cpr_1_2),.io_out_control_shift(csh_1_2),
    .io_in_id(idq_0_2),.io_out_id(id_1_2),.io_in_last(laq_0_2),.io_out_last(la_1_2),
    .io_in_valid(vaq_0_2),.io_out_valid(va_1_2));
  HWM_PE_256 pe_1_3(.clock(clock),
    .io_in_a(aq_1_2),.io_in_b(bq_0_3),.io_in_d(ccq_0_3),
    .io_out_a(a_1_3),.io_out_b(b_1_3),.io_out_c(cc_1_3),
    .io_in_control_dataflow(cdfq_0_3),.io_in_control_propagate(cprq_0_3),.io_in_control_shift(cshq_0_3),
    .io_out_control_dataflow(cdf_1_3),.io_out_control_propagate(cpr_1_3),.io_out_control_shift(csh_1_3),
    .io_in_id(idq_0_3),.io_out_id(id_1_3),.io_in_last(laq_0_3),.io_out_last(la_1_3),
    .io_in_valid(vaq_0_3),.io_out_valid(va_1_3));
  HWM_PE_256 pe_2_0(.clock(clock),
    .io_in_a(io_in_a_2),.io_in_b(bq_1_0),.io_in_d(ccq_1_0),
    .io_out_a(a_2_0),.io_out_b(b_2_0),.io_out_c(cc_2_0),
    .io_in_control_dataflow(cdfq_1_0),.io_in_control_propagate(cprq_1_0),.io_in_control_shift(cshq_1_0),
    .io_out_control_dataflow(cdf_2_0),.io_out_control_propagate(cpr_2_0),.io_out_control_shift(csh_2_0),
    .io_in_id(idq_1_0),.io_out_id(id_2_0),.io_in_last(laq_1_0),.io_out_last(la_2_0),
    .io_in_valid(vaq_1_0),.io_out_valid(va_2_0));
  HWM_PE_256 pe_2_1(.clock(clock),
    .io_in_a(aq_2_0),.io_in_b(bq_1_1),.io_in_d(ccq_1_1),
    .io_out_a(a_2_1),.io_out_b(b_2_1),.io_out_c(cc_2_1),
    .io_in_control_dataflow(cdfq_1_1),.io_in_control_propagate(cprq_1_1),.io_in_control_shift(cshq_1_1),
    .io_out_control_dataflow(cdf_2_1),.io_out_control_propagate(cpr_2_1),.io_out_control_shift(csh_2_1),
    .io_in_id(idq_1_1),.io_out_id(id_2_1),.io_in_last(laq_1_1),.io_out_last(la_2_1),
    .io_in_valid(vaq_1_1),.io_out_valid(va_2_1));
  HWM_PE_256 pe_2_2(.clock(clock),
    .io_in_a(aq_2_1),.io_in_b(bq_1_2),.io_in_d(ccq_1_2),
    .io_out_a(a_2_2),.io_out_b(b_2_2),.io_out_c(cc_2_2),
    .io_in_control_dataflow(cdfq_1_2),.io_in_control_propagate(cprq_1_2),.io_in_control_shift(cshq_1_2),
    .io_out_control_dataflow(cdf_2_2),.io_out_control_propagate(cpr_2_2),.io_out_control_shift(csh_2_2),
    .io_in_id(idq_1_2),.io_out_id(id_2_2),.io_in_last(laq_1_2),.io_out_last(la_2_2),
    .io_in_valid(vaq_1_2),.io_out_valid(va_2_2));
  HWM_PE_256 pe_2_3(.clock(clock),
    .io_in_a(aq_2_2),.io_in_b(bq_1_3),.io_in_d(ccq_1_3),
    .io_out_a(a_2_3),.io_out_b(b_2_3),.io_out_c(cc_2_3),
    .io_in_control_dataflow(cdfq_1_3),.io_in_control_propagate(cprq_1_3),.io_in_control_shift(cshq_1_3),
    .io_out_control_dataflow(cdf_2_3),.io_out_control_propagate(cpr_2_3),.io_out_control_shift(csh_2_3),
    .io_in_id(idq_1_3),.io_out_id(id_2_3),.io_in_last(laq_1_3),.io_out_last(la_2_3),
    .io_in_valid(vaq_1_3),.io_out_valid(va_2_3));
  HWM_PE_256 pe_3_0(.clock(clock),
    .io_in_a(io_in_a_3),.io_in_b(bq_2_0),.io_in_d(ccq_2_0),
    .io_out_a(a_3_0),.io_out_b(b_3_0),.io_out_c(cc_3_0),
    .io_in_control_dataflow(cdfq_2_0),.io_in_control_propagate(cprq_2_0),.io_in_control_shift(cshq_2_0),
    .io_out_control_dataflow(cdf_3_0),.io_out_control_propagate(cpr_3_0),.io_out_control_shift(csh_3_0),
    .io_in_id(idq_2_0),.io_out_id(id_3_0),.io_in_last(laq_2_0),.io_out_last(la_3_0),
    .io_in_valid(vaq_2_0),.io_out_valid(va_3_0));
  HWM_PE_256 pe_3_1(.clock(clock),
    .io_in_a(aq_3_0),.io_in_b(bq_2_1),.io_in_d(ccq_2_1),
    .io_out_a(a_3_1),.io_out_b(b_3_1),.io_out_c(cc_3_1),
    .io_in_control_dataflow(cdfq_2_1),.io_in_control_propagate(cprq_2_1),.io_in_control_shift(cshq_2_1),
    .io_out_control_dataflow(cdf_3_1),.io_out_control_propagate(cpr_3_1),.io_out_control_shift(csh_3_1),
    .io_in_id(idq_2_1),.io_out_id(id_3_1),.io_in_last(laq_2_1),.io_out_last(la_3_1),
    .io_in_valid(vaq_2_1),.io_out_valid(va_3_1));
  HWM_PE_256 pe_3_2(.clock(clock),
    .io_in_a(aq_3_1),.io_in_b(bq_2_2),.io_in_d(ccq_2_2),
    .io_out_a(a_3_2),.io_out_b(b_3_2),.io_out_c(cc_3_2),
    .io_in_control_dataflow(cdfq_2_2),.io_in_control_propagate(cprq_2_2),.io_in_control_shift(cshq_2_2),
    .io_out_control_dataflow(cdf_3_2),.io_out_control_propagate(cpr_3_2),.io_out_control_shift(csh_3_2),
    .io_in_id(idq_2_2),.io_out_id(id_3_2),.io_in_last(laq_2_2),.io_out_last(la_3_2),
    .io_in_valid(vaq_2_2),.io_out_valid(va_3_2));
  HWM_PE_256 pe_3_3(.clock(clock),
    .io_in_a(aq_3_2),.io_in_b(bq_2_3),.io_in_d(ccq_2_3),
    .io_out_a(a_3_3),.io_out_b(b_3_3),.io_out_c(cc_3_3),
    .io_in_control_dataflow(cdfq_2_3),.io_in_control_propagate(cprq_2_3),.io_in_control_shift(cshq_2_3),
    .io_out_control_dataflow(cdf_3_3),.io_out_control_propagate(cpr_3_3),.io_out_control_shift(csh_3_3),
    .io_in_id(idq_2_3),.io_out_id(id_3_3),.io_in_last(laq_2_3),.io_out_last(la_3_3),
    .io_in_valid(vaq_2_3),.io_out_valid(va_3_3));
  assign io_out_a_0 = aq_0_3;
  assign io_out_a_1 = aq_1_3;
  assign io_out_a_2 = aq_2_3;
  assign io_out_a_3 = aq_3_3;
  assign io_out_b_0 = bq_3_0; assign io_out_c_0 = ccq_3_0;
  assign io_out_control_0_dataflow = cdfq_3_0; assign io_out_control_0_propagate = cprq_3_0; assign io_out_control_0_shift = cshq_3_0;
  assign io_out_id_0 = idq_3_0; assign io_out_last_0 = laq_3_0; assign io_out_valid_0 = vaq_3_0;
  assign io_out_b_1 = bq_3_1; assign io_out_c_1 = ccq_3_1;
  assign io_out_control_1_dataflow = cdfq_3_1; assign io_out_control_1_propagate = cprq_3_1; assign io_out_control_1_shift = cshq_3_1;
  assign io_out_id_1 = idq_3_1; assign io_out_last_1 = laq_3_1; assign io_out_valid_1 = vaq_3_1;
  assign io_out_b_2 = bq_3_2; assign io_out_c_2 = ccq_3_2;
  assign io_out_control_2_dataflow = cdfq_3_2; assign io_out_control_2_propagate = cprq_3_2; assign io_out_control_2_shift = cshq_3_2;
  assign io_out_id_2 = idq_3_2; assign io_out_last_2 = laq_3_2; assign io_out_valid_2 = vaq_3_2;
  assign io_out_b_3 = bq_3_3; assign io_out_c_3 = ccq_3_3;
  assign io_out_control_3_dataflow = cdfq_3_3; assign io_out_control_3_propagate = cprq_3_3; assign io_out_control_3_shift = cshq_3_3;
  assign io_out_id_3 = idq_3_3; assign io_out_last_3 = laq_3_3; assign io_out_valid_3 = vaq_3_3;
endmodule
