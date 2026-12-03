# 2026-10-24: the AccumulatorSubsystem_0025 signal pins were created 72 nm wide (grown abstract sizes fed back as
# physical pins); Metal 4 / 5 allow 24, 120, 216 ... nm and rectangles only, and the first detailed route stalled at
# 11,810 violations, all within 2 um of the pin edges. Every signal pin box becomes the layer's minimum width across its
# routing direction, same center and length. The export (ABSTRACT_GROW_PINS) grows them again for the parent.
read_db /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_0025/results/asap7/AccumulatorSubsystem/base/5_1_grt.wide_pins.odb
set block [ord::get_db_block]; set n 0; set skip 0
foreach bt [$block getBTerms] {
  if {[$bt getSigType] in {POWER GROUND}} continue
  foreach bp [$bt getBPins] {
    foreach box [$bp getBoxes] {
      set layer [$box getTechLayer]; set wmin [$layer getWidth]; set dir [$layer getDirection]
      set x0 [$box xMin]; set y0 [$box yMin]; set x1 [$box xMax]; set y1 [$box yMax]
      if {$dir eq "HORIZONTAL"} { set c [expr {($y0 + $y1) / 2}]; set y0 [expr {$c - $wmin / 2}]; set y1 [expr {$y0 + $wmin}] } \
      else { set c [expr {($x0 + $x1) / 2}]; set x0 [expr {$c - $wmin / 2}]; set x1 [expr {$x0 + $wmin}] }
      odb::dbBox_destroy $box
      odb::dbBox_create $bp $layer $x0 $y0 $x1 $y1
      incr n
    }
  }
}
puts "PIN WIDTH: $n signal pin boxes set to minimum width"
set w {}; foreach bt [lrange [$block getBTerms] 0 3] { foreach bp [$bt getBPins] { foreach box [$bp getBoxes] { lappend w "[$bt getName] [[$box getTechLayer] getName] [expr {[$box getDX]}]x[expr {[$box getDY]}]" } } }
puts "PIN WIDTH sample (dbu): $w"
write_db /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_0025/results/asap7/AccumulatorSubsystem/base/5_1_grt.odb
