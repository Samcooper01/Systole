source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/liberty_suppressions.tcl
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_AO_SLVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_INVBUF_SLVT_TT_nldm_220122.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_OA_SLVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SEQ_SLVT_TT_nldm_220123.lib
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SIMPLE_SLVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Systole/flow/_probe/accsub_real_0025/AccumulatorSubsystem_tt.lib
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_AO_LVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_INVBUF_LVT_TT_nldm_220122.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_OA_LVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SEQ_LVT_TT_nldm_220123.lib
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SIMPLE_LVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_AO_RVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_INVBUF_RVT_TT_nldm_220122.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_OA_RVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SEQ_RVT_TT_nldm_220123.lib
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SIMPLE_RVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/eda/srams_systole/mem_ext/mem_ext.lib
read_db /home/sam/Geetus2.0/Systole/flow/_probe/wp35e_s2/results/asap7/Scratchpad/base/6_final_vt.odb
read_sdc /home/sam/Geetus2.0/Systole/flow/_probe/wp35e_s2/results/asap7/Scratchpad/base/6_1_fill.sdc
source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/setRC.tcl
set_wire_rc -clock -layer M7
if {[llength [get_cells -quiet -hierarchical *clkbuf*]] + [llength [get_cells -quiet -hierarchical *cts*]] > 0} { set_propagated_clock [all_clocks] }
read_spef /home/sam/Geetus2.0/Systole/flow/_probe/wp35e_s2/results/asap7/Scratchpad/base/6_final.spef
create_clock -name core_clock -period 1000 [get_ports clock]; set_clock_uncertainty 25.0 [get_clocks core_clock]; set_clock_transition 15.0 [get_clocks core_clock]; if {[llength [get_cells -quiet -hierarchical *clkbuf*]] > 0} { set_propagated_clock [all_clocks] }
proc ps {s} { if {abs($s) < 1e-3} { return [format %.0f [expr {$s*1e12}]] } else { return [format %.0f $s] } }
set regs [all_registers]
# (path objects from one find_timing_paths call are freed by the next: read each result before searching again)
set ps_list [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 5 -endpoint_path_count 1]
if {[llength $ps_list] == 0} { puts "HRSTA_RESULT none (no register-to-register path found)"; exit }
set w [get_property [lindex $ps_list 0] slack]
set lines {}
foreach p $ps_list { lappend lines "HRSTA_PATH [ps [get_property $p slack]] [get_full_name [get_property $p startpoint]] -> [get_full_name [get_property $p endpoint]]" }
set n0 [llength [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 100000 -endpoint_path_count 1 -slack_max 0]]
puts "HRSTA_RESULT worst [ps $w] ps, endpoints with negative slack $n0"
foreach l $lines { puts $l }
set hold [find_timing_paths -from $regs -to $regs -path_delay min -sort_by_slack -group_path_count 1]
if {[llength $hold]} { puts "HRSTA_HOLD worst [ps [get_property [lindex $hold 0] slack]] ps" }
# every endpoint, macro pins included (2026-10-23: the worst hold was a register fed straight from a macro output)
set ha [find_timing_paths -path_delay min -sort_by_slack -group_path_count 1]
if {[llength $ha]} { set hw [get_property [lindex $ha 0] slack]; set hn [llength [find_timing_paths -path_delay min -sort_by_slack -group_path_count 100000 -endpoint_path_count 1 -slack_max 0]]; puts "HRSTA_ALL hold worst [ps $hw] ps over $hn endpoints" }
set sa [find_timing_paths -sort_by_slack -group_path_count 1]
if {[llength $sa]} { set sw [get_property [lindex $sa 0] slack]; set se [get_full_name [get_property [lindex $sa 0] endpoint]]; set sn [llength [find_timing_paths -sort_by_slack -group_path_count 100000 -endpoint_path_count 1 -slack_max 0]]; puts "HRSTA_ALL setup worst [ps $sw] ps over $sn endpoints (worst at $se)" }
exit
