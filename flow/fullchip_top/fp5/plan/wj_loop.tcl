# 2026-11-17: the binding loop of the "wj" what-if (chip-mode Scratchpad model): the register on io_dma_write_resp_valid.
# Also a table of both slacks (setup, hold) at zero skew on every what-if register's D pin and every Scratchpad signal pin.
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
if {[info exists ::env(TT_MINLIBS)]} { foreach l $::env(TT_MINLIBS) { read_liberty -min $l } }
read_db $::env(ODB)
if {[info exists ::env(PRE)]} { source $::env(PRE) }
read_sdc $::env(SDC)
if {[info exists ::env(CASE_SDC)]} { source $::env(CASE_SDC) }
set G system.tile_prci_domain.element_reset_domain_rockettile.gemmini
set r whatif_spadreg_3167
puts "=== earliest paths into the register on io_dma_write_resp_valid"
report_checks -to [get_pins $r/D] -path_delay min -format full -digits 1 -group_path_count 3 -unique_paths_to_endpoint
puts "=== latest paths into it"
report_checks -to [get_pins $r/D] -path_delay max -format full -digits 1 -group_path_count 3 -unique_paths_to_endpoint
set o [open $::env(PLAN)/wj_pinslack.tsv w]
foreach c [get_cells whatif_spadreg_*] { set p [get_pins [get_full_name $c]/D]
  puts $o "REG\t[get_full_name $c]\t[get_property $p slack_max]\t[get_property $p slack_min]" }
foreach p [get_pins $G.spad.hw/*] { if {[get_property $p direction] ne "input"} { continue }
  puts $o "PIN\t[get_property $p lib_pin_name]\t[get_property $p slack_max]\t[get_property $p slack_min]" }
close $o
puts "WJ LOOP DONE"
exit
