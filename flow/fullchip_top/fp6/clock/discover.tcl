# 2026-11-17: what hangs on each clock of the chip top (database only, no timing): for every clock port, its net's loads
# by kind (register clock pins, hardened macro clock pins with their location, other gates), following buffers,
# inverters and gates downstream. Input: env ODB. Prints rows "CLKNET <depth> <net> regs <n> macros <n> gates <n>".
read_db $::env(ODB)
set block [ord::get_db_block]; set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
proc walk {net depth via} {
  global dbu seen
  if {[info exists seen([$net getName])]} { return }; set seen([$net getName]) 1
  set regs 0; set macs {}; set gates {}; set sx 0.0; set sy 0.0
  foreach it [$net getITerms] {
    if {![$it isInputSignal]} continue
    set inst [$it getInst]; set m [$inst getMaster]; set mn [$m getName]; set pn [[$it getMTerm] getName]
    if {[$m isBlock]} {
      set b [$it getBBox]
      lappend macs [format "%s %s/%s (%.1f,%.1f)" $mn [$inst getName] $pn [expr {([$b xMin]+[$b xMax])/2.0/$dbu}] [expr {([$b yMin]+[$b yMax])/2.0/$dbu}]]
    } elseif {[regexp {^(DFF|SDF|ASYNC_DFF|DHL|DLL|ICG)} $mn] && ($pn eq "CLK" || $pn eq "CLKN")} {
      if {[regexp {^(DHL|DLL|ICG)} $mn]} { lappend gates [list $inst $mn $pn] } else { incr regs }
    } else { lappend gates [list $inst $mn $pn] }
  }
  puts [format "CLKNET %d %s (via %s): regs %d macros %d other cells %d" $depth [$net getName] $via $regs [llength $macs] [llength $gates]]
  foreach m $macs { puts "   MACRO $m" }
  foreach g $gates {
    lassign $g inst mn pn
    puts "   CELL $mn [$inst getName] pin $pn"
    foreach ot [$inst getITerms] { if {[$ot isOutputSignal] && [$ot getNet] ne "NULL"} { walk [$ot getNet] [expr {$depth+1}] "[$inst getName]/[[$ot getMTerm] getName]" } }
  }
}
foreach p {clock_uncore jtag_TCK serial_tl_0_clock_in} {
  set bt [$block findBTerm $p]; if {$bt eq "NULL"} { puts "PORT $p: not found"; continue }
  puts "PORT $p placed [$bt getFirstPinPlacementStatus]"
  walk [$bt getNet] 0 "port $p"
}
puts "DISCOVER DONE"
exit
