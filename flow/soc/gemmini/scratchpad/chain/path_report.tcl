proc ps {s} { if {abs($s) < 1e-3} { return [format %.1f [expr {$s*1e12}]] } else { return [format %.1f $s] } }
set block [ord::get_db_block]
set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
proc instloc {block dbu name} {
  set inst [$block findInst $name]
  if {$inst == "NULL"} { return "?,?" }
  set b [$inst getBBox]
  return [format "%.1f,%.1f" [expr {([$b xMin]+[$b xMax])/2.0/$dbu}] [expr {([$b yMin]+[$b yMax])/2.0/$dbu}]]
}
set regs [all_registers]
set n 0
foreach p [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 12 -endpoint_path_count 1] {
  set sp [get_full_name [get_property $p startpoint]]
  set ep [get_full_name [get_property $p endpoint]]
  # instance names: strip the pin
  set spi [regsub {/[^/]*$} $sp ""]; set epi [regsub {/[^/]*$} $ep ""]
  set sl [instloc $block $dbu $spi]; set el [instloc $block $dbu $epi]
  lassign [split $sl ,] sx sy; lassign [split $el ,] ex ey
  set span "?"
  if {$sx != "?" && $ex != "?"} { set span [format "%.0f" [expr {abs($ex-$sx)+abs($ey-$sy)}]] }
  # cell vs net delay split along the path
  set cell 0.0; set net 0.0; set prev ""
  foreach pt [get_property $p points] {
    set pin [get_property $pt pin]; set arr [get_property $pt arrival]
    if {$prev != ""} {
      set d [expr {$arr-$prev}]
      set dir [get_property $pin direction]
      if {$dir == "output" || $dir == "internal"} { set cell [expr {$cell+$d}] } else { set net [expr {$net+$d}] }
    }
    set prev $arr
  }
  incr n
  puts [format "PATH %2d slack=%s span=%s um  cell=%s ps net=%s ps" $n [ps [get_property $p slack]] $span [ps $cell] [ps $net]]
  puts "        from $sp @($sl)"
  puts "        to   $ep @($el)"
}
puts "PATH REPORT DONE"
exit
