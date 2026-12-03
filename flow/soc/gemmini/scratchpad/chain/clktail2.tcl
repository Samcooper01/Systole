source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/liberty_suppressions.tcl
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_AO_SLVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_INVBUF_SLVT_TT_nldm_220122.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_OA_SLVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SEQ_SLVT_TT_nldm_220123.lib
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SIMPLE_SLVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Systole/flow/_probe/accsub_fake_abs_v3/AccumulatorSubsystem_tt.lib
read_liberty /home/sam/eda/srams_systole/mem_ext/mem_ext.lib
read_db /home/sam/Geetus2.0/Systole/flow/_probe/wp15_s1phi/results/asap7/Scratchpad/base/4_cts.odb
read_sdc /home/sam/Geetus2.0/Systole/flow/_probe/wp15_s1phi/results/asap7/Scratchpad/base/4_cts.sdc
source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/setRC.tcl
if {[llength [get_cells -quiet -hierarchical *clkbuf*]] + [llength [get_cells -quiet -hierarchical *cts*]] > 0} { set_propagated_clock [all_clocks] }
estimate_parasitics -placement
create_clock -name core_clock -period 1000 [get_ports clock]; set_clock_uncertainty 25.0 [get_clocks core_clock]; set_clock_transition 15.0 [get_clocks core_clock]; if {[llength [get_cells -quiet -hierarchical *clkbuf*]] > 0} { set_propagated_clock [all_clocks] }
set block [ord::get_db_block]; set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
set recs {}
foreach r [all_registers -edge_triggered] {
  set cp [get_pins -quiet -of_objects $r -filter "is_clock"]; if {$cp eq ""} continue
  lappend recs [list [get_property [lindex $cp 0] arrival_max_rise] $r [lindex $cp 0]]
}
set recs [lsort -real -index 0 $recs]; set n [llength $recs]
set p50 [lindex $recs [expr {$n/2}] 0]; set p95 [lindex $recs [expr {$n*19/20}] 0]
puts [format "REGLAT n %d min %.0f p5 %.0f p50 %.0f p95 %.0f p99 %.0f max %.0f" $n [lindex $recs 0 0] [lindex $recs [expr {$n/20}] 0] $p50 $p95 [lindex $recs [expr {$n*99/100}] 0] [lindex $recs end 0]]
set thr [expr {$p50 + 200}]
set bins {}; set leaves {}; set k 0
foreach rec $recs {
  lassign $rec a r cp; if {$a < $thr} continue; incr k
  set inst [sta::sta_to_db_inst $r]
  if {$inst ne "NULL"} { lassign [$inst getLocation] x y; dict incr bins [format "x%03d-y%04d" [expr {int($x/$dbu/100)*100}] [expr {int($y/$dbu/100)*100}]] }
  set net [get_nets -of_objects $cp]; set drv [get_pins -quiet -of_objects $net -filter "direction==output"]
  if {$drv ne ""} { dict incr leaves [get_full_name [get_cells -of_objects [lindex $drv 0]]] }
}
puts "TAIL $k registers later than p50+200 ($thr ps), in [dict size $leaves] leaf nets"
set l {}; dict for {b v} $bins { lappend l [list $b $v] }; foreach x [lrange [lsort -integer -decreasing -index 1 $l] 0 9] { puts "TAILBIN $x" }
set l {}; dict for {b v} $leaves { lappend l [list $b $v] }
foreach x [lrange [lsort -integer -decreasing -index 1 $l] 0 4] {
  set b [$block findInst [lindex $x 0]]; set loc "?"; if {$b ne "NULL"} { lassign [$b getLocation] bx by; set loc [format "%.0f,%.0f" [expr {$bx/double($dbu)}] [expr {$by/double($dbu)}]] }
  puts "TAILLEAF [lindex $x 0] sinks [lindex $x 1] at $loc" }
foreach pn {acc_subsystem/clock spad_mems_0.mem.mem_ext/phys/clk spad_mems_2.mem.mem_ext/phys/clk} { set p [get_pins $pn]; puts [format "MACROLAT %s %.0f" $pn [get_property $p arrival_max_rise]] }
exit
