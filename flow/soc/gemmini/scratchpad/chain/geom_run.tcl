read_db /home/sam/Geetus2.0/Systole/flow/_probe/Scratchpad_fake/results/asap7/Scratchpad/base/3_place.odb
set block [ord::get_db_block]
set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
proc um {v} { global dbu; return [format %.1f [expr {$v/double($dbu)}]] }
set die [$block getDieArea]
puts "DIE [um [$die xMin]] [um [$die yMin]] [um [$die xMax]] [um [$die yMax]]"
# macros
foreach inst [$block getInsts] {
  set m [$inst getMaster]
  if {[$m isBlock] || [$m getType] == "BLOCK"} {
    set b [$inst getBBox]
    puts "MACRO [$inst getName] [um [$b xMin]] [um [$b yMin]] [um [$b xMax]] [um [$b yMax]]"
  }
}
# macro pin locations
set acc [$block findInst acc_subsystem]
if {$acc != "NULL"} {
  foreach it [$acc getITerms] {
    set mt [$it getMTerm]; set nm [$mt getName]
    if {[regexp {read_req_valid|fromDMA|_io_in_ready|^n8$|^n10$} $nm] || $nm in {n8 n10}} {
      lassign [$it getAvgXY] ok x y
      if {$ok} { puts "ACCPIN $nm [um $x] [um $y]" }
    }
  }
}
# scatter of key instance groups: bounding box + count
foreach pat {write_dispatch_q write_norm_q write_scale_q write_issue_q writer reader} {
  set xmin 1e18; set ymin 1e18; set xmax -1e18; set ymax -1e18; set c 0
  foreach inst [$block getInsts] {
    if {[string match "${pat}*" [$inst getName]] || [string match "${pat}/*" [$inst getName]]} {
      set b [$inst getBBox]; incr c
      set xmin [expr {min($xmin,[$b xMin])}]; set ymin [expr {min($ymin,[$b yMin])}]
      set xmax [expr {max($xmax,[$b xMax])}]; set ymax [expr {max($ymax,[$b yMax])}]
    }
  }
  if {$c} { puts "GRP $pat n=$c bbox [um $xmin] [um $ymin] [um $xmax] [um $ymax]" } else { puts "GRP $pat n=0" }
}
puts "GEOM DONE"; exit
