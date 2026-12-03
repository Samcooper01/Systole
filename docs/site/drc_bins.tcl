# Bin the detailed router's violation markers from a routed database into a coarse grid.
# Read-only: the database is never written. Output: one line per non-empty bin,
#   <bin x> <bin y> <count>
# plus one CAT line per marker category, written to $::env(DRC_OUT).
#   openroad -no_init -exit drc_bins.tcl   (with DRC_DB, DRC_OUT and DRC_BIN set)
read_db $::env(DRC_DB)
set block [ord::get_db_block]
set dbu [$block getDbUnitsPerMicron]
set bin [expr {$::env(DRC_BIN) * $dbu}]
set out [open $::env(DRC_OUT) w]
array set grid {}
set total 0
proc walk {cat} {
  global grid total bin out
  puts $out "CAT [$cat getName] [llength [$cat getMarkers]]"
  foreach m [$cat getMarkers] {
    set r [$m getBBox]
    set cx [expr {([$r xMin] + [$r xMax]) / 2}]
    set cy [expr {([$r yMin] + [$r yMax]) / 2}]
    set k "[expr {$cx / $bin}] [expr {$cy / $bin}]"
    if {[info exists grid($k)]} { incr grid($k) } else { set grid($k) 1 }
    incr total
  }
  foreach sub [$cat getMarkerCategories] { walk $sub }
}
foreach c [$block getMarkerCategories] { walk $c }
foreach k [array names grid] { puts $out "$k $grid($k)" }
puts $out "TOTAL $total"
close $out
puts "DRC BINS DONE $total"
