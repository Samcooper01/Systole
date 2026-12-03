# 2026-11-29: DEF for the picture layouts (read only on the source database). STRIP_POWER=1: the top-level power and
# ground wires and the design rule markers are removed from the in-memory copy first (picture of the signal routing).
read_db $::env(ODB)
set b [ord::get_db_block]
if {[info exists ::env(STRIP_POWER)] && $::env(STRIP_POWER) == 1} {
  set n 0; foreach net [$b getNets] { if {[$net isSpecial]} { foreach w [$net getSWires] { odb::dbSWire_destroy $w; incr n } } }
  foreach c [$b getMarkerCategories] { odb::dbMarkerCategory_destroy $c }
  puts "DEF stripped $n power/ground wire groups"
}
write_def $::env(DEF_OUT)
puts "DEF done $::env(DEF_OUT)"
