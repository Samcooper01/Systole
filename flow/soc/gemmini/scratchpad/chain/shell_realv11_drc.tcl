# 2026-10-30 6:20 AM: the frozen routed shell (wp35e 6_final_vt.odb) with the REAL v11 macro abstract under acc_subsystem
# (DRC_DB, written by shell_realv11_drc.sh with swap_macro.tcl), checked for routing design-rule violations in a box
# around the macro (its outline plus DRC_MARGIN um). The shell was routed against the fake v11 abstract: same pins
# (checked rectangle for rectangle), but the obstructions come from the real macro's own routing.
read_db $::env(DRC_DB)
set_thread_count 16
set b [ord::get_db_block]; set u [[ord::get_db_tech] getDbUnitsPerMicron]
set inst [$b findInst acc_subsystem]; set bb [$inst getBBox]
# DRC_SWAP_LEF: put that abstract under the macro in memory only (6:20 AM: a 2.4 GB database copy filled the disk);
# its file name without .lef is the library name and must be unique
if {[info exists ::env(DRC_SWAP_LEF)]} {
  read_lef -library $::env(DRC_SWAP_LEF)
  set ln [file rootname [file tail $::env(DRC_SWAP_LEF)]]; set new ""
  foreach lib [[ord::get_db] getLibs] { if {[$lib getName] eq $ln} { set new [$lib findMaster AccumulatorSubsystem] } }
  if {$new eq "" || $new eq "NULL" || ![$inst swapMaster $new]} { puts "DRC ERROR: could not swap in $ln"; exit 1 }
}
puts "DRC master lib [[[$inst getMaster] getLib] getName]"
set m [expr {int($::env(DRC_MARGIN) * $u)}]
set x1 [expr {[$bb xMin] - $m}]; set y1 [expr {[$bb yMin] - $m}]; set x2 [expr {[$bb xMax] + $m}]; set y2 [expr {[$bb yMax] + $m}]
puts [format "DRC box %.1f %.1f %.1f %.1f um" [expr {$x1/double($u)}] [expr {$y1/double($u)}] [expr {$x2/double($u)}] [expr {$y2/double($u)}]]
drt::check_drc -box [list $x1 $y1 $x2 $y2] -output_file $::env(DRC_RPT)
set n 0; set f [open $::env(DRC_RPT)]; while {[gets $f l] >= 0} { if {[string match "violation type:*" $l]} { incr n } }; close $f
puts "DRC VIOLATIONS $n"
exit
