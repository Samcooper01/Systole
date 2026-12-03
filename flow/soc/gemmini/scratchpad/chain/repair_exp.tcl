# Calibration (2026-10-22): how much of the placement-stage violation does timing repair recover?
# repair_timing on a copy of the placed database (ideal clock, placement parasitics), slow corner.
proc ps {s} { if {abs($s) < 1e-3} { return [format %.0f [expr {$s*1e12}]] } else { return [format %.0f $s] } }
set regs [all_registers]
proc census {tag} {
  global regs
  set n900 0; set n0 0
  foreach q [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 200000 -endpoint_path_count 1 -slack_max 0] {
    incr n0; if {[get_property $q slack] < -900} { incr n900 }
  }
  set w [lindex [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 1] 0]
  puts "CAL $tag worst [ps [get_property $w slack]] ps; endpoints < -900 ps: $n900; endpoints < 0: $n0; worst from [get_full_name [get_property $w startpoint]] to [get_full_name [get_property $w endpoint]]"
}
census before
puts "CAL repair start [clock format [clock seconds] -format %H:%M]"
repair_timing -setup -setup_margin 0 -max_utilization 70 -skip_pin_swap
puts "CAL repair end [clock format [clock seconds] -format %H:%M]"
estimate_parasitics -placement
census after
exit
