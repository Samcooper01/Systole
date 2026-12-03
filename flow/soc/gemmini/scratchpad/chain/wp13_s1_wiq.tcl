source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/liberty_suppressions.tcl
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_AO_SLVT_SS_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_INVBUF_SLVT_SS_nldm_220122.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_OA_SLVT_SS_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SEQ_SLVT_SS_nldm_220123.lib
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SIMPLE_SLVT_SS_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Systole/flow/_probe/accsub_fake_abs_v3/AccumulatorSubsystem_ss.lib
read_liberty /home/sam/eda/srams_systole/mem_ext/mem_ext.lib
read_liberty /home/sam/Geetus2.0/Systole/flow/_probe/accsub_fake_abs_v3/AccumulatorSubsystem_ss.lib
read_db /home/sam/Geetus2.0/Systole/flow/_probe/wp13_s1phi/results/asap7/Scratchpad/base/3_place.odb
read_sdc /home/sam/Geetus2.0/Systole/flow/_probe/wp13_s1phi/results/asap7/Scratchpad/base/3_place.sdc
source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/setRC.tcl
estimate_parasitics -placement
set block [ord::get_db_block]; set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
set p [lindex [find_timing_paths -from [get_pins write_issue_q/wrap_1*/CLK] -to [get_pins -quiet writer_req_q/ram_*_data*/D] -sort_by_slack -group_path_count 1] 0]
puts "SLACK [get_property $p slack]"
foreach pt [get_property $p points] {
  set pin [get_property $pt pin]; if {[get_property $pin direction] ne "output"} continue
  set c [get_cells -of_objects $pin]; set i [$block findInst [get_full_name $c]]; set loc "?"
  if {$i ne "NULL"} { lassign [$i getLocation] x y; set loc [format "%.0f,%.0f" [expr {$x/double($dbu)}] [expr {$y/double($dbu)}]] }
  puts [format "PT %7.0f %-55s %-24s @%s" [expr {[get_property $pt arrival]*1e12}] [get_full_name $pin] [get_property $c ref_name] $loc]
}
exit
