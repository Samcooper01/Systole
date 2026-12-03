// PROOF 1: the edited ALU equals the original on EVERY input except the one branch that was
// removed: io_fn == UNARY (0x10) with an immediate that is not one of the five explicitly
// handled unary operations. That branch served CLZ, CTZ and CPOP only.
module alu_miter2(input io_dw, input [4:0] io_fn, input [63:0] io_in2, input [63:0] io_in1, output ok);
  wire [63:0] o_out, o_add, n_out, n_add; wire o_cmp, n_cmp;
  RocketALU_orig A(.io_dw(io_dw), .io_fn(io_fn), .io_in2(io_in2), .io_in1(io_in1),
                   .io_out(o_out), .io_adder_out(o_add), .io_cmp_out(o_cmp));
  RocketALU_new  B(.io_dw(io_dw), .io_fn(io_fn), .io_in2(io_in2), .io_in1(io_in1),
                   .io_out(n_out), .io_adder_out(n_add), .io_cmp_out(n_cmp));
  wire [11:0] imm = io_in2[11:0];
  wire removed_branch = (io_fn == 5'h10) && !(imm == 12'h605 || imm == 12'h604 || imm == 12'h080
                                              || imm == 12'h6B8 || imm == 12'h287);
  assign ok = removed_branch || ((o_out == n_out) && (o_add == n_add) && (o_cmp == n_cmp));
endmodule
