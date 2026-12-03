source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/liberty_suppressions.tcl
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_AO_SLVT_SS_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_INVBUF_SLVT_SS_nldm_220122.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_OA_SLVT_SS_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SEQ_SLVT_SS_nldm_220123.lib
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SIMPLE_SLVT_SS_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Systole/flow/_probe/accsub_fake_abs_v3/AccumulatorSubsystem_ss.lib
read_liberty /home/sam/eda/srams_systole/mem_ext/mem_ext.lib
read_liberty /home/sam/Geetus2.0/Systole/flow/_probe/accsub_fake_abs_v3/AccumulatorSubsystem_ss.lib
read_db /home/sam/Geetus2.0/Systole/flow/_probe/pin_loop/wp6/3_place_repair_in.odb
read_sdc /home/sam/Geetus2.0/Systole/flow/_probe/pin_loop/wp6/3_place.sdc
source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/setRC.tcl
estimate_parasitics -placement
# Calibration (2026-10-22): how much of the placement-stage violation does timing repair recover?
# repair_timing on a copy of the placed database (ideal clock, placement parasitics), slow corner.
proc ps {s} { if {abs($s) < 1e-3} { return [format %.0f [expr {$s*1e12}]] } else { return [format %.0f $s] } }
set regs [all_registers]
proc census {tag} {
  global regs
  set n900 0; set n0 0
  foreach q [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 200000 -endpoint_path_count 1 -slack_max 0] {
    incr n0; if {[get_property $q slack] < -900} { incr n900 }
  }
  set w [lindex [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 1] 0]
  puts "CAL $tag worst [ps [get_property $w slack]] ps; endpoints < -900 ps: $n900; endpoints < 0: $n0; worst from [get_full_name [get_property $w startpoint]] to [get_full_name [get_property $w endpoint]]"
}
census before
puts "CAL repair start [clock format [clock seconds] -format %H:%M]"
repair_timing -setup -setup_margin 0 -max_utilization 70 -skip_pin_swap
puts "CAL repair end [clock format [clock seconds] -format %H:%M]"
estimate_parasitics -placement
census after
exit
