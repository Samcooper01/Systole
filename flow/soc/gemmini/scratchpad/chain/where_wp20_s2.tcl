read_db /home/sam/Geetus2.0/Systole/flow/_probe/wp20_s2/results/asap7/Scratchpad/base/4_cts.odb
set b [ord::get_db_block]
proc loc {pat} { set xs {}; set ys {}; foreach i [$::b getInsts] { if {[string match $pat [$i getName]]} { lassign [$i getLocation] x y; lappend xs [expr {$x/1000.0}]; lappend ys [expr {$y/1000.0}] } }
  if {![llength $xs]} { return "none" }; set n [llength $xs]; return [format "n=%d x %.0f y %.0f" $n [expr {[tcl::mathop::+ {*}$xs]/$n}] [expr {[tcl::mathop::+ {*}$ys]/$n}]] }
set ::b $b
foreach p {write_dispatch_q_q/* write_norm_q/* spad_mems_0.q/* spad_mems_1.q/* spad_mems_2.q/* spad_mems_3.q/* hr_mvin_last_r* acc_subsystem} { puts "WHERE wp20_s2 $p: [loc $p]" }
exit
