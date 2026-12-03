# 2026-11-17: the binding loop of the "we" what-if: the accumulator read request queue's read pointer and the Scratchpad.
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
# (2026-11-17) minimum-analysis macro libraries (flow/common/write_min_model.sh): earliest clock-to-output and feedthrough delays, for honest hold
if {[info exists ::env(TT_MINLIBS)]} { foreach l $::env(TT_MINLIBS) { read_liberty -min $l } }
read_db $::env(ODB)
if {[info exists ::env(PRE)]} { source $::env(PRE) }
read_sdc $::env(SDC)
if {[info exists ::env(CASE_SDC)]} { source $::env(CASE_SDC) }
set G system.tile_prci_domain.element_reset_domain_rockettile.gemmini
set r "$G.spad_io_acc_read_req_0_deq_ptrs_0\$_SDFF_PN0_"
puts "=== pointer to the Scratchpad"
report_checks -from [get_cells $r] -to [get_cells $G.spad.hw] -path_delay max -format full -digits 1 -group_path_count 3 -unique_paths_to_endpoint
puts "=== Scratchpad to the pointer"
report_checks -from [get_cells $G.spad.hw] -to [get_pins $r/D] -path_delay max -format full -digits 1
puts "=== every register that launches into the accumulator read request pins, worst slack per pin group"
foreach pat {io_acc_read_req_0_valid io_acc_read_req_0_bits_addr* io_acc_read_req_0_bits_scale_bits* io_acc_read_req_0_bits_*} {
  set ps [get_pins $G.spad.hw/$pat]; set w 1e9; foreach p $ps { set s [get_property $p slack_max]; if {$s ne "" && $s < $w} { set w $s } }
  puts [format "PINS %-40s n %4d worst setup slack %.1f" $pat [llength $ps] $w]
}
puts "=== registers fed by io_acc_read_req_0_ready"
foreach p [find_timing_paths -from [get_pins $G.spad.hw/io_acc_read_req_0_ready] -path_delay max -group_path_count 40 -unique_paths_to_endpoint] {
  puts [format "READY -> %-90s %.1f" [get_full_name [get_property $p endpoint]] [get_property $p slack]]
}
exit
