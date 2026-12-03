# 2026-11-16: fp5 clock latency plan, step 2. Applies a candidate plan as ideal clock latencies on register and macro clock
# pins (relative to the rest of the glue at 0), then reports the worst setup and hold slack per launch -> capture class.
# Plan values (picoseconds) come from the environment: L_MESH (Mesh clock pin), L_MO, L_MI, L_SPAD (Scratchpad clock pin),
# L_SO, L_SI. A register in two groups takes the value of the later group in the order MO MI SO SI (reported).
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
# (2026-11-17) minimum-analysis macro libraries (flow/common/write_min_model.sh): earliest clock-to-output and feedthrough delays, for honest hold
if {[info exists ::env(TT_MINLIBS)]} { foreach l $::env(TT_MINLIBS) { read_liberty -min $l } }
read_db $::env(ODB)
read_sdc $::env(SDC)
set P $::env(PLAN)
set M system.tile_prci_domain.element_reset_domain_rockettile.gemmini.ex_controller.mesh.mesh.hw
set S system.tile_prci_domain.element_reset_domain_rockettile.gemmini.spad.hw
set lat [dict create]
foreach g {MO MI SO SI} {
  set v $::env(L_$g); set f [open $P/group_$g.txt]; set n 0
  while {[gets $f r] >= 0} { if {[dict exists $lat $r]} { incr ::dup }; dict set lat $r $v; incr n }; close $f
  puts "PLAN group $g = $v ps on $n registers"
}
if {[info exists ::dup]} { puts "PLAN registers in two groups: $::dup" }
proc clkpins {cell} { return [get_pins -of_objects [get_cells $cell] -filter "is_clock == 1"] }
set byv [dict create]
dict for {r v} $lat { dict lappend byv $v $r }
dict for {v rs} $byv {
  set pins {}; foreach r $rs { foreach p [get_pins -of_objects [get_cells $r] -filter "direction == input"] { if {[get_property $p is_register_clock]} { lappend pins $p } } }
  foreach c {core_clock proc_clock} { catch { set_clock_latency -clock $c $v $pins } }
}
foreach {cell v} [list $M $::env(L_MESH) $S $::env(L_SPAD)] {
  set cp {}; foreach p [get_pins $cell/*] { if {[get_property $p is_register_clock]} { lappend cp $p } }
  if {[llength $cp] == 0} { foreach p [get_pins $cell/*] { if {[string match -nocase "*clock*" [get_property $p name]] || [string match "*clk*" [get_property $p name]]} { lappend cp $p } } }
  set_clock_latency -clock core_clock $v $cp
  puts "PLAN macro [get_full_name [get_cells $cell]] clock pins [get_full_name $cp] = $v ps"
}
proc grp_of {pin} {
  global lat M S
  if {[catch {set c [get_full_name [get_cells -of_objects $pin]]}]} { return PORT }
  if {$c eq $M} { return MESH }; if {$c eq $S} { return SPAD }
  return [grp_name $c]
}
foreach g {MO MI SO SI} { set f [open $P/group_$g.txt]; while {[gets $f r] >= 0} { set ::gname($r) $g }; close $f }
proc grp_name {c} { if {[info exists ::gname($c)]} { return $::gname($c) }; return rest }
foreach mode {max min} {
  set paths [find_timing_paths -path_delay $mode -group_path_count 200000 -endpoint_path_count 1 -slack_max 0]
  set worst [dict create]; set cnt [dict create]
  foreach p $paths {
    set a [grp_of [get_property $p startpoint]]; set b [grp_of [get_property $p endpoint]]
    set k "$a -> $b"; set s [get_property $p slack]
    dict incr cnt $k
    if {![dict exists $worst $k] || $s < [dict get $worst $k]} { dict set worst $k $s }
  }
  puts "CLASS [expr {$mode eq "max" ? "setup" : "hold"}]: [llength $paths] failing endpoints"
  dict for {k n} $cnt { puts [format "CLASS   %-14s %7d failing  worst %9.1f ps" $k $n [dict get $worst $k]] }
}
puts "PLAN CHECK DONE"
exit
