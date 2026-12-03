# A Gemmini loop unroller at half rate (RTL patches 0002 LoopConv, 0003 LoopMatmul; rtl/patches/half_rate).
#
# Every register of the unit except the patch's own phase bit and completion accumulators updates only
# when hr_en (= hr_phase | reset) is high, and hr_phase toggles every cycle. Outside reset, no such
# register can change on two consecutive clock edges, so a path between two of them has two clock
# periods to settle. That is what makes this multicycle constraint valid: it is a property of the
# RTL, checked structurally (every always block gated) and by co-simulation against the original.
#
# Paths that start at an input port, end at an output port, or touch the phase/accumulator
# registers keep the default single-cycle check.
source /home/sam/Geetus2.0/Systole/flow/common/block.sdc

set hr_gated {}
foreach reg [all_registers] {
  if { ![regexp {^hr_(phase|ld_acc|st_acc|ex_acc)} [get_full_name $reg]] } { lappend hr_gated $reg }
}
set_multicycle_path -setup 2 -from $hr_gated -to $hr_gated
set_multicycle_path -hold  1 -from $hr_gated -to $hr_gated
