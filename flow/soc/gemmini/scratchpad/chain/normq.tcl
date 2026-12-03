proc ps {s} { if {abs($s) < 1e-3} { return [format %.1f [expr {$s*1e12}]] } else { return [format %.1f $s] } }
set block [ord::get_db_block]; set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
proc yx {c} { global block dbu; set i [$block findInst [get_full_name $c]]; if {$i eq "NULL"} {return "?"}; lassign [$i getLocation] x y; return [format "%.0f,%.0f" [expr {$x/double($dbu)}] [expr {$y/double($dbu)}]] }
foreach pat {write_norm_q.ram_ext/Memory* write_issue_q.ram_ext.Memory*} {
  set eps [get_pins -hierarchical -quiet "${pat}/D"]
  if {[llength $eps] == 0} { set eps [get_pins -quiet "${pat}/D"] }
  set p [lindex [find_timing_paths -to $eps -sort_by_slack -group_path_count 1] 0]
  if {$p eq ""} { puts "NONE $pat"; continue }
  puts "== $pat worst [ps [get_property $p slack]] from [get_full_name [get_property $p startpoint]]"
  set prevy ""
  foreach pt [get_property $p points] {
    set pin [get_property $pt pin]
    if {[get_property $pin direction] ne "output"} continue
    set c [get_cells -of_objects $pin]; set m [get_property $c ref_name]
    if {[string match BUF* $m]} continue
    puts "   [get_full_name $pin] $m @[yx $c]"
  }
}
exit
