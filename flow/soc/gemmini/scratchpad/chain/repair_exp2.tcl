# 2026-10-22: after a timing-repair pass on the wp6 placement, how much stands between it and 1 GHz typical?
# 1 GHz typical ~ 1370 ps at the slow corner (typical/slow = 1.37 on the routed blocks), i.e. slack -470 ps
# against the 900 ps slow-corner clock.
proc ps {s} { if {abs($s) < 1e-3} { return [format %.0f [expr {$s*1e12}]] } else { return [format %.0f $s] } }
set regs [all_registers]
repair_timing -setup -setup_margin 0 -max_utilization 70 -skip_pin_swap
estimate_parasitics -placement
array set cnt {}; array set worst {}; set n470 0; set n700 0
foreach q [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 300000 -endpoint_path_count 1 -slack_max -470] {
  incr n470; set s [get_property $q slack]; if {$s < -700} { incr n700 }
  set e [get_full_name [get_property $q endpoint]]; regsub -all {\[[0-9]+\]} $e {[*]} e; regsub {/[^/]*$} $e "" e; regsub -all {_[0-9]+(\$|_|$)} $e {_N\1} e
  set cnt($e) [expr {[info exists cnt($e)] ? $cnt($e)+1 : 1}]; if {![info exists worst($e)] || $s < $worst($e)} { set worst($e) $s }
}
puts "GHZ after repair: endpoints beyond -470 ps (short of 1 GHz typical): $n470; beyond -700: $n700"
set l {}; foreach k [array names cnt] { lappend l [list $k $cnt($k)] }
foreach e [lrange [lsort -integer -decreasing -index 1 $l] 0 19] { set k [lindex $e 0]; puts [format "GHZ %6d worst %6s  %s" $cnt($k) [ps $worst($k)] [string range $k 0 110]] }
exit
