read_db /home/sam/Geetus2.0/Systole/flow/_probe/wp35e_s2/results/asap7/Scratchpad/base/6_final_vt.odb
set blk [ord::get_db_block]; set u [[ord::get_db_tech] getDbUnitsPerMicron]; set die [$blk getDieArea]
puts [format "DIE %.2f %.2f" [expr {[$die dx]/double($u)}] [expr {[$die dy]/double($u)}]]
foreach bt [$blk getBTerms] {
  set bp [lindex [$bt getBPins] 0]; if {$bp eq ""} { puts "PIN [$bt getName] [$bt getIoType] [$bt getSigType] none none 0 0"; continue }
  set bx [lindex [$bp getBoxes] 0]; set L [[$bx getTechLayer] getName]
  set cx [expr {([$bx xMin]+[$bx xMax])/2}]; set cy [expr {([$bx yMin]+[$bx yMax])/2}]
  set dl [expr {$cx-[$die xMin]}]; set dr [expr {[$die xMax]-$cx}]; set db [expr {$cy-[$die yMin]}]; set dt [expr {[$die yMax]-$cy}]
  set m [lindex [lsort -real [list $dl $dr $db $dt]] 0]
  set e [expr {$m==$dl ? "L" : ($m==$dr ? "R" : ($m==$db ? "B" : "T"))}]
  puts [format "PIN %s %s %s %s %s %.2f %.2f" [$bt getName] [$bt getIoType] [$bt getSigType] $e $L [expr {$cx/double($u)}] [expr {$cy/double($u)}]]
}
exit
