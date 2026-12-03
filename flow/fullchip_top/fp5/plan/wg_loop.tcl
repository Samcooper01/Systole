# 2026-11-17: the binding loop of the "wg" what-if (registers only where patch 0033 has them): Scratchpad <-> DCache.
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
# (2026-11-17) minimum-analysis macro libraries (flow/common/write_min_model.sh): earliest clock-to-output and feedthrough delays, for honest hold
if {[info exists ::env(TT_MINLIBS)]} { foreach l $::env(TT_MINLIBS) { read_liberty -min $l } }
read_db $::env(ODB)
if {[info exists ::env(PRE)]} { source $::env(PRE) }
read_sdc $::env(SDC)
if {[info exists ::env(CASE_SDC)]} { source $::env(CASE_SDC) }
set T system.tile_prci_domain.element_reset_domain_rockettile
set G $T.gemmini
puts "=== Scratchpad to the DCache"
report_checks -from [get_cells $G.spad.hw] -to [get_cells $T.dcache] -path_delay max -format full -digits 1
puts "=== DCache to the Scratchpad"
report_checks -from [get_cells $T.dcache] -to [get_cells $G.spad.hw] -path_delay max -format full -digits 1
puts "=== Scratchpad output pins: worst setup slack of the paths that START at each pin group (zero skew)"
set W [dict create]
foreach p [get_pins $G.spad.hw/* -filter "direction == output"] {
  set n [lindex [split [get_full_name $p] /] end]
  regsub -all {\[\d+\]} $n {} g; regsub -all {_\d+} $g {_N} g
  set s [get_property $p slack_max]
  if {$s eq ""} { continue }
  if {![dict exists $W $g] || $s < [lindex [dict get $W $g] 0]} { dict set W $g [list $s $n] }
}
dict for {g v} $W { puts [format "OUT %-50s %9.1f  %s" $g [lindex $v 0] [lindex $v 1]] }
puts "=== Scratchpad input pins: worst setup slack per pin group (zero skew)"
set W [dict create]
foreach p [get_pins $G.spad.hw/* -filter "direction == input"] {
  set n [lindex [split [get_full_name $p] /] end]
  regsub -all {\[\d+\]} $n {} g; regsub -all {_\d+} $g {_N} g
  set s [get_property $p slack_max]
  if {$s eq ""} { continue }
  if {![dict exists $W $g] || $s < [lindex [dict get $W $g] 0]} { dict set W $g [list $s $n] }
}
dict for {g v} $W { puts [format "IN  %-50s %9.1f  %s" $g [lindex $v 0] [lindex $v 1]] }
exit
