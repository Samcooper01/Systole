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
proc ps {s} { return [format %.1f [expr {$s*1e12}]] }
set block [ord::get_db_block]
set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
set regs [all_registers]
set paths [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 2 -endpoint_path_count 1]
set n 0
foreach p $paths {
  incr n
  puts "===== PATH $n slack [ps [get_property $p slack]] ps ====="
  set prev ""; set prevpin ""; set stage 0
  foreach pt [get_property $p points] {
    set pin [get_property $pt pin]; set arr [get_property $pt arrival]
    set nm [get_full_name $pin]
    set loc "?"
    set inst [$block findInst [regsub {/[^/]*$} $nm ""]]
    if {$inst != "NULL"} { set b [$inst getBBox]; set loc [format "%.0f,%.0f" [expr {([$b xMin]+[$b xMax])/2.0/$dbu}] [expr {([$b yMin]+[$b yMax])/2.0/$dbu}]] }
    set d 0.0; if {$prev != ""} { set d [expr {$arr-$prev}] }
    set dir [get_property $pin direction]
    set kind "net "; if {$dir == "output" || $dir == "internal"} { set kind "CELL" }
    set mc ""; if {$inst != "NULL"} { set mc [[$inst getMaster] getName] }
    if {$d*1e12 > 80 || $stage < 3} { puts [format "  %-4s %7.1f ps  %-22s %-28s @%s" $kind [expr {$d*1e12}] $mc [string range $nm end-50 end] $loc] }
    set prev $arr; incr stage
  }
  puts "  stages: $stage"
}
puts "DETAIL DONE"; exit
