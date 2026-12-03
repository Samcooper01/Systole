read_db /home/sam/Geetus2.0/Systole/flow/_probe/Scratchpad_fake/results/asap7/Scratchpad/base/3_5_place_dp-failed.odb
set block [ord::get_db_block]
set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
set f [open /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/dpl_fail_cells.txt]; set names [split [string trim [read $f]] "\n"]; close $f
array set bin {}; set inFence 0; set grpd 0; set n 0
foreach nm $names {
  set inst [$block findInst $nm]; if {$inst eq "NULL"} continue
  incr n
  lassign [$inst getLocation] x y
  set ux [expr {$x/double($dbu)}]; set uy [expr {$y/double($dbu)}]
  if {$ux>=340 && $ux<=660 && $uy>=1582 && $uy<=1696} { incr inFence }
  if {[$inst getGroup] ne "NULL"} { incr grpd }
  set k "[expr {int($ux/100)*100}],[expr {int($uy/100)*100}]"
  set bin($k) [expr {[info exists bin($k)]?$bin($k)+1:1}]
}
puts "FAILED n=$n inside_fence_box=$inFence in_a_group=$grpd"
set l {}; foreach k [array names bin] { lappend l [list $k $bin($k)] }
foreach e [lrange [lsort -integer -decreasing -index 1 $l] 0 9] { puts "BIN [lindex $e 0] [lindex $e 1]" }
# fence box: how many cells currently sit inside it, group members vs non-members
set mem 0; set non 0
foreach inst [$block getInsts] {
  lassign [$inst getLocation] x y; set ux [expr {$x/double($dbu)}]; set uy [expr {$y/double($dbu)}]
  if {$ux>=340 && $ux<=660 && $uy>=1582 && $uy<=1696} { if {[$inst getGroup] ne "NULL"} {incr mem} else {incr non} }
}
puts "IN FENCE BOX: group members=$mem non-members=$non"
exit
