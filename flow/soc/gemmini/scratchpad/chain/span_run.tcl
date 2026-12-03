read_db /home/sam/Geetus2.0/Systole/flow/_probe/Scratchpad_fake/results/asap7/Scratchpad/base/3_3_place_gp.odb
set block [ord::get_db_block]
set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
proc um {v} { global dbu; return [format %.1f [expr {$v/double($dbu)}]] }
foreach pat {write_dispatch_q write_norm_q writer} {
  set xmin 1e18; set ymin 1e18; set xmax -1e18; set ymax -1e18; set c 0
  foreach inst [$block getInsts] {
    set nm [$inst getName]
    if {[string match "${pat}*" $nm]} {
      set b [$inst getBBox]; incr c
      set xmin [expr {min($xmin,[$b xMin])}]; set ymin [expr {min($ymin,[$b yMin])}]
      set xmax [expr {max($xmax,[$b xMax])}]; set ymax [expr {max($ymax,[$b yMax])}]
    }
  }
  if {$c} { puts "GRP $pat n=$c bbox [um $xmin] [um $ymin] [um $xmax] [um $ymax]" }
}
puts "SPAN DONE"; exit
