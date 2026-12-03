# 2026-11-17, chip top (fp6): where does the clock delay of the synthesized tree come from? Typical corner, placement
# parasitics, clock wires modeled on M7 (as clock/balance.tcl). Read-only: nothing is written. For a few clock sinks it
# walks the clock path upward and prints the stages with the largest delay, split into cell delay and wire delay.
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
read_db $::env(ODB)
read_sdc $::env(SDC)
# the clock gates' enable arcs are off (clock/pre_cts_v2.tcl explains why)
if {[file exists /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/clock/gate_arcs.sdc]} { source /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/clock/gate_arcs.sdc }
source $::env(ORFS)/flow/platforms/asap7/setRC.tcl
set_wire_rc -clock -layer M7
set_propagated_clock [all_clocks]
estimate_parasitics -placement
set block [ord::get_db_block]; set dbu [expr {double([$block getDbUnitsPerMicron])}]
proc arr {pin} { set a [get_property $pin arrival_max_rise]; if {$a eq "" || $a < -1e20} { set a [get_property $pin arrival_max_fall] }; return $a }
proc slw {pin} { if {[catch {set s [get_property $pin slew_max_rise]}]} { return -1 }; return $s }
# a database instance by name (register names with brackets are found through the timing engine)
proc dbi {name} { set i [$::block findInst $name]; if {$i eq "NULL"} { set i [sta::sta_to_db_inst [lindex [get_cells $name] 0]] }; return $i }
proc fin {a} { return [expr {$a ne "" && $a > -1e20 && $a < 1e20}] }
# one step up: from an input pin (instance name, pin name) to the clock input of the instance driving its net
proc up {iname pname} {
  set inst [dbi $iname]; set it [$inst findITerm $pname]; set net [$it getNet]; if {$net eq "NULL"} { return {} }
  set drv ""; foreach t [$net getITerms] { if {[$t isOutputSignal]} { set drv $t; break } }
  if {$drv eq ""} { return [list PORT [$net getName] [llength [$net getITerms]]] }
  set di [$drv getInst]; set best ""; set ba -1e30
  foreach t [$di getITerms] {
    if {![$t isInputSignal]} continue
    set a [arr [get_pins [$di getName]/[[$t getMTerm] getName]]]
    if {[fin $a] && $a > $ba} { set ba $a; set best [[$t getMTerm] getName] }
  }
  return [list [$di getName] $best [[$drv getMTerm] getName] [expr {[llength [$net getITerms]] - 1}] [$net getName]]
}
proc walk {title iname pname} {
  puts "DIAG ===== $title: $iname/$pname"
  set a0 [arr [get_pins $iname/$pname]]
  puts [format "DIAG   arrival %s ps (rise %s, fall %s)" $a0 [get_property [get_pins $iname/$pname] arrival_max_rise] [get_property [get_pins $iname/$pname] arrival_max_fall]]
  set rows {}; set n 0; set ci $iname; set cp $pname
  while {$n < 400} {
    set u [up $ci $cp]; if {[llength $u] == 0} { puts "DIAG   stopped: pin $ci/$cp has no net"; break }
    if {[lindex $u 0] eq "PORT"} { puts "DIAG   reached port net [lindex $u 1] after $n stages"; break }
    lassign $u di dp dy fo nn
    if {$dp eq ""} { puts "DIAG   stopped at $di ([[[dbi $di] getMaster] getName]): no input with an arrival; net $nn"; break }
    set ain [arr [get_pins $di/$dp]]; set aout [arr [get_pins $di/$dy]]; set asink [arr [get_pins $ci/$cp]]
    lassign [[dbi $di] getLocation] x1 y1; lassign [[dbi $ci] getLocation] x2 y2
    set dist [expr {(abs($x1 - $x2) + abs($y1 - $y2)) / $::dbu}]
    set bb [[$::block findNet $nn] getTermBBox]; set hp [expr {([$bb dx] + [$bb dy]) / $::dbu}]
    lappend rows [list [expr {$asink - $ain}] [expr {$aout - $ain}] [expr {$asink - $aout}] $n [[[dbi $di] getMaster] getName] [expr {$x1 / $::dbu}] [expr {$y1 / $::dbu}] $fo $dist $hp [slw [get_pins $ci/$cp]] $di]
    set ci $di; set cp $dp; incr n
  }
  set tc 0; set tw 0; foreach r $rows { set tc [expr {$tc + [lindex $r 1]}]; set tw [expr {$tw + [lindex $r 2]}] }
  puts [format "DIAG   %d stages: cell delay %.0f ps, wire delay %.0f ps" [llength $rows] $tc $tw]
  puts "DIAG   largest stages (stage 0 drives the sink): total = cell + wire | driver at (x, y) | fanout | to next um | net half-perimeter um | slew at next ps"
  foreach r [lrange [lsort -real -decreasing -index 0 $rows] 0 11] {
    lassign $r t c w n m x y fo d hp s di
    puts [format "DIAG   stage %3d %7.0f = %6.0f + %7.0f | %-22s (%7.1f, %7.1f) | fo %5d | %7.1f | %8.1f | %7.0f | %s" $n $t $c $w [string range $m 0 21] $x $y $fo $d $hp $s [string range $di 0 40]]
  }
}
# every register: arrival histogram and where the late ones sit
set best ""; set ba -1e30; set worst ""; set wa 1e30; array set H {}; array set W {}; set nreg 0
foreach r [all_registers -edge_triggered] {
  set cp [get_pins -quiet -of_objects $r -filter "is_clock"]; if {$cp eq ""} continue
  set a [get_property [lindex $cp 0] arrival_max_rise]; if {![fin $a]} continue
  incr nreg; set b [expr {int($a / 5000.0)}]; if {![info exists H($b)]} { set H($b) 0 }; incr H($b)
  if {$a > $ba} { set ba $a; set best [get_full_name $r] }
  if {$a < $wa && $a > 8000 && [string match DFF* [[[sta::sta_to_db_inst $r] getMaster] getName]]} { set wa $a; set worst [get_full_name $r] }
  if {$a > 30000} {
    lassign [[sta::sta_to_db_inst $r] getLocation] x y; set x [expr {$x / $dbu}]; set y [expr {$y / $dbu}]
    set w [expr {$x <= 1616 ? "L" : ($y < 200 ? "B" : ($y > 3688 ? "T" : "R"))}]
    set k "$w [expr {int($x / 500) * 500}]"; if {![info exists W($k)]} { set W($k) 0 }; incr W($k)
  }
}
puts "DIAG registers with a clock arrival: $nreg"
foreach b [lsort -integer [array names H]] { puts [format "DIAG   arrival %2d to %2d ns: %7d registers" [expr {$b * 5}] [expr {$b * 5 + 5}] $H($b)] }
puts "DIAG registers later than 30 ns, by window and 500 um column of x:"
foreach k [lsort -dictionary [array names W]] { puts [format "DIAG   %-8s %7d" $k $W($k)] }
walk "latest register" $best CLK
catch { walk "an early main register" $worst CLK } m; puts "DIAG   ($m)"
set fh [open /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/clock/groups.tsv]
foreach line [split [read $fh] "\n"] {
  set f [split $line "\t"]; if {[llength $f] != 6} continue
  lassign $f node parent kind buf probe lat
  if {$node in {MeshInt128 mem_1_ext VectorBackend}} { set i [string last / $probe]; walk "macro $node" [string range $probe 0 [expr {$i - 1}]] [string range $probe [expr {$i + 1}] end] }
}
close $fh
# the macros, and the registers per 250 um tile (x index, y index: count)
foreach inst [$block getInsts] {
  if {![[$inst getMaster] isBlock]} continue
  set b [$inst getBBox]
  puts [format "DIAG MACRO %-22s %8.1f %8.1f %8.1f %8.1f" [string range [[$inst getMaster] getName] 0 21] [expr {[$b xMin] / $dbu}] [expr {[$b yMin] / $dbu}] [expr {[$b xMax] / $dbu}] [expr {[$b yMax] / $dbu}]]
}
array set TL {}
foreach r [all_registers -edge_triggered] {
  set i [sta::sta_to_db_inst $r]; if {[[$i getMaster] isBlock]} continue
  lassign [$i getLocation] x y; set k "[expr {int($x / $dbu / 250)}] [expr {int($y / $dbu / 250)}]"
  if {![info exists TL($k)]} { set TL($k) 0 }; incr TL($k)
}
for {set ty 15} {$ty >= 0} {incr ty -1} {
  set line [format "DIAG TILE y%2d:" $ty]
  for {set tx 0} {$tx <= 20} {incr tx} { set k "$tx $ty"; append line [format " %5d" [expr {[info exists TL($k)] ? $TL($k) : 0}]] }
  puts $line
}
puts "DIAG DONE"
exit
