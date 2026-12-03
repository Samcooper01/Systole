# 2026-11-17: measure what OpenSTA's write_timing_model leaves out of a block's macro model: the EARLIEST arrival at
# every output. The writer exports clock-to-output and input-to-output arcs for the latest arrival only
# (MakeTimingModel.cc, min_max_ = max), so a parent's hold analysis at the block's outputs is optimistic.
# This script reads the block's frozen database under the writer's own conditions (no port delays, no port loads, no
# derating, no source latency: MM_SDC is the block's constraint file with those commands removed) and writes, per
# output and per output edge, the latest and earliest arrival: from the clock (pass A) and from every input that has
# an input-to-output arc in the model (pass B). Read-only. min_model.py turns the table into a minimum library.
#   env: ORFS, MM_RES (results directory), MM_SDC, MM_LIBS, MM_MINLIBS (child minimum libraries), MM_FTIN (file: one
#        input per line), MM_TSV (output), MM_EXTRA (optional Tcl file sourced after the two passes)
# Rows:  C <output> <rise latest> <rise earliest> <fall latest> <fall earliest>      (ps from the clock port; NA = no path)
#        F <input> <output> <rise|fall> <latest> <earliest>                          (ps from the input port)
set RES $::env(MM_RES)
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(MM_LIBS) { read_liberty $l }
foreach l $::env(MM_MINLIBS) { read_liberty -min $l }
read_db $RES/6_final.odb
# stop on a black box (an instantiated master without a timing cell): its arcs would be silently missing
source [file dirname [file normalize [info script]]]/check_resolved.tcl
check_resolved
read_sdc $::env(MM_SDC)
read_spef $RES/6_final.spef
if {[llength [all_clocks]] > 1} { puts "MINMODEL STOP: [llength [all_clocks]] clocks, this script handles one"; exit 1 }
if {[llength [all_clocks]] == 0} { create_clock -name mm_virtual -period 1000; set hasclk 0 } else { set_propagated_clock [all_clocks]; set hasclk 1 }
set clk [lindex [all_clocks] 0]
# Arrivals launched at an input merge with register-launched arrivals of the same clock, so the inputs are pushed out
# of the way: far early for the latest-arrival analysis, far late for the earliest-arrival analysis. Then the extreme
# arrival at an output is always register-launched (pass A), and an input's own paths are read back with the offset
# removed (pass B).
set BIG 100000.0
set ins [all_inputs -no_clocks]; set outs [all_outputs]
if {[llength $ins]} { set_input_delay -clock $clk -max -$BIG $ins; set_input_delay -clock $clk -min $BIG $ins }
set_output_delay -clock $clk 0 $outs
set o [open $::env(MM_TSV) w]
set top [sta::top_instance]; set nc 0; set nopin 0
# sta::vertex_worst_arrival_path_rf reads the arrivals as they stand and does not start the search (it returns NULL on a
# fresh session), so one path query first makes the timer compute every arrival
find_timing_paths -path_delay min_max -group_path_count 1
if {$hasclk} {
  foreach port $outs {
    set n [get_full_name $port]; set pin [$top find_pin $n]
    if {$pin eq "NULL" || $pin eq ""} { incr nopin; continue }
    set v [lindex [$pin vertices] end]; set row {}; set any 0
    foreach rf {rise fall} { foreach mm {max min} {
      set p [sta::vertex_worst_arrival_path_rf $v $rf $mm]
      if {$p eq "NULL" || $p eq ""} { lappend row NA; continue }
      set a [expr {[$p arrival] * 1e12}]
      if {abs($a) > $BIG / 2} { lappend row NA } else { lappend row [format %.2f $a]; set any 1 }
    } }
    if {$any} { puts $o "C\t$n\t[join $row \t]"; incr nc }
  }
}
puts "MINMODEL pass A: $nc outputs with a clocked arrival, [llength $outs] outputs, $nopin not found"; flush stdout
set nf 0; set f [open $::env(MM_FTIN)]; set ftin [split [string trim [read $f]] \n]; close $f
foreach in $ftin {
  if {$in eq ""} { continue }
  set ip [get_ports $in]; array unset A
  foreach mm {max min} { foreach rf {rise fall} {
    foreach p [find_timing_paths -from $ip -${rf}_to $outs -path_delay $mm -slack_max 1e12 -group_path_count 10000000 -endpoint_path_count 1 -unique_paths_to_endpoint] {
      set e [get_full_name [get_property $p endpoint]]
      set A($e,$rf,$mm) [expr {[$p data_arrival_time] * 1e12 + ($mm eq "max" ? $BIG : -$BIG)}]
    }
  } }
  foreach k [lsort [array names A *,max]] {
    lassign [split $k ,] e rf mm
    set mn [expr {[info exists A($e,$rf,min)] ? [format %.2f $A($e,$rf,min)] : "NA"}]
    puts $o "F\t$in\t$e\t$rf\t[format %.2f $A($k)]\t$mn"; incr nf
  }
}
close $o
puts "MINMODEL pass B: [llength $ftin] inputs, $nf input-to-output edges"
# block-specific measurements under the same conditions (optional): a Tcl file sourced here
if {[info exists ::env(MM_EXTRA)] && $::env(MM_EXTRA) ne ""} { flush stdout; source $::env(MM_EXTRA) }
puts "MINMODEL DONE"
exit
