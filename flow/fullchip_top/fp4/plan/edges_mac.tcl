# 2026-11-16: fp4 clock group plan, the macro boundaries at ANY slack. edges.tcl keeps only endpoints with setup slack
# at or below SMAX, so a path into a macro with a large slack (the Mesh's inputs, about +1850 ps) was missing and the
# schedule let the Mesh drift without bound. Here, for every hard macro, every path out of it and into it, setup (max)
# and hold (min), worst per (launch node, capture node). Writes plan/edges_mac_max.tsv and plan/edges_mac_min.tsv
# (launch, capture, slack at zero skew). Typical corner, ideal clocks, no wires.
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
read_db $::env(ODB)
read_sdc $::env(SDC)
set P $::env(PLAN); set K $::env(KPER)
proc node {pin} { if {[catch {set c [get_cells -of_objects $pin]}]} { return PORT }; return [get_full_name $c] }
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
        incr np
        set k "[node [get_property $p startpoint]]\t[node [get_property $p endpoint]]"; set s [get_property $p slack]
        if {$s eq "" || $s > 1e29} { continue }
        if {![dict exists $E $k] || $s < [dict get $E $k]} { dict set E $k $s }
      }
    }
    set rss [lindex [regexp -inline {VmRSS:\s+(\d+)} [read [set fh [open /proc/self/status]]]] 1]; close $fh
    puts "EDGES_MAC $mode [get_full_name $m]: paths $np edges [dict size $E] rss_mb [expr {$rss / 1024}]"; flush stdout
  }
  set o [open $P/edges_mac_$mode.tsv w]; dict for {k s} $E { puts $o "$k\t[format %.1f $s]" }; close $o
  puts "EDGES_MAC $mode DONE [dict size $E]"; flush stdout
}
exit
