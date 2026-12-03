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
proc ps {s} { return [format %.0f [expr {abs($s) < 1e-3 ? $s * 1e12 : $s}]] }
foreach inst [get_cells -hierarchical *bank_*] {
  set n [get_full_name $inst]; if {![string match *mem_0_ext/bank_* $n]} continue
  set ck [get_pins -of_objects $inst -filter "name==clk"]
  set a [ps [get_property [lindex $ck 0] arrival_max_rise]]
  set pin_in [get_pins -of_objects $inst -filter "direction==input && name!=clk"]
  set pi [find_timing_paths -to $pin_in -sort_by_slack -group_path_count 1]
  set si [expr {[llength $pi] ? [ps [get_property [lindex $pi 0] slack]] : "none"}]
  set po [find_timing_paths -from $inst -sort_by_slack -group_path_count 1]
  set so [expr {[llength $po] ? [ps [get_property [lindex $po 0] slack]] : "none"}]
  set ho [find_timing_paths -from $inst -path_delay min -sort_by_slack -group_path_count 1]
  set hs [expr {[llength $ho] ? [ps [get_property [lindex $ho 0] slack]] : "none"}]
  puts "SRAM $n clk $a ps; setup slack into it $si; out of it $so; hold out of it $hs"
}
exit
