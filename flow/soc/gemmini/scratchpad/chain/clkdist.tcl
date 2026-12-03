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
set vals {}
foreach r [all_registers -edge_triggered] {
  set cp [get_pins -quiet -of_objects $r -filter "is_clock"]
  if {$cp eq ""} continue
  set a [get_property [lindex $cp 0] arrival_max_rise]
  if {$a ne "" && $a ne "INF"} { lappend vals $a }
}
set vals [lsort -real $vals]; set n [llength $vals]
puts [format "REGLAT n %d min %.0f p5 %.0f p50 %.0f p95 %.0f max %.0f" $n [lindex $vals 0] [lindex $vals [expr {$n/20}]] [lindex $vals [expr {$n/2}]] [lindex $vals [expr {$n*19/20}]] [lindex $vals end]]
foreach pn {acc_subsystem/clock spad_mems_0.mem.mem_ext/phys/clk spad_mems_3.mem.mem_ext/phys/clk} {
  set p [get_pins $pn]; puts [format "MACROLAT %s max %.0f min %.0f" $pn [get_property $p arrival_max_rise] [get_property $p arrival_min_rise]]
}
exit
