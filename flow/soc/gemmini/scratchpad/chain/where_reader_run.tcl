read_db /home/sam/Geetus2.0/Systole/flow/_probe/Scratchpad_fake/results/asap7/Scratchpad/base/3_place.odb
set block [ord::get_db_block]; set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
array set c {}; set seen {}
foreach i [$block getInsts] { set nm [$i getName]; if {[string match "reader*" $nm] || [string match "*reader/*" $nm]} { set top [string range $nm 0 12]; dict incr seen $top } }
puts "reader-ish top names: [lrange $seen 0 11]"
foreach pat {reader. reader_ reader} {
  set ys {}; set xs {}
  foreach i [$block getInsts] { if {[string match "${pat}*" [$i getName]] && [[$i getMaster] isSequential]} { lassign [$i getLocation] x y; lappend xs [expr {$x/$dbu}]; lappend ys [expr {$y/$dbu}] } }
  set k [llength $ys]; if {!$k} { puts "WHERE $pat none"; continue }; set ys [lsort -real $ys]; set xs [lsort -real $xs]
  puts [format "WHERE %-26s flops=%6d y p5/p50/p95 %4.0f/%4.0f/%4.0f x p5/p50/p95 %4.0f/%4.0f/%4.0f" $pat $k [lindex $ys [expr {$k/20}]] [lindex $ys [expr {$k/2}]] [lindex $ys [expr {$k*19/20}]] [lindex $xs [expr {$k/20}]] [lindex $xs [expr {$k/2}]] [lindex $xs [expr {$k*19/20}]]]
}
exit
