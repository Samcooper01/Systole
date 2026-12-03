module tb;
  reg [7:0] a, b; reg [15:0] c; wire [15:0] d; integer errors = 0;
  MacUnit dut(.io_in_a_bits(a), .io_in_b_bits(b), .io_in_c_bits(c), .io_out_d_bits(d));
  task chk(input [7:0] ta, input [7:0] tb, input [15:0] tc, input [15:0] exp,
           input [255:0] nm); begin
    a=ta; b=tb; c=tc; #2;
    if (d === exp) $display("PASS %0s  out=%h", nm, d);
    else begin $display("FAIL %0s  a=%h b=%h c=%h got=%h exp=%h", nm, ta,tb,tc,d,exp); errors=errors+1; end
  end endtask
  initial begin
    chk(8'h40, 8'h44, 16'h3c00, 16'h4700, "2.0*3.0+1.0=7.0");
    chk(8'h3c, 8'h40, 16'h3800, 16'h4300, "1.5*2.0+0.5=3.5");
    chk(8'hc0, 8'h44, 16'h4400, 16'hc000, "-2.0*3.0+4.0=-2.0");
    chk(8'h48, 8'h48, 16'h0000, 16'h4c00, "4.0*4.0+0.0=16.0");
    chk(8'h30, 8'h30, 16'h3c00, 16'h3d00, "0.5*0.5+1.0=1.25");
    chk(8'h4e, 8'h40, 16'hc200, 16'h4980, "7.0*2.0+-3.0=11.0");
    chk(8'h00, 8'h4a, 16'h4200, 16'h4200, "0.0*5.0+3.0=3.0");
    chk(8'h38, 8'h38, 16'h3c00, 16'h4000, "1.0*1.0+1.0=2.0");
    chk(8'hbc, 8'hc0, 16'h0000, 16'h4200, "-1.5*-2.0+0.0=3.0");
    chk(8'h44, 8'h28, 16'h3800, 16'h3d00, "3.0*0.25+0.5=1.25");
    chk(8'h4c, 8'h48, 16'hc800, 16'h4c00, "6.0*4.0+-8.0=16.0");
    chk(8'h28, 8'h30, 16'h3000, 16'h3400, "0.25*0.5+0.125=0.25");
    chk(8'hc8, 8'h40, 16'h4900, 16'h4000, "-4.0*2.0+10.0=2.0");
    chk(8'h4a, 8'h4a, 16'h0000, 16'h4e40, "5.0*5.0+0.0=25.0");
    if (errors==0) $display("\n==== ALL 14 FP8 MAC VECTORS PASS ====");
    else $display("\n==== %0d FAILURES ====", errors);
    $finish; end
endmodule
