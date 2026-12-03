# 2026-11-17: stop when the loaded design has a black box. Every instantiated master that has a signal pin must have a
# timing cell. A master without one is skipped by the timer without an error, and a timing model written from that
# session silently lacks every check and arc that ends or starts inside it (found on DCache and Frontend: their models
# were exported without the memory libraries, and the setup and hold arcs of the inputs that feed the memories were
# missing or too small by up to 106 ps and 176 ps).
# Usage (after read_liberty and read_db): source check_resolved.tcl ; check_resolved
proc check_resolved {} {
  set seen [dict create]
  foreach i [[ord::get_db_block] getInsts] { dict incr seen [[$i getMaster] getName] }
  set bad {}
  dict for {n k} $seen {
    if {[llength [get_lib_cells -quiet */$n]]} { continue }
    set sig 0
    foreach t [[[ord::get_db] findMaster $n] getMTerms] { if {[$t getSigType] ni {POWER GROUND}} { set sig 1; break } }
    if {$sig} { lappend bad "$n x$k" }
  }
  puts "RESOLVED [dict size $seen] masters in use, [llength $bad] without a timing cell"
  if {[llength $bad]} { puts "Error: masters without a timing cell (black boxes): [join $bad {, }]"; flush stdout; exit 3 }
}
