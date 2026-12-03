# 2026-11-16: fp3 feasibility of the clock plan: iterative slack balancing (clock skew scheduling), setup only, typical
# corner, ideal clocks, no wires. Each "node" (a register, or the Mesh or the Scratchpad as a whole: one clock pin each)
# gets its own ideal clock latency L. Per round: node window = [worst setup slack at its data inputs, worst setup slack at
# its outputs]; moving L by d adds d to the first and takes d from the second, so d = DAMP * (out - in) / 2 balances it.
# Nodes join when they sit on a failing path. If the worst slack reaches 0, a latency plan exists (then cluster it into a
# few clock groups); if it stalls below 0, a register loop needs more than its cycles and no clock tree can fix it.
# Run 2 (4:00 PM): every hardened macro is a node too (run 1 held the 22 others at 0 and stalled at -931.5 ps on paths into
# LoopConv, DCache and FPU); DAMP from the environment.
# Writes plan/skew_rounds.log lines (stdout) and plan/skew_lat.tsv. Hold is ignored here (repairable with data delay).
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
read_db $::env(ODB)
read_sdc $::env(SDC)
set P $::env(PLAN); set ROUNDS [expr {[info exists ::env(ROUNDS)] ? $::env(ROUNDS) : 40}]; set DAMP [expr {[info exists ::env(DAMP)] ? $::env(DAMP) : 0.6}]
set MACS [list system.tile_prci_domain.element_reset_domain_rockettile.gemmini.ex_controller.mesh.mesh.hw system.tile_prci_domain.element_reset_domain_rockettile.gemmini.spad.hw]
proc is_reg {c} { return [regexp {^(DFF|SDF|ASYNC_DFF|DHL|DLL)} [get_property $c ref_name]] }
set L [dict create]; set PINS [dict create]
proc add_node {cn} {
  global L PINS MACS
  if {[dict exists $L $cn]} { return 0 }
  set c [get_cells $cn]
  set din {}; set qout {}; set ck {}
  foreach p [get_pins -of_objects $c] {
    if {[get_property $p is_register_clock]} { lappend ck $p; continue }
    if {[get_property $p direction] eq "output"} { lappend qout $p } else { lappend din $p }
  }
  if {[llength $ck] == 0} { return 0 }
  dict set PINS $cn [list $din $qout $ck]; dict set L $cn 0.0; return 1
}
proc worst {pins prop} { set w 1e9; foreach p $pins { set s [get_property $p $prop]; if {$s ne "" && $s < $w} { set w $s } }; return $w }
proc grow {} {
  set added 0; set ::WS 0.0; set ::NF 0
  foreach p [find_timing_paths -path_delay max -group_path_count 200000 -endpoint_path_count 1 -slack_max 0] {
    incr ::NF; set sl [get_property $p slack]; if {$sl < $::WS} { set ::WS $sl }
    foreach pin [list [get_property $p startpoint] [get_property $p endpoint]] {
      if {[catch {set c [get_cells -of_objects $pin]}]} { continue }
      set cn [get_full_name $c]
      # any register or hardened macro (add_node keeps only cells with a register clock pin; each macro gets its own clock tap)
      incr added [add_node $cn]
    }
  }
  return $added
}
foreach m $MACS { add_node $m }
for {set r 1} {$r <= $ROUNDS} {incr r} {
  set added [grow]
  set ws $::WS
  # read every window first, then apply all moves: a latency change between reads would force a full retime per node
  set moves 0; set maxd 0; set plan {}
  dict for {cn v} $L {
    lassign [dict get $PINS $cn] din qout ck
    set in [worst $din slack_max]; set out [worst $qout slack_max]
    if {$in >= 1e9 && $out >= 1e9} { continue }
    if {$in >= 1e9} { set in [expr {$out + 400}] }; if {$out >= 1e9} { set out [expr {$in + 400}] }
    set d [expr {$::DAMP * ($out - $in) / 2.0}]
    if {abs($d) < 2.0} { continue }
    lappend plan $cn [expr {$v + $d}]; incr moves; if {abs($d) > $maxd} { set maxd [expr {abs($d)}] }
  }
  foreach {cn nv} $plan { dict set L $cn $nv; set_clock_latency $nv [lindex [dict get $PINS $cn] 2] }
  puts [format "ROUND %2d nodes %6d (+%d) failing %6d worst %9.1f ps  moved %6d  max move %7.1f" $r [dict size $L] $added $::NF $ws $moves $maxd]; flush stdout
}
set o [open $P/skew_lat[expr {[info exists ::env(TAG)] ? $::env(TAG) : {}}].tsv w]; puts $o "node\tlatency_ps"; dict for {cn v} $L { puts $o "$cn\t[format %.1f $v]" }; close $o
set fp [find_timing_paths -path_delay max -group_path_count 200000 -endpoint_path_count 1 -slack_max 0]
set w 0.0; foreach p $fp { set sl [get_property $p slack]; if {$sl < $w} { set w $sl } }; puts "FINAL worst [format %.1f $w] failing endpoints [llength $fp]"
report_checks -path_delay max -group_path_count 3 -format end
puts "SKEW DONE"
exit
