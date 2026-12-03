# 2026-11-16: fp4 exact clock-scheduling check, step 1: the register-to-register setup constraint graph. Typical corner,
# ideal clocks, no wires, every clock pin at 0. One edge per (launch node, capture node) with its worst setup slack s:
# a schedule L needs L_capture - L_launch >= -s. Nodes = registers and hardened macros (one clock each); chip ports are
# the fixed node PORT. Only edges with s <= SMAX are kept: dropping edges only removes constraints, so a negative loop in
# this graph proves no clock schedule exists. Writes plan/edges.tsv (launch, capture, slack).
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
read_db $::env(ODB)
if {[info exists ::env(PRE)]} { source $::env(PRE) }
read_sdc $::env(SDC)
set P $::env(PLAN); set SMAX $::env(SMAX); set K $::env(KPER)
proc node {pin} { if {[catch {set c [get_cells -of_objects $pin]}]} { return PORT }; return [get_full_name $c] }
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
set E [dict create]; set np 0
for {set i 0} {$i < [llength $ends]} {incr i $::env(CHUNK)} {
  set chunk [lrange $ends $i [expr {$i + $::env(CHUNK) - 1}]]
  foreach p [find_timing_paths -to $chunk -path_delay max -slack_max $SMAX -group_path_count 1000000 -endpoint_path_count $K -unique_paths_to_endpoint] {
    incr np
    set k "[node [get_property $p startpoint]]\t[node [get_property $p endpoint]]"; set s [get_property $p slack]
    if {![dict exists $E $k] || $s < [dict get $E $k]} { dict set E $k $s }
  }
  set rss [lindex [regexp -inline {VmRSS:\s+(\d+)} [read [set fh [open /proc/self/status]]]] 1]; close $fh
  puts "EDGES chunk at $i: paths $np edges [dict size $E] rss_mb [expr {$rss / 1024}]"; flush stdout
}
puts "EDGES paths $np"
set o [open $P/edges[expr {[info exists ::env(TAG)] ? $::env(TAG) : {}}].tsv w]; dict for {k s} $E { puts $o "$k\t[format %.1f $s]" }; close $o
puts "EDGES DONE [dict size $E]"
exit
