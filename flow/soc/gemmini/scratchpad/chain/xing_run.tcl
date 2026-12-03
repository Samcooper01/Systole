source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/liberty_suppressions.tcl
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_AO_SLVT_SS_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_INVBUF_SLVT_SS_nldm_220122.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_OA_SLVT_SS_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SEQ_SLVT_SS_nldm_220123.lib
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SIMPLE_SLVT_SS_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Systole/flow/_probe/accsub_fake_abs_v3/AccumulatorSubsystem_ss.lib
read_liberty /home/sam/eda/srams_systole/mem_ext/mem_ext.lib
read_liberty /home/sam/Geetus2.0/Systole/flow/_probe/accsub_fake_abs_v3/AccumulatorSubsystem_ss.lib
read_db /home/sam/Geetus2.0/Systole/flow/_probe/Scratchpad_fake/results/asap7/Scratchpad/base/3_place.odb
read_sdc /home/sam/Geetus2.0/Systole/flow/_probe/Scratchpad_fake/results/asap7/Scratchpad/base/3_place.sdc
source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/setRC.tcl
estimate_parasitics -placement
set block [ord::get_db_block]; set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
proc yof {c} { global block dbu; set i [$block findInst [get_full_name $c]]; if {$i eq "NULL"} {return -1}; lassign [$i getLocation] x y; return [expr {$y/double($dbu)}] }
set regs [all_registers]
set p [lindex [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 1] 0]
# named nets along the path (yosys keeps RTL names on some), and every top<->bottom crossing
set prevy ""; set prevpin ""
foreach pt [get_property $p points] {
  set pin [get_property $pt pin]; set c [get_cells -of_objects $pin]; set y [yof $c]
  set n [get_nets -of_objects $pin]; set nn [get_full_name $n]
  if {![regexp {^_[0-9]+_$} $nn] && ![regexp {^net[0-9]+$} $nn] && [get_property $pin direction] eq "output"} { puts "NAMED $nn  (driver [get_property $c ref_name] y=[format %.0f $y])" }
  if {$prevy ne "" && $y >= 0 && $prevy >= 0 && abs($y-$prevy) > 300} { puts [format "XING %.0f -> %.0f via net %s" $prevy $y $nn] }
  if {$y >= 0} { set prevy $y }
}
# the bottom gate _29041_: its input nets' drivers
foreach g {_29041_} {
  set c [get_cells $g]
  foreach ip [get_pins -of_objects $c -filter direction==input] {
    set n [get_nets -of_objects $ip]; set drv [get_pins -of_objects $n -filter direction==output]
    puts "IN $g/[get_property $ip lib_pin_name] net [get_full_name $n] driver [get_full_name $drv]"
  }
}
# area of candidate groups (um2)
foreach pat {writer_req_writer_req_q writer/ write_ dma_read_pipe} {
  set a 0.0; set k 0
  foreach i [$block getInsts] { if {[string match "${pat}*" [$i getName]]} { set m [$i getMaster]; if {![$m isBlock]} { set a [expr {$a+[$m getWidth]*[$m getHeight]}]; incr k } } }
  puts [format "AREA %-26s n=%6d  %.0f um2" $pat $k [expr {$a/($dbu*$dbu)}]]
}
exit
