# 2026-11-17: clock plan closure, one round. Applies the plan (PLANFILE) and its exceptions in full static timing
# (typical corner, ideal clocks, no wires), then writes every setup path with slack below TSET and every hold path
# with slack below -HB as constraint-graph edges with their ZERO-SKEW slack (setup: s0 = s - (L_cap - L_launch);
# hold: h0 = h - (L_launch - L_cap)), so the next solve sees exactly what this plan violated. Outputs
# OUT_max.tsv and OUT_min.tsv (launch, capture, slack) and summary lines "CLOSURE ...".
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
# (2026-11-17) minimum-analysis macro libraries (flow/common/write_min_model.sh): earliest clock-to-output and feedthrough delays, for honest hold
if {[info exists ::env(TT_MINLIBS)]} { foreach l $::env(TT_MINLIBS) { read_liberty -min $l } }
read_db $::env(ODB)
if {[info exists ::env(PRE)]} { source $::env(PRE) }
read_sdc $::env(SDC)
if {[info exists ::env(CASE_SDC)]} { source $::env(CASE_SDC) }
source $::env(PLAN)/plan_exceptions.sdc
proc node {pin} { if {[catch {set c [get_cells -of_objects $pin]}] || [llength $c] == 0} { return PORT }; return [get_full_name $c] }
set L [dict create]; set n 0
set f [open $::env(PLANFILE)]; gets $f
while {[gets $f line] >= 0} {
  lassign [split $line \t] nd lat mac
  if {abs($lat) < 0.5} { continue }
  dict set L $nd $lat
  set c [get_cells $nd]; set cps [get_pins -of_objects $c -filter "is_register_clock"]
  if {[llength $cps]} { set_clock_latency $lat $cps; incr n }
}
close $f
proc lat {nd} { if {[dict exists $::L $nd]} { return [dict get $::L $nd] }; return 0.0 }
puts "CLOSURE latencies applied: $n"
report_worst_slack -max -digits 1
report_worst_slack -min -digits 1
# (2026-11-17, enumeration fix) A path search that asks for MORE THAN ONE path per endpoint reports a path launched by a
# macro's clock-to-output arc WITHOUT the macro's clock tree delay (the library's clock_tree_path value, which ideal-clock
# timing subtracts) whenever that path is not the endpoint's worst one: its arrival is too late by the whole clock tree
# value (Scratchpad 877.7 ps). Measured in plan/wj_loop2.tcl: the same Scratchpad -> register pair is -1224.8 ps with 5
# paths per endpoint and -347.1 ps with 1 (and the pin's own slack agrees with the latter). So paths that START at a macro
# are dropped from every several-paths search (macstart) and taken only from one-path "-from macro" searches.
proc macstart {p} { set sp [get_property $p startpoint]; if {[catch {set c [get_cells -of_objects $sp]}] || [llength $c] == 0} { return 0 }
  return [expr {![regexp {_ASAP7_} [get_property [lindex $c 0] ref_name]]}] }
# Here: the several-paths search keeps only register- and port-launched paths; macro-launched ones come from a one-path
# search per macro.
set macs {}
foreach c [get_cells *] { set r [get_property $c ref_name]
  if {![regexp {_ASAP7_} $r] && ![regexp {^(TAPCELL|FILL|DECAP|TIE)} $r]} { lappend macs $c } }
set nskip 0; set nmac 0
set TSET $::env(TSET); set HB $::env(HB)
# Each search's paths are consumed before the next search starts (a new search recomputes arrivals, so path objects of an
# earlier one must not be kept).
proc take {p mode} {
  set a [node [get_property $p startpoint]]; set b [node [get_property $p endpoint]]
  if {$a eq "PORT" || $b eq "PORT"} { return }
  set s [get_property $p slack]; if {$s eq "" || $s > 1e29} { return }
  incr ::np
  if {$mode eq "max"} { set s0 [expr {$s - ([lat $b] - [lat $a])}] } else { set s0 [expr {$s - ([lat $a] - [lat $b])}] }
  set k "$a\t$b"; if {![dict exists $::E $k] || $s0 < [dict get $::E $k]} { dict set ::E $k $s0 }
}
foreach {mode lim} [list max $TSET min [expr {-$HB}]] {
  set E [dict create]; set np 0
  foreach p [find_timing_paths -path_delay $mode -slack_max $lim -group_path_count 1000000 -endpoint_path_count $::env(KPER) -unique_paths_to_endpoint] {
    if {[macstart $p]} { incr nskip } else { take $p $mode } }
  foreach m $macs { foreach p [find_timing_paths -from $m -path_delay $mode -slack_max $lim -group_path_count 1000000 -endpoint_path_count 1] { take $p $mode; incr nmac } }
  set o [open $::env(OUT)_$mode.tsv w]; dict for {k s} $E { puts $o "$k\t[format %.1f $s]" }; close $o
  puts "CLOSURE $mode: paths below limit $np, edges [dict size $E] (macro-launched: $nskip dropped from the several-paths search, $nmac from one-path searches, both modes so far)"
}
exit
