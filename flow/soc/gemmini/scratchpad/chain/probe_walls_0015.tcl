source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/liberty_suppressions.tcl
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_AO_SLVT_SS_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_INVBUF_SLVT_SS_nldm_220122.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_OA_SLVT_SS_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SEQ_SLVT_SS_nldm_220123.lib
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SIMPLE_SLVT_SS_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Systole/flow/_probe/accsub_fake_abs/AccumulatorSubsystem_ss.lib
read_liberty /home/sam/eda/srams_systole/mem_ext/mem_ext.lib
read_db /home/sam/Geetus2.0/Systole/flow/_probe/Scratchpad_fake/results/asap7/Scratchpad/base/3_place.odb
read_sdc /home/sam/Geetus2.0/Systole/flow/_probe/Scratchpad_fake/results/asap7/Scratchpad/base/3_place.sdc
source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/setRC.tcl
estimate_parasitics -placement
set regs [all_registers]
proc ps {s} { if {abs($s) < 1e-3} { return [format %.1f [expr {$s*1e12}]] } else { return [format %.1f $s] } }
puts "=== worst 120 reg-to-reg, one per endpoint ==="
set paths [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 120 -endpoint_path_count 1]
foreach p $paths { puts "R2R [ps [get_property $p slack]] [get_full_name [get_property $p startpoint]] -> [get_full_name [get_property $p endpoint]]" }
puts "=== worst 300, startpoint histogram ==="
set paths [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 300 -endpoint_path_count 1]
array set h {}
foreach p $paths { set sp [get_full_name [get_property $p startpoint]]; set sp [regsub {\[[0-9]+\]$} $sp {}]; if {[info exists h($sp)]} { incr h($sp) } else { set h($sp) 1; set w($sp) [ps [get_property $p slack]] } }
foreach k [lsort -command {apply {{a b} {upvar h h; expr {$h($b) - $h($a)}}}} [array names h]] { puts "START $h($k) worst $w($k) $k" }
puts "=== worst path detail ==="
report_checks -from $regs -to $regs -path_delay max -fields {fanout capacitance slew} -digits 1 -group_path_count 1
puts "=== worst path from write_valid-side (macro write pins) ==="
report_checks -through [get_pins -hierarchical acc_subsystem/_acc_mems_0_io_write_valid] -path_delay max -fields {fanout slew} -digits 1 -group_path_count 1
puts "=== worst macro input to macro output arcs seen (resp_ready -> req_ready) ==="
report_checks -through [get_pins -hierarchical acc_subsystem/_acc_mems_0_io_read_resp_ready] -path_delay max -fields {fanout slew} -digits 1 -group_path_count 1
puts "PROBE WALLS DONE"
exit
