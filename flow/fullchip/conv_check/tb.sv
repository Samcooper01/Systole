// Exhaustive check of SystoleInt20ToFP16: print every input's output (2^20 lines)
module tb;
  reg [19:0] x; wire [15:0] y; integer i, f;
  SystoleInt20ToFP16 dut(.in(x), .out(y));
  initial begin
    f = $fopen("conv_out.txt", "w");
    for (i = 0; i < (1 << 20); i = i + 1) begin x = i[19:0]; #1; $fwrite(f, "%0d %0d\n", $signed(x), y); end
    $fclose(f); $finish;
  end
endmodule
