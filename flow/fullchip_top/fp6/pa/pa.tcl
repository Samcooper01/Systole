# 2026-11-17, chip top (fp6): the router's pin access check on the macros-only database (pa/reduce.tcl).
# PA_SKIP names a file of "instance pin" lines to disconnect first (the router skips an unconnected pin), so the
# check can be repeated until it lists every refused pin. PA_NOPDN=1 removes the power grid first (to tell a
# power-grid cause from a macro-abstract cause).
read_db [expr {[info exists ::env(PA_ODB)] ? $::env(PA_ODB) : "/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/pa/macros_only.odb"}]
set b [ord::get_db_block]
# PA_KEEP: keep only the macro with this instance name (one macro alone checks in seconds)
if {[info exists ::env(PA_KEEP)]} { foreach i [$b getInsts] { if {[$i getName] ne $::env(PA_KEEP)} { odb::dbInst_destroy $i } }; puts "PA: kept [llength [$b getInsts]] instance(s)" }
if {[info exists ::env(PA_SKIP)] && [file exists $::env(PA_SKIP)]} {
  set fh [open $::env(PA_SKIP)]; set n 0
  foreach line [split [read $fh] "\n"] { if {[llength $line] != 2} continue; lassign $line in pn; set t [[$b findInst $in] findITerm $pn]; $t disconnect; incr n }
  close $fh; puts "PA: $n pins disconnected"
}
if {[info exists ::env(PA_NOPDN)] && $::env(PA_NOPDN)} { set n 0; foreach net [$b getNets] { if {![$net isSpecial]} continue; foreach sw [$net getSWires] { odb::dbSWire_destroy $sw; incr n } }; puts "PA: $n power wires removed" }
source /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/clock/pre_grt.tcl
puts "PA START"
if {[catch {pin_access} m]} { puts "PA FAILED: $m" } else { puts "PA OK" }
exit
