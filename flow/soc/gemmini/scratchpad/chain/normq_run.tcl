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
proc ps {s} { if {abs($s) < 1e-3} { return [format %.1f [expr {$s*1e12}]] } else { return [format %.1f $s] } }
set block [ord::get_db_block]; set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
proc yx {c} { global block dbu; set i [$block findInst [get_full_name $c]]; if {$i eq "NULL"} {return "?"}; lassign [$i getLocation] x y; return [format "%.0f,%.0f" [expr {$x/double($dbu)}] [expr {$y/double($dbu)}]] }
foreach pat {write_norm_q.ram_ext/Memory* write_issue_q.ram_ext.Memory*} {
  set eps [get_pins -hierarchical -quiet "${pat}/D"]
  if {[llength $eps] == 0} { set eps [get_pins -quiet "${pat}/D"] }
  set p [lindex [find_timing_paths -to $eps -sort_by_slack -group_path_count 1] 0]
  if {$p eq ""} { puts "NONE $pat"; continue }
  puts "== $pat worst [ps [get_property $p slack]] from [get_full_name [get_property $p startpoint]]"
  set prevy ""
  foreach pt [get_property $p points] {
    set pin [get_property $pt pin]
    if {[get_property $pin direction] ne "output"} continue
    set c [get_cells -of_objects $pin]; set m [get_property $c ref_name]
    if {[string match BUF* $m]} continue
    puts "   [get_full_name $pin] $m @[yx $c]"
  }
}
exit
