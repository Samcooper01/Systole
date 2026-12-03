# For every signal pin of one macro instance in a placed design, the centroid of the OTHER cells and
# die ports on its net (2026-10-19, macro pin derivation, tools/derive_macro_pins.py reads the output).
# Env: PLACED_ODB (read), MACRO_INST (instance name), OUT (text file).
#   MACRO <inst> <xmin> <ymin> <xmax> <ymax>            (microns, die coordinates)
#   PIN <mterm> <n_partners> <cx> <cy>                   (n 0: unconnected or only the macro)
read_db $::env(PLACED_ODB)
set block [ord::get_db_block]
set u [expr {double([$block getDbUnitsPerMicron])}]
set inst [$block findInst $::env(MACRO_INST)]
if {$inst == "NULL"} { puts "no instance $::env(MACRO_INST)"; exit 1 }
set f [open $::env(OUT) w]
set b [$inst getBBox]
puts $f [format "MACRO %s %.3f %.3f %.3f %.3f" $::env(MACRO_INST) [expr {[$b xMin]/$u}] [expr {[$b yMin]/$u}] [expr {[$b xMax]/$u}] [expr {[$b yMax]/$u}]]
set skip {clock reset VDD VSS}
foreach it [$inst getITerms] {
  set mt [[$it getMTerm] getName]
  if {[lsearch -exact $skip $mt] >= 0} continue
  set net [$it getNet]
  if {$net == "NULL"} { puts $f "PIN $mt 0 0 0"; continue }
  set n 0; set sx 0.0; set sy 0.0
  foreach o [$net getITerms] {
    set oi [$o getInst]
    if {[$oi getName] == $::env(MACRO_INST)} continue
    set ob [$oi getBBox]
    set sx [expr {$sx + ([$ob xMin] + [$ob xMax]) / 2.0}]; set sy [expr {$sy + ([$ob yMin] + [$ob yMax]) / 2.0}]; incr n
  }
  foreach bt [$net getBTerms] {
    foreach bp [$bt getBPins] { foreach bx [$bp getBoxes] {
      set sx [expr {$sx + ([$bx xMin] + [$bx xMax]) / 2.0}]; set sy [expr {$sy + ([$bx yMin] + [$bx yMax]) / 2.0}]; incr n; break } ; break }
  }
  if {$n} { puts $f [format "PIN %s %d %.3f %.3f" $mt $n [expr {$sx/$n/$u}] [expr {$sy/$n/$u}]] } else { puts $f "PIN $mt 0 0 0" }
}
close $f
puts "DUMP DONE"
exit
