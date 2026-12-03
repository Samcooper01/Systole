source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/liberty_suppressions.tcl
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_AO_SLVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_INVBUF_SLVT_TT_nldm_220122.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_OA_SLVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SEQ_SLVT_TT_nldm_220123.lib
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SIMPLE_SLVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Systole/flow/_probe/accsub_fake_abs_v3/AccumulatorSubsystem_tt.lib
read_liberty /home/sam/eda/srams_systole/mem_ext/mem_ext.lib
read_db /home/sam/Geetus2.0/Systole/flow/_probe/wp16_s2phi/results/asap7/Scratchpad/base/4_cts.odb
read_sdc /home/sam/Geetus2.0/Systole/flow/_probe/wp16_s2phi/results/asap7/Scratchpad/base/4_cts.sdc
source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/setRC.tcl
if {[llength [get_cells -quiet -hierarchical *clkbuf*]] + [llength [get_cells -quiet -hierarchical *cts*]] > 0} { set_propagated_clock [all_clocks] }
estimate_parasitics -placement
create_clock -name core_clock -period 1000 [get_ports clock]; set_clock_uncertainty 25.0 [get_clocks core_clock]; set_clock_transition 15.0 [get_clocks core_clock]; if {[llength [get_cells -quiet -hierarchical *clkbuf*]] > 0} { set_propagated_clock [all_clocks] }
set block [ord::get_db_block]; set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
foreach pn {spad_mems_0.mem.mem_ext/phys/clk spad_mems_2.mem.mem_ext/phys/clk acc_subsystem/clock} { set p [get_pins $pn]; puts [format "LAT %s max %.0f min %.0f" $pn [get_property $p arrival_max_rise] [get_property $p arrival_min_rise]] }
foreach pat {spad_wr_data_0* spad_wr_data_2* acc_dma_out_ram_0_full_data* spad_mems_2.q/ram*} {
  set vals {}; set ys {}
  foreach r [get_cells -quiet $pat] { set cp [get_pins -quiet -of_objects $r -filter "is_clock"]; if {$cp ne ""} { lappend vals [get_property [lindex $cp 0] arrival_max_rise] }
    set i [sta::sta_to_db_inst $r]; lassign [$i getLocation] x y; lappend ys [expr {int($y/$dbu)}] }
  set vals [lsort -real $vals]; set ys [lsort -integer $ys]; set n [llength $vals]
  if {$n} { puts [format "REGS %-28s n %5d clk min %.0f p50 %.0f max %.0f   y p50 %d" $pat $n [lindex $vals 0] [lindex $vals [expr {$n/2}]] [lindex $vals end] [lindex $ys [expr {$n/2}]]] }
}
exit
