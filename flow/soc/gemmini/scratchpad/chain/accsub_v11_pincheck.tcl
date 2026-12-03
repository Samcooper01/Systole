read_db /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11/results/asap7/AccumulatorSubsystem/base/3_place.odb
set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
array set plan {}
set f [open /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11/io_pins.tcl]; while {[gets $f l] >= 0} { if {[regexp {pin_name \{(\S+)\} -layer (\S+) -location \{(\S+) (\S+)\}} $l -> n ly x y]} { set plan($n) [list $ly $x $y] } }; close $f
set n 0; set far 0; set wide 0; set miss 0
foreach bt [[ord::get_db_block] getBTerms] {
  if {[$bt getSigType] ne "SIGNAL"} continue
  incr n
  if {![info exists plan([$bt getName])]} { incr miss; continue }
  lassign $plan([$bt getName]) ly x y
  foreach bp [$bt getBPins] { foreach b [$bp getBoxes] {
    set cx [expr {([$b xMin] + [$b xMax]) / 2.0 / $dbu}]; set cy [expr {([$b yMin] + [$b yMax]) / 2.0 / $dbu}]
    if {abs($cx - $x) > 0.025 || abs($cy - $y) > 0.025 || [[$b getTechLayer] getName] ne $ly} { incr far }
    if {min([$b getDX], [$b getDY]) > [[$b getTechLayer] getWidth]} { incr wide }
  } }
}
puts "PINCHECK $n signal pins: $miss not in the plan, $far away from the plan, $wide wider than the layer minimum"
exit
