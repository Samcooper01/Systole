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
set p [get_pins acc_subsystem/clock]
foreach prop {arrival_max_rise arrival_min_rise} { if {[catch {puts "PROP $prop [get_property $p $prop]"} e]} { puts "NOPROP $prop: $e" } }
set q [get_pins {mvin_scale_acc_out_ram_1_out_57_bits[1]$_DFFE_PP_/CLK}]
if {[catch {puts "PROP reg arrival_max_rise [get_property $q arrival_max_rise]"} e]} { puts "NOPROP reg: $e" }
exit
