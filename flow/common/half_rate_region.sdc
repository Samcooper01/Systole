# Patch 0024 (rtl/patches/0024-dma-half-rate): the Scratchpad's DMA (Direct Memory Access) engines and its move-in
# and move-out queues at half rate on the same clock. Source this AFTER the block's own constraints.
#
# Every register in the region updates only when hr_en (= hr_phase | reset) is high, and hr_phase toggles every
# cycle, so outside reset no region register can change on two consecutive clock edges: a path from one region
# register to another has two periods to settle. That is what makes this multicycle constraint valid. It is a
# property of the RTL (Register Transfer Level): rtl/patches/half_rate/hr_region.py gates every clocked block in
# the region's modules and refuses otherwise, and the inline queues are gated in Chisel (Util.regQueue2's en).
#
# Paths into or out of the region (from or to full-rate registers, the macros, the ports, the phase bit itself)
# keep the default single-cycle check. The region's registers are selected by instance path: the transform marks
# every region module keep_hierarchy, so synthesis keeps their registers under these instances.
set hr_insts {reader writer zero_writer zero_writer_pixel_repeater mvin_scale_pixel_repeater read_issue_q
              write_dispatch_q_q write_norm_q write_scale_q write_issue_q writer_req_q
              dma_read_pipe dma_read_pipe_1 dma_read_pipe_2 dma_read_pipe_3}
# the inline register queues (patches 0018 and 0022), registers of the Scratchpad itself
set hr_inline {reader_resp_ mvin_rep_out_ zero_writer_rep_out_ mvin_scale_acc_out_ acc_dma_out_ dma_read_top_}
set hr_regs {}
array set hr_count {}
foreach r [all_registers] {
  set n [get_full_name $r]
  set parts [split $n /]
  set k ""
  if {[llength $parts] > 1} {
    if {[lsearch -exact $hr_insts [lindex $parts 0]] >= 0} { set k [lindex $parts 0] }
  } else {
    foreach p $hr_inline { if {[string first $p $n] == 0} { set k $p; break } }
    # a region instance synthesis flattened (the queues whose enable comes from Chisel are not keep_hierarchy)
    if {$k eq ""} { foreach i $hr_insts { if {[string first "${i}." $n] == 0} { set k $i; break } } }
  }
  if {$k ne ""} { lappend hr_regs $r; incr hr_count($k) }
}
foreach k [lsort [array names hr_count]] { puts "HALF RATE REGION $k: $hr_count($k) registers" }
puts "HALF RATE REGION total: [llength $hr_regs] registers"
if {[llength $hr_regs] == 0} { error "half_rate_region.sdc: no region registers found" }
set_multicycle_path -setup 2 -from $hr_regs -to $hr_regs
set_multicycle_path -hold  1 -from $hr_regs -to $hr_regs

# ---- Crossing exception 1: region -> the scratchpad banks' write registers (patch 0021's spad_wr_{addr,data,mask}_<bank>).
# These registers load every cycle and the bank uses them only when spad_wr_valid_<bank> (the registered arbitrated
# valid) is high. On an off-phase cycle the region's write requests are gated off (Util.hrGate on mvin_rep_out and
# zero_writer_rep_out), so the arbitrated valid can only be the execute controller's write, and then the arbitration
# multiplexer selects the execute controller's address, data and mask, not the region's. So a value the region
# launched is used by the bank only at the end of an on-phase cycle: two periods. The valid register is NOT in this
# set (its path from the region goes through the phase gate and keeps one cycle), nor is any path from the phase bits
# or from full-rate logic.
set hr_wr {}
foreach r [all_registers] {
  set n [get_full_name $r]
  if {[regexp {^spad_wr_(addr|data|mask)_[0-9]} $n]} { lappend hr_wr $r }
}
puts "HALF RATE CROSSING bank write registers: [llength $hr_wr]"
if {[llength $hr_wr] > 0} {
  set_multicycle_path -setup 2 -from $hr_regs -to $hr_wr
  set_multicycle_path -hold  1 -from $hr_regs -to $hr_wr
}

# ---- Crossing exception 2: region -> the accumulator macro's data-only input ports. The list is generated from the
# partitioned netlist by rtl/patches/half_rate/hr_macro_pins.py (its header holds the argument and the audit): every
# internal pin such a port reaches is write or request data that the macro stores or uses only under its valid, and
# on an off-phase cycle the region's valids into the macro are gated off and the execute controller's selects have
# priority. Set hr_macro_pins_file before sourcing this file to apply it.
if {[info exists hr_macro_pins_file]} {
  set hr_mp {}
  set fh [open $hr_macro_pins_file]; set ports [split [string trim [read $fh]] "\n"]; close $fh
  foreach p $ports {
    foreach q [get_pins -quiet [list "acc_subsystem/$p" "acc_subsystem/${p}\[*\]"]] { lappend hr_mp $q }
  }
  puts "HALF RATE CROSSING macro data pins: [llength $ports] ports, [llength $hr_mp] pins"
  if {[llength $hr_mp] == 0} { error "half_rate_region.sdc: no macro data pins found" }
  set_multicycle_path -setup 2 -from $hr_regs -to $hr_mp
  set_multicycle_path -hold  1 -from $hr_regs -to $hr_mp
}
