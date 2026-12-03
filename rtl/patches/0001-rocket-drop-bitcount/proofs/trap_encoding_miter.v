module dec_miter(input [31:0] i, output ok);
  // the expression added to Rocket.sv, verbatim
  wire mine = i[31:25] == 7'b0110000 & i[24:22] == 3'b000 & i[21:20] != 2'b11
            & i[14:12] == 3'b001 & i[6:4] == 3'b001 & i[2:0] == 3'b011;
  // the six instructions from the RISC-V Zbb encoding tables, each written out in full
  function automatic is_insn(input [31:0] x, input [4:0] rs2, input [6:0] op);
    is_insn = x[31:25] == 7'b0110000 && x[24:20] == rs2 && x[14:12] == 3'b001 && x[6:0] == op;
  endfunction
  wire spec = is_insn(i,5'b00000,7'b0010011) || is_insn(i,5'b00001,7'b0010011) || is_insn(i,5'b00010,7'b0010011)
           || is_insn(i,5'b00000,7'b0011011) || is_insn(i,5'b00001,7'b0011011) || is_insn(i,5'b00010,7'b0011011);
  assign ok = (mine == spec);
endmodule
