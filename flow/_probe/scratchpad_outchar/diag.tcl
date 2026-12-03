# 2026-11-17: checks on the method of outchar.tcl before any library is built from it (read-only):
#  1. why the measured latest arrival of bytesRead[15] (3413.8) is above the library arc (3316.1)
#  2. arrival straight from the path object, per output edge (-rise_to / -fall_to)
#  3. the feedthrough method against a library arc (io_acc_write_0_bits_acc -> bytesRead[5]: 1400.5 rise, 1397.9 fall)
#  4. with every half-rate phase bit at "off", which outputs are constant (so they cannot glitch in the off phase)
source [file dirname [info script]]/load.tcl
set outs [all_outputs]
set_output_delay 0 -clock core_clock $outs
proc ps {t} { return [format %.1f [expr {$t * 1e12}]] }
set b15 [get_ports {io_dma_read_resp_bits_bytesRead[15]}]
puts "DIAG 1 report"
report_checks -to $b15 -path_delay max -format full_clock_expanded -digits 1 -group_path_count 1 > [file dirname [info script]]/diag_b15_max.rpt
report_checks -to $b15 -path_delay min -format full_clock_expanded -digits 1 -group_path_count 1 > [file dirname [info script]]/diag_b15_min.rpt
puts "DIAG 2 arrivals from the path object"
foreach mode {max min} {
  foreach {tag opt} {any -to rise -rise_to fall -fall_to} {
    set ps_ [find_timing_paths -from [all_registers] $opt $b15 -path_delay $mode -group_path_count 1 -endpoint_path_count 1]
    foreach p $ps_ { puts "DIAG 2 $mode $tag arrival [ps [$p data_arrival_time]] slack [get_property $p slack] start [get_full_name [get_property $p startpoint]]" }
  }
}
puts "DIAG 3 feedthrough"
set in [get_ports io_acc_write_0_bits_acc]; set b5 [get_ports {io_dma_read_resp_bits_bytesRead[5]}]
foreach mode {max min} {
  foreach {tag opt} {rise -rise_to fall -fall_to} {
    foreach p [find_timing_paths -from $in $opt $b5 -path_delay $mode -group_path_count 1 -endpoint_path_count 1] {
      puts "DIAG 3 $mode $tag arrival [ps [$p data_arrival_time]] slack [get_property $p slack]"
    }
  }
}
report_checks -from $in -to $b5 -path_delay max -digits 1 -group_path_count 1 > [file dirname [info script]]/diag_ft_max.rpt
puts "DIAG 4 phase bits off"
set ph [get_cells -hierarchical *hr_phase*]
puts "DIAG 4 phase cells [llength $ph]"
set i 0
foreach c $ph { if {$i < 6} { puts "DIAG 4 cell [get_full_name $c] [get_property $c ref_name]" }; incr i }
foreach {val} {1 0} {
  foreach c $ph { foreach q [get_pins -of_objects $c -filter "direction == output"] { set_case_analysis $val $q } }
  set nconst 0; array unset K
  foreach o $outs {
    set v [sta::pin_sim_logic_value [[sta::top_instance] find_pin [get_full_name $o]]]
    if {$v ne "X"} { incr nconst; set g [regsub -all {\[\d+\]} [get_full_name $o] {}]; set K($g=$v) 1 }
  }
  puts "DIAG 4 register output pins at $val: constant outputs $nconst: [lsort [array names K]]"
  foreach c $ph { foreach q [get_pins -of_objects $c -filter "direction == output"] { unset_case_analysis $q } }
}
puts "DIAG DONE"
exit
