# 2026-11-16: fp5 clock group plan, the macro boundaries at ANY slack. edges.tcl keeps only endpoints with setup slack
# at or below SMAX, so a path into a macro with a large slack (the Mesh's inputs, about +1850 ps) was missing and the
# schedule let the Mesh drift without bound. Here, for every hard macro, every path out of it and into it, setup (max)
# and hold (min), worst per (launch node, capture node). Writes plan/edges_mac_max.tsv and plan/edges_mac_min.tsv
# (launch, capture, slack at zero skew). Typical corner, ideal clocks, no wires.
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
# (2026-11-17) minimum-analysis macro libraries (flow/common/write_min_model.sh): earliest clock-to-output and feedthrough delays, for honest hold
if {[info exists ::env(TT_MINLIBS)]} { foreach l $::env(TT_MINLIBS) { read_liberty -min $l } }
read_db $::env(ODB)
if {[info exists ::env(PRE)]} { source $::env(PRE) }
read_sdc $::env(SDC)
if {[info exists ::env(CASE_SDC)]} { source $::env(CASE_SDC) }
set P $::env(PLAN); set K $::env(KPER)
proc node {pin} { if {[catch {set c [get_cells -of_objects $pin]}] || [llength $c] == 0} { return PORT }; return [get_full_name $c] }
# (2026-11-17, enumeration fix) A path search that asks for MORE THAN ONE path per endpoint reports a path launched by a
# macro's clock-to-output arc WITHOUT the macro's clock tree delay (the library's clock_tree_path value, which ideal-clock
# timing subtracts) whenever that path is not the endpoint's worst one: its arrival is too late by the whole clock tree
# value (Scratchpad 877.7 ps). Measured in plan/wj_loop2.tcl: the same Scratchpad -> register pair is -1224.8 ps with 5
# paths per endpoint and -347.1 ps with 1 (and the pin's own slack agrees with the latter). So paths that START at a macro
# are dropped from every several-paths search (macstart) and taken only from one-path "-from macro" searches.
proc macstart {p} { set sp [get_property $p startpoint]; if {[catch {set c [get_cells -of_objects $sp]}] || [llength $c] == 0} { return 0 }
  return [expr {![regexp {_ASAP7_} [get_property [lindex $c 0] ref_name]]}] }
# Here: the "to" search (several paths per macro input pin) drops macro-launched paths; the "from" search (one path per
# endpoint) of the launching macro already has each of them, macro-to-macro paths included.
set nskip 0
set macs {}
foreach c [get_cells *] { set r [get_property $c ref_name]
  if {![regexp {_ASAP7_} $r] && ![regexp {^(TAPCELL|FILL|DECAP|TIE)} $r]} { lappend macs $c } }
puts "MACROS [llength $macs]"; flush stdout
foreach mode {max min} {
  set E [dict create]; set np 0
  foreach m $macs {
    set ins [get_pins -of_objects $m -filter "direction == input"]
    foreach dir {from to} {
      if {$dir eq "from"} { set ps [find_timing_paths -from $m -path_delay $mode -slack_max 100000 -group_path_count 1000000 -endpoint_path_count 1] } \
      else { set ps [find_timing_paths -to $ins -path_delay $mode -slack_max 100000 -group_path_count 1000000 -endpoint_path_count $K -unique_paths_to_endpoint] }
      foreach p $ps {
        if {$dir eq "to" && [macstart $p]} { incr nskip; continue }
        incr np
        set k "[node [get_property $p startpoint]]\t[node [get_property $p endpoint]]"; set s [get_property $p slack]
        if {$s eq "" || $s > 1e29} { continue }
        if {![dict exists $E $k] || $s < [dict get $E $k]} { dict set E $k $s }
      }
    }
    set rss [lindex [regexp -inline {VmRSS:\s+(\d+)} [read [set fh [open /proc/self/status]]]] 1]; close $fh
    puts "EDGES_MAC $mode [get_full_name $m]: paths $np edges [dict size $E] rss_mb [expr {$rss / 1024}]"; flush stdout
  }
  set o [open $P/edges_mac[expr {[info exists ::env(TAG)] ? $::env(TAG) : {}}]_$mode.tsv w]; dict for {k s} $E { puts $o "$k\t[format %.1f $s]" }; close $o
  puts "EDGES_MAC $mode DONE [dict size $E] (macro-launched paths dropped from the to-searches so far: $nskip)"; flush stdout
}
exit
