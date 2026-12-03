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
proc loc {nm} { global block dbu; set i [$block findInst $nm]; if {$i eq "NULL"} {return "?"}; lassign [$i getLocation] x y; return [format "%.0f,%.0f" [expr {$x/double($dbu)}] [expr {$y/double($dbu)}]] }
set regs [all_registers]
# 1. the old walls
foreach {lab pat} {writer_req_q writer_req_writer_req_q.ram_ext/Memory* write_norm_q write_norm_q.ram_ext/Memory* write_issue_q write_issue_q.ram_ext.Memory*} {
  set eps [get_pins -quiet "${pat}/D"]
  set p [lindex [find_timing_paths -to $eps -sort_by_slack -group_path_count 1] 0]
  if {$p ne ""} { puts "OLDWALL $lab [ps [get_property $p slack]]" }
}
foreach ep {acc_subsystem/bank_ios_1_0_read_req_valid acc_subsystem/n8} {
  set p [lindex [find_timing_paths -to [get_pins $ep] -sort_by_slack -group_path_count 1] 0]
  if {$p ne ""} { puts "OLDWALL $ep [ps [get_property $p slack]]" }
}
# 2. failing population: endpoint families among the 2000 worst endpoints, with worst slack per family
array set fam {}; array set worst {}; set nfail 0
foreach q [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 2000 -endpoint_path_count 1 -slack_max -0.9e-9] {
  incr nfail
  set e [get_full_name [get_property $q endpoint]]; regsub -all {\[[0-9]+\]} $e {[*]} e; regsub {/[^/]*$} $e "" e
  set fam($e) [expr {[info exists fam($e)]?$fam($e)+1:1}]
  set s [get_property $q slack]; if {![info exists worst($e)] || $s < $worst($e)} { set worst($e) $s }
}
puts "FAILING endpoints beyond -900 ps (capped at 2000): $nfail"
set l {}; foreach k [array names fam] { lappend l [list $k $fam($k)] }
foreach e [lrange [lsort -integer -decreasing -index 1 $l] 0 11] { puts [format "FAM %5d  worst %8s  %s" [lindex $e 1] [ps $worst([lindex $e 0])] [lindex $e 0]] }
# 3. the new worst path: gates and where they sit
set p [lindex [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 1] 0]
set cell 0.0; set net 0.0; set prev ""; set n 0
foreach pt [get_property $p points] { set pin [get_property $pt pin]; set arr [get_property $pt arrival]; incr n; if {$prev ne ""} { set d [expr {$arr-$prev}]; if {[get_property $pin direction] eq "output"} {set cell [expr {$cell+$d}]} else {set net [expr {$net+$d}]} }; set prev $arr }
puts "WORST [ps [get_property $p slack]] points=$n cell=[ps $cell] net=[ps $net]"
foreach pt [get_property $p points] {
  set pin [get_property $pt pin]; if {[get_property $pin direction] ne "output"} continue
  set c [get_cells -of_objects $pin]; set m [get_property $c ref_name]; if {[string match BUF* $m]} continue
  puts "  GATE [get_full_name $pin] $m @[loc [get_full_name $c]]"
}
# 4. where the pixel repeater and the reader sit
foreach pat {mvin_scale_pixel_repeater reader/ dma_read_pipe} {
  set ys {}; set xs {}
  foreach i [$block getInsts] { if {[string match "${pat}*" [$i getName]] && [[$i getMaster] isSequential]} { lassign [$i getLocation] x y; lappend xs [expr {$x/$dbu}]; lappend ys [expr {$y/$dbu}] } }
  set k [llength $ys]; if {!$k} continue; set ys [lsort -real $ys]; set xs [lsort -real $xs]
  puts [format "WHERE %-26s flops=%6d y p5/p50/p95 %4.0f/%4.0f/%4.0f x p5/p50/p95 %4.0f/%4.0f/%4.0f" $pat $k [lindex $ys [expr {$k/20}]] [lindex $ys [expr {$k/2}]] [lindex $ys [expr {$k*19/20}]] [lindex $xs [expr {$k/20}]] [lindex $xs [expr {$k/2}]] [lindex $xs [expr {$k*19/20}]]]
}
exit
