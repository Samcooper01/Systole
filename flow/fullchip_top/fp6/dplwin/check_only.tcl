# 2026-11-17: placement check only, window by window, on a database the flow saved as "failed" because the check
# itself failed (the legalizer and the improvement pass had finished). If every window passes, the database is written
# to ODB_OUT. This replaces the tail of the flow's detail_place.tcl (check_placement -verbose, write_db); the stage's
# metrics report is not produced.
read_db $::env(ODB_IN)
source [file dirname [info script]]/dpl_windows.tcl
dw::clear_markers
if {[catch {check_placement -verbose} msg]} { puts "CHECK FAILED: $msg"; exit 1 }
set n 0; set un 0
foreach i [[ord::get_db_block] getInsts] { if {![$i isFixed]} { incr n; if {![$i isPlaced]} { incr un } } }
puts "CHECK passed on all windows; movable cells $n, not placed $un"
if {$un} { exit 1 }
write_db $::env(ODB_OUT)
puts "CHECK DONE wrote $::env(ODB_OUT)"
exit
