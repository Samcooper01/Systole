read_db /home/sam/Geetus2.0/Systole/flow/_probe/Scratchpad_fake/results/asap7/Scratchpad/base/3_3_place_gp.odb
set block [ord::get_db_block]
set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
proc A {inst} { set m [$inst getMaster]; return [expr {[$m getWidth]*[$m getHeight]}] }
# band rectangle in DBU
set bx0 [expr {int(70*$dbu)}]; set by0 [expr {int(1582*$dbu)}]; set bx1 [expr {int(866*$dbu)}]; set by1 [expr {int(1736*$dbu)}]
set bandArea [expr {(866-70)*(1736-1582)}]
# fenced cell area per group + total
array set grpA {}; set fencedA 0.0; set fencedN 0
foreach inst [$block getInsts] {
  set nm [$inst getName]
  foreach p {write_dispatch_q write_norm_q write_scale_q write_issue_q} {
    if {[string match "${p}*" $nm]} {
      set a [A $inst]; set grpA($p) [expr {[info exists grpA($p)]?$grpA($p)+$a:$a}]
      set fencedA [expr {$fencedA+$a}]; incr fencedN; break
    }
  }
}
puts [format "BAND area=%.0f um2 (796 x 154)" $bandArea]
foreach p {write_dispatch_q write_norm_q write_scale_q write_issue_q} {
  if {[info exists grpA($p)]} { puts [format "  %-18s cellarea=%.0f um2" $p [expr {$grpA($p)/($dbu*$dbu)}]] }
}
puts [format "FENCED total=%.0f um2 in %d insts; band util = %.1f%%" [expr {$fencedA/($dbu*$dbu)}] $fencedN [expr {100.0*$fencedA/($dbu*$dbu)/$bandArea}]]
# how many rows actually exist in the band (macro/obstruction may eat some)
puts "DONE"; exit
