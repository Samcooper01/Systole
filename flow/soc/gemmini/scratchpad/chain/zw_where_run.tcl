read_db /home/sam/Geetus2.0/Systole/flow/_probe/Scratchpad_fake/results/asap7/Scratchpad/base/3_3_place_gp.odb
set block [ord::get_db_block]; set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
array set xs {}
foreach i [$block getInsts] {
  set nm [$i getName]; if {![string match "zero_writer*" $nm] || ![[$i getMaster] isSequential]} continue
  if {[string match "zero_writer_rep_out*" $nm]} { set k "zero_writer_rep_out (queue, unfenced)" } elseif {[string match "zero_writer_pixel_repeater*" $nm]} { set k "zero_writer_pixel_repeater" } else { set k "zero_writer module" }
  lassign [$i getLocation] x y; lappend xs($k) [expr {$x/$dbu}]
}
foreach k [lsort [array names xs]] { set v [lsort -real $xs($k)]; set n [llength $v]; puts [format "ZW %-40s flops %4d  x p5/p50/p95 %4.0f/%4.0f/%4.0f" $k $n [lindex $v [expr {$n/20}]] [lindex $v [expr {$n/2}]] [lindex $v [expr {$n*19/20}]]] }
exit
