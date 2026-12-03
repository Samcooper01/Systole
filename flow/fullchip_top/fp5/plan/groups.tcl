# 2026-11-16: fp5 clock latency plan, step 1. Typical corner, ideal clocks, no wires, every glue register at the same clock
# arrival (the reference, 0). Finds the register groups at the two big macros and the timing window of each group:
#   MO = registers capturing a Mesh output (through logic), MI = registers launching into a Mesh input,
#   SO = registers capturing a Scratchpad output,            SI = registers launching into a Scratchpad input.
# For a capture group: setup needs its latency >= -setup_slack, hold needs it <= hold_slack.
# For a launch group:  setup needs its latency <= setup_slack,  hold needs it >= -hold_slack.
# Hold is repairable with data-path delay; setup is not, so setup sets the latencies. Writes plan/group_<G>.txt.
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
# (2026-11-17) minimum-analysis macro libraries (flow/common/write_min_model.sh): earliest clock-to-output and feedthrough delays, for honest hold
if {[info exists ::env(TT_MINLIBS)]} { foreach l $::env(TT_MINLIBS) { read_liberty -min $l } }
read_db $::env(ODB)
read_sdc $::env(SDC)
set P $::env(PLAN)
set M system.tile_prci_domain.element_reset_domain_rockettile.gemmini.ex_controller.mesh.mesh.hw
set S system.tile_prci_domain.element_reset_domain_rockettile.gemmini.spad.hw
# a register = an instance whose ASAP7 master is a flip-flop or latch (DFF*, SDF*, ASYNC_DFF*, DHL*, DLL*); ports and macros drop out
proc regs_of {pins} { set out {}; foreach p $pins { if {[catch {set c [get_cells -of_objects $p]}]} { continue }; if {[regexp {^(DFF|SDF|ASYNC_DFF|DHL|DLL)} [get_property $c ref_name]]} { lappend out [get_full_name $c] } }; return [lsort -unique $out] }
# OpenSTA's get_fanin crashes in this build (findFaninPins, signal 11), so walk backward by hand: from each pin to its net's
# driver; a register driver is a launch register; a combinational driver is expanded through all its input pins; chip
# ports, tie cells and macro outputs end the walk.
proc fanin_regs {pins} {
  set seen [dict create]; set regs [dict create]; set stack $pins
  while {[llength $stack]} {
    set p [lindex $stack end]; set stack [lrange $stack 0 end-1]
    set n [get_nets -quiet -of_objects $p]; if {$n eq ""} { continue }
    foreach d [get_pins -quiet -of_objects $n -filter "direction == output"] {
      set c [get_cells -of_objects $d]; set cn [get_full_name $c]
      if {[dict exists $seen $cn]} { continue }; dict set seen $cn 1
      set r [get_property $c ref_name]
      if {[regexp {^(DFF|SDF|ASYNC_DFF|DHL|DLL)} $r]} { dict set regs $cn 1; continue }
      if {[regexp {_ASAP7_} $r] && ![regexp {^TIE} $r]} { foreach ip [get_pins -of_objects $c -filter "direction == input"] { lappend stack $ip } }
    }
  }
  return [lsort [dict keys $regs]]
}
proc grp {tag macro} {
  global P
  set opins [get_pins $macro/* -filter "direction == output"]
  set ipins [get_pins $macro/* -filter "direction == input"]
  set cap [regs_of [get_fanout -from $opins -endpoints_only -flat]]
  set lau [fanin_regs $ipins]
  foreach {g lst} [list ${tag}O $cap ${tag}I $lau] {
    set f [open $P/group_$g.txt w]; foreach n $lst { puts $f $n }; close $f
    puts [format "GROUP %-3s %7d registers" $g [llength $lst]]
  }
  set both [llength [struct_inter $cap $lau]]
  puts [format "GROUP %sO and %sI overlap: %d registers" $tag $tag $both]
}
proc struct_inter {a b} { set h [dict create]; foreach x $a { dict set h $x 1 }; set n {}; foreach x $b { if {[dict exists $h $x]} { lappend n $x } }; return $n }
proc w {tag args} {
  set p [find_timing_paths {*}$args -group_path_count 1 -endpoint_path_count 1]
  if {[llength $p] == 0} { puts [format "WINDOW %-28s none" $tag]; return }
  set p [lindex $p 0]
  puts [format "WINDOW %-28s %9.1f ps  %s -> %s" $tag [get_property $p slack] [get_full_name [get_property $p startpoint]] [get_full_name [get_property $p endpoint]]]
}
grp M $M
grp S $S
w "MO setup (L >= -s)" -from [get_cells $M] -path_delay max
w "MO hold  (L <= h)"  -from [get_cells $M] -path_delay min
w "MI setup (L <= s)"  -to [get_cells $M] -path_delay max
w "MI hold  (L >= -h)" -to [get_cells $M] -path_delay min
w "SO setup (L >= -s)" -from [get_cells $S] -path_delay max
w "SO hold  (L <= h)"  -from [get_cells $S] -path_delay min
w "SI setup (L <= s)"  -to [get_cells $S] -path_delay max
w "SI hold  (L >= -h)" -to [get_cells $S] -path_delay min
puts "GROUPS DONE"
exit
