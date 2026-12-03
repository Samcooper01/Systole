read_db /home/sam/Geetus2.0/Systole/flow/_probe/Scratchpad_fake/results/asap7/Scratchpad/base/3_3_place_gp.odb
set block [ord::get_db_block]; set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
proc bins {label insts} {
  global dbu; set h {}; set n 0; set xs {}; set ys {}
  foreach i $insts { lassign [$i getLocation] x y; set y [expr {$y/double($dbu)}]; lappend xs [expr {$x/double($dbu)}]; lappend ys $y; dict incr h [expr {int($y/200)*200}]; incr n }
  if {!$n} { puts "$label n=0"; return }
  set ys [lsort -real $ys]; set xs [lsort -real $xs]
  puts [format "%-34s n=%6d  y p5/p50/p95 = %4.0f/%4.0f/%4.0f  x p5/p50/p95 = %4.0f/%4.0f/%4.0f" $label $n [lindex $ys [expr {$n/20}]] [lindex $ys [expr {$n/2}]] [lindex $ys [expr {$n*19/20}]] [lindex $xs [expr {$n/20}]] [lindex $xs [expr {$n/2}]] [lindex $xs [expr {$n*19/20}]]]
  set row "   y-bins:"; foreach k [lsort -integer [dict keys $h]] { append row " $k:[dict get $h $k]" }; puts $row
}
foreach pat {write_dispatch_q writer_req_writer_req_q writer_req_q writer/ mvin_scale_pixel_repeater reader read_issue_q zero_writer_pixel_repeater xbar buffer} {
  set flops {}; set logic {}; set bufs {}
  foreach i [$block getInsts] {
    set nm [$i getName]; if {![string match "${pat}*" $nm]} continue
    set leaf [lindex [split $nm /] end]
    if {[regexp {^(place|wire|split|rebuffer|max_cap|max_length|load_slew)[0-9]} $leaf]} { lappend bufs $i } elseif {[[$i getMaster] isSequential]} { lappend flops $i } else { lappend logic $i }
  }
  bins "$pat FLOPS" $flops; bins "$pat logic" $logic; bins "$pat resizer bufs" $bufs
}
exit
