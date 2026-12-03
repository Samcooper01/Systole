// AUTO-GENERATED graybox wrapper (tools/gen_sram_wrappers.py). DO NOT hand-edit.
// Presents the masked RTL memory interface but drives an UNMASKED single-port
// FakeRAM macro (mem_0_ext_phys) for PPA only. The write mask is TIED OFF (full-word
// write), so this is NOT functionally correct: harden for area/timing/power, do
// not run functional sim on the netlist. Replace with a masked OpenRAM macro.
// NOTE: 1R1W memory mapped onto a SINGLE-PORT macro (write priority);
//       read+write collide and area understates a true dual-port cell.
module mem_0_ext(
  input  [8:0] R0_addr,
  input  R0_clk,
  output [2047:0] R0_data,
  input  R0_en,
  input  [8:0] W0_addr,
  input  W0_clk,
  input  [2047:0] W0_data,
  input  W0_en,
  input  [255:0] W0_mask
);
  mem_0_ext_phys phys (
    .clk      (W0_clk),
    .ce_in    ((R0_en | W0_en)),
    .we_in    (W0_en),
    .addr_in  ((W0_en ? W0_addr : R0_addr)),
    .wd_in    (W0_data),
    .rd_out   (R0_data)
  );
endmodule
