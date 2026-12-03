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
set regs [all_registers]
set fam {}
foreach q [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 5000 -endpoint_path_count 1 -slack_max 0] {
  set s [get_full_name [get_property $q startpoint]]; set e [get_full_name [get_property $q endpoint]]
  regsub -all {\[[0-9]+\]} $s {[*]} s; regsub {/[^/]*$} $s "" s; regsub -all {\[[0-9]+\]} $e {[*]} e; regsub {/[^/]*$} $e "" e
  set k "$s -> $e"; if {![dict exists $fam $k]} { dict set fam $k [list 0 0] }
  lassign [dict get $fam $k] c w; set sl [get_property $q slack]; dict set fam $k [list [expr {$c+1}] [expr {min($w,$sl)}]]
}
dict for {k v} $fam { puts [format "SFAM %3d worst %5.0f %s" [lindex $v 0] [lindex $v 1] $k] }
foreach pinpat {acc_subsystem/n223 write_dispatch_q_q/maybe_full*/D acc_subsystem/norm_unit_passthru_q_io_enq_valid acc_subsystem/acc_scale_unit_io_in_valid} {
  set p [lindex [find_timing_paths -to [get_pins -quiet $pinpat] -sort_by_slack -group_path_count 1] 0]; if {$p eq ""} continue
  set line "PATH [format %.0f [get_property $p slack]]:"
  foreach pt [get_property $p points] {
    set pin [get_property $pt pin]; if {[get_property $pin direction] ne "output"} continue
    set c [get_cells -of_objects $pin]; set m [get_property $c ref_name]; if {[string match BUF* $m] || [string match INV* $m]} continue
    set i [sta::sta_to_db_inst $c]; set loc ""; if {$i ne "NULL" && $i ne ""} { lassign [$i getLocation] x y; set loc [format "@%.0f,%.0f" [expr {$x/double($dbu)}] [expr {$y/double($dbu)}]] }
    append line " [get_full_name $c]$loc"
  }
  puts [string range $line 0 600]
}
exit
