read_db /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/results/asap7/ChipTop/base/5_2_route.odb
set b [ord::get_db_block]
puts "SURVEY dbModules: [llength [$b getModules]]  modInsts: [llength [$b getModInsts]]"
array set c {}
foreach i [$b getInsts] {
  if {[[$i getMaster] isBlock]} { continue }
  set parts [split [$i getName] .]
  set k [join [lrange $parts 0 [expr {min(4, [llength $parts] - 2)}]] .]
  if {[llength $parts] < 2} { set k "(top level)" }
  incr c($k)
}
foreach k [array names c] { lappend l [list $c($k) $k] }
foreach e [lrange [lsort -integer -decreasing -index 0 $l] 0 24] { puts [format "SURVEY %8d  %s" {*}$e] }
puts "SURVEY layers: [join [lmap L [[ord::get_db_tech] getLayers] {expr {[$L getType] eq "ROUTING" ? [$L getName] : [continue]}}] { }]"
