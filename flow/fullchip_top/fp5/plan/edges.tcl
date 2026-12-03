# 2026-11-16: fp5 exact clock-scheduling check, step 1: the register-to-register setup constraint graph. Typical corner,
# ideal clocks, no wires, every clock pin at 0. One edge per (launch node, capture node) with its worst setup slack s:
# a schedule L needs L_capture - L_launch >= -s. Nodes = registers and hardened macros (one clock each); chip ports are
# the fixed node PORT. Only edges with s <= SMAX are kept: dropping edges only removes constraints, so a negative loop in
# this graph proves no clock schedule exists. Writes plan/edges.tsv (launch, capture, slack).
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
# (2026-11-17) minimum-analysis macro libraries (flow/common/write_min_model.sh): earliest clock-to-output and feedthrough delays, for honest hold
if {[info exists ::env(TT_MINLIBS)]} { foreach l $::env(TT_MINLIBS) { read_liberty -min $l } }
read_db $::env(ODB)
if {[info exists ::env(PRE)]} { source $::env(PRE) }
read_sdc $::env(SDC)
if {[info exists ::env(CASE_SDC)]} { source $::env(CASE_SDC) }
set P $::env(PLAN); set SMAX $::env(SMAX); set K $::env(KPER)
proc node {pin} { if {[catch {set c [get_cells -of_objects $pin]}] || [llength $c] == 0} { return PORT }; return [get_full_name $c] }
# Memory: one search over the whole chip at 20 paths per endpoint ran out of 40 GB. So: endpoints first (data pins of
# registers and input pins of macros whose pin slack is at most SMAX), then the path search in chunks of 2000 endpoints.
set ends {}
foreach c [get_cells *] {
  set r [get_property $c ref_name]
  if {[regexp {^(TAPCELL|FILL|DECAP|TIE)} $r]} { continue }
  set isreg [regexp {^(DFF|SDF|ASYNC_DFF|DHL|DLL)} $r]; set ismac [expr {![regexp {_ASAP7_} $r]}]
  if {!$isreg && !$ismac} { continue }
  foreach p [get_pins -of_objects $c -filter "direction == input"] {
    if {[get_property $p is_register_clock]} { continue }
    set sl [get_property $p slack_max]
    if {$sl ne "" && $sl <= $SMAX} { lappend ends $p }
  }
}
puts "EDGES endpoints at or below $SMAX ps: [llength $ends]"; flush stdout
# (2026-11-17, enumeration fix) A path search that asks for MORE THAN ONE path per endpoint reports a path launched by a
# macro's clock-to-output arc WITHOUT the macro's clock tree delay (the library's clock_tree_path value, which ideal-clock
# timing subtracts) whenever that path is not the endpoint's worst one: its arrival is too late by the whole clock tree
# value (Scratchpad 877.7 ps). Measured in plan/wj_loop2.tcl: the same Scratchpad -> register pair is -1224.8 ps with 5
# paths per endpoint and -347.1 ps with 1 (and the pin's own slack agrees with the latter). So paths that START at a macro
# are dropped from every several-paths search (macstart) and taken only from one-path "-from macro" searches.
proc macstart {p} { set sp [get_property $p startpoint]; if {[catch {set c [get_cells -of_objects $sp]}] || [llength $c] == 0} { return 0 }
  return [expr {![regexp {_ASAP7_} [get_property [lindex $c 0] ref_name]]}] }
# Here: macro-launched paths are left to edges_mac.tcl, which finds every one of them at any slack.
set E [dict create]; set np 0; set nskip 0
for {set i 0} {$i < [llength $ends]} {incr i $::env(CHUNK)} {
  set chunk [lrange $ends $i [expr {$i + $::env(CHUNK) - 1}]]
  foreach p [find_timing_paths -to $chunk -path_delay max -slack_max $SMAX -group_path_count 1000000 -endpoint_path_count $K -unique_paths_to_endpoint] {
    if {[macstart $p]} { incr nskip; continue }
    incr np
    set k "[node [get_property $p startpoint]]\t[node [get_property $p endpoint]]"; set s [get_property $p slack]
    if {![dict exists $E $k] || $s < [dict get $E $k]} { dict set E $k $s }
  }
  set rss [lindex [regexp -inline {VmRSS:\s+(\d+)} [read [set fh [open /proc/self/status]]]] 1]; close $fh
  puts "EDGES chunk at $i: paths $np edges [dict size $E] rss_mb [expr {$rss / 1024}]"; flush stdout
}
puts "EDGES paths $np, macro-launched paths left to edges_mac.tcl: $nskip"
set o [open $P/edges[expr {[info exists ::env(TAG)] ? $::env(TAG) : {}}].tsv w]; dict for {k s} $E { puts $o "$k\t[format %.1f $s]" }; close $o
puts "EDGES DONE [dict size $E]"
exit
