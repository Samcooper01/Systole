source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/liberty_suppressions.tcl
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_AO_SLVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_INVBUF_SLVT_TT_nldm_220122.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_OA_SLVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SEQ_SLVT_TT_nldm_220123.lib
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SIMPLE_SLVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Systole/flow/_probe/accsub_fake_abs_v7/AccumulatorSubsystem_tt.lib
read_liberty /home/sam/eda/srams_systole/mem_ext/mem_ext.lib
read_db /home/sam/Geetus2.0/Systole/flow/_probe/wp21_s2/results/asap7/Scratchpad/base/4_cts_tthold.odb
read_sdc /home/sam/Geetus2.0/Systole/flow/_probe/wp21_s2/results/asap7/Scratchpad/base/4_cts.sdc
source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/setRC.tcl
set_wire_rc -clock -layer M7
if {[llength [get_cells -quiet -hierarchical *clkbuf*]] + [llength [get_cells -quiet -hierarchical *cts*]] > 0} { set_propagated_clock [all_clocks] }
estimate_parasitics -placement
create_clock -name core_clock -period 1000 [get_ports clock]; set_clock_uncertainty 25.0 [get_clocks core_clock]; set_clock_transition 15.0 [get_clocks core_clock]; if {[llength [get_cells -quiet -hierarchical *clkbuf*]] > 0} { set_propagated_clock [all_clocks] }
proc ps {s} { if {abs($s) < 1e-3} { return [format %.0f [expr {$s*1e12}]] } else { return [format %.0f $s] } }
report_checks -path_delay max -from [get_pins {spad_mems_1.q/full$_SDFFE_PP0N_/QN}] -to [get_pins {mvr_valid_1$_SDFF_PP0_/D}] -fields {fanout cap} -digits 0
report_checks -path_delay max -from [get_pins {spad_mems_1.q/full$_SDFFE_PP0N_/QN}] -to [get_pins spad_mems_1.mem.mem_ext/phys/we_in] -fields {fanout} -digits 0
foreach n {{spad_mems_1.q/full$_SDFFE_PP0N_} {mvr_valid_1$_SDFF_PP0_} {hr_phase_wd_sp1}} { set c [get_cells -quiet $n]; if {$c ne ""} { set i [sta::sta_to_db_inst $c]; puts "LOC $n [$i getLocation]" } }
set i [[ord::get_db_block] findInst spad_mems_1.mem.mem_ext/phys]; if {$i ne "NULL"} { puts "LOC bank1 sram [$i getLocation]" }
exit
