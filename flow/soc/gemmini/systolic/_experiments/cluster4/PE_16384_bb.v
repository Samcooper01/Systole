// Auto-generated blackbox stub for PE_16384 (ports only) - for the synth frontend.
module PE_16384(
  input clock, input reset,
  input  [7:0] io_in_a_bits,  input  [15:0] io_in_b_bits,  input  [15:0] io_in_d_bits,
  output [7:0] io_out_a_bits, output [15:0] io_out_b_bits, output [15:0] io_out_c_bits,
  input  io_in_control_dataflow,  input  io_in_control_propagate,  input  [3:0] io_in_control_shift,
  output io_out_control_dataflow, output io_out_control_propagate, output [3:0] io_out_control_shift,
  input  [2:0] io_in_id,  output [2:0] io_out_id,
  input  io_in_last,  output io_out_last,  input  io_in_valid, output io_out_valid
);
endmodule
