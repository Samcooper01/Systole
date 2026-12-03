source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/liberty_suppressions.tcl
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_AO_SLVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_INVBUF_SLVT_TT_nldm_220122.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_OA_SLVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SEQ_SLVT_TT_nldm_220123.lib
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SIMPLE_SLVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Systole/flow/_probe/accsub_fake_abs_v3/AccumulatorSubsystem_tt.lib
read_liberty /home/sam/eda/srams_systole/mem_ext/mem_ext.lib
read_db /home/sam/Geetus2.0/Systole/flow/_probe/wp15_try/4_cts.odb
read_sdc /home/sam/Geetus2.0/Systole/flow/_probe/wp15_try/4_cts.sdc
source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/setRC.tcl
if {[llength [get_cells -quiet -hierarchical *clkbuf*]] + [llength [get_cells -quiet -hierarchical *cts*]] > 0} { set_propagated_clock [all_clocks] }
estimate_parasitics -placement
create_clock -name core_clock -period 1000 [get_ports clock]; set_clock_uncertainty 25.0 [get_clocks core_clock]; set_clock_transition 15.0 [get_clocks core_clock]; if {[llength [get_cells -quiet -hierarchical *clkbuf*]] > 0} { set_propagated_clock [all_clocks] }
set block [ord::get_db_block]; set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
set bins {}; set late 0; set tot 0; set lb {}
foreach r [all_registers -edge_triggered] {
  set cp [get_pins -quiet -of_objects $r -filter "is_clock"]; if {$cp eq ""} continue
  set a [get_property [lindex $cp 0] arrival_max_rise]; incr tot
  if {$a > 2000} {
    incr late
    set i [$block findInst [get_full_name $r]]
    if {$i ne "NULL"} { lassign [$i getLocation] x y; dict incr bins "[expr {int($x/$dbu/150)*150}],[expr {int($y/$dbu/150)*150}]" }
    # the leaf buffer driving it
    set drv [get_pins -quiet -of_objects [get_nets -of_objects [lindex $cp 0]] -filter "direction==output"]
    if {$drv ne ""} { dict incr lb [lindex [split [get_full_name [lindex $drv 0]] /] 0] }
  }
}
puts "LATE $late of $tot registers have clock arrival > 2000 ps"
foreach {k v} [lsort -stride 2 -index 1 -integer -decreasing $bins] { puts "LATEBIN $k : $v" }
set l {}; dict for {k v} $lb { lappend l [list $k $v] }
puts "LATE leaf drivers: [llength $l]"; foreach x [lrange [lsort -integer -decreasing -index 1 $l] 0 5] { puts "LATELEAF $x" }
exit
