# VectorBackend with patch 0009: the FP divide unit's class / reciprocal-estimate results
# (FPDivSqrt est_data, est_exc) are captured on the SECOND cycle after their operands are stable.
# The unit is busy from issue, the operand registers (op_rvs1_elem / op_rvs2_elem) hold, and the
# estimate-table inputs are muxed from those registers only, so every path into those registers
# has two clock periods to settle. Checked by the divider regression (vdiv_check.c: vfclass against
# fclass.d, vfrec7 / vfrsqrt7 checksums against the stock design).
source /home/sam/Geetus2.0/Systole/flow/common/block.sdc

set est_regs {}
foreach reg [all_registers] {
  if { [regexp {fus_9\.est_(data|exc)} [get_full_name $reg]] } { lappend est_regs $reg }
}
if { [llength $est_regs] > 0 } {
  set_multicycle_path -setup 2 -to $est_regs
  set_multicycle_path -hold  1 -to $est_regs
  puts "vb_multicycle.sdc: [llength $est_regs] estimate registers given a two-cycle setup check"
}
