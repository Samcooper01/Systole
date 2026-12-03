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
foreach pn {spad_mems_0.mem.mem_ext/phys/clk spad_mems_3.mem.mem_ext/phys/clk acc_subsystem/clock} { set p [get_pins $pn]; puts [format "LAT %s max %.0f min %.0f" $pn [get_property $p arrival_max_rise] [get_property $p arrival_min_rise]] }
foreach pat {spad_wr_data_0* spad_wr_data_3* spad_mems_3.q/ram* dma_read_pipe_3/ram*} {
  set vals {}
  foreach r [get_cells -quiet $pat] { set cp [get_pins -quiet -of_objects $r -filter "is_clock"]; if {$cp ne ""} { lappend vals [get_property [lindex $cp 0] arrival_min_rise] } }
  set vals [lsort -real $vals]; set n [llength $vals]
  if {$n} { puts [format "REGS %-22s n %5d min %.0f p50 %.0f max %.0f" $pat $n [lindex $vals 0] [lindex $vals [expr {$n/2}]] [lindex $vals end]] }
}
report_checks -path_delay min -to [get_pins spad_mems_3.mem.mem_ext/phys/wd_in*] -group_path_count 1 -digits 0 -format full_clock
exit
