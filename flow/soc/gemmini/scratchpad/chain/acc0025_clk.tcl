source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/liberty_suppressions.tcl
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_AO_SLVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_INVBUF_SLVT_TT_nldm_220122.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_OA_SLVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SEQ_SLVT_TT_nldm_220123.lib
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SIMPLE_SLVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/eda/srams_systole/mem_0_bank_ext/mem_0_bank_ext.lib
read_db /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_0025/results/asap7/AccumulatorSubsystem/base/4_cts.odb
read_sdc /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_0025/results/asap7/AccumulatorSubsystem/base/4_cts.sdc
source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/setRC.tcl
if {[llength [get_cells -quiet -hierarchical *clkbuf*]] + [llength [get_cells -quiet -hierarchical *cts*]] > 0} { set_propagated_clock [all_clocks] }
estimate_parasitics -placement
create_clock -name core_clock -period 1000 [get_ports clock]; set_clock_uncertainty 25.0 [get_clocks core_clock]; set_clock_transition 15.0 [get_clocks core_clock]; if {[llength [get_cells -quiet -hierarchical *clkbuf*]] > 0} { set_propagated_clock [all_clocks] }
set sr {}
foreach p [get_pins -hierarchical */clk -quiet] { if {[string match *mem_0_ext* [get_full_name $p]]} { set a [get_property $p arrival_max_rise]; if {$a ne ""} { lappend sr [format %.0f $a] } } }
set sr [lsort -real $sr]; puts "CLK SRAM clk pins: [llength $sr], min [lindex $sr 0] max [lindex $sr end]"
set rv {}; set n 0
foreach r [all_registers -edge_triggered] { incr n; if {$n % 25} continue; set cp [get_pins -quiet -of_objects $r -filter "is_clock"]; if {$cp eq ""} continue; set a [get_property [lindex $cp 0] arrival_max_rise]; if {$a ne ""} { lappend rv $a } }
set rv [lsort -real $rv]; set k [llength $rv]
puts [format "CLK registers (1 in 25): %d, min %.0f p10 %.0f median %.0f p90 %.0f max %.0f" $k [lindex $rv 0] [lindex $rv [expr {$k/10}]] [lindex $rv [expr {$k/2}]] [lindex $rv [expr {$k*9/10}]] [lindex $rv end]]
set r [get_cells {acc_mems_0/pipelined_writes_0_valid$_SDFF_PP0_}]; puts "CLK pw0_valid clock arrival [format %.0f [get_property [lindex [get_pins -of_objects $r -filter is_clock] 0] arrival_max_rise]]"
exit
