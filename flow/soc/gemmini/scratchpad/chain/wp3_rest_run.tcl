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
proc ps {s} { if {abs($s) < 1e-3} { return [format %.0f [expr {$s*1e12}]] } else { return [format %.0f $s] } }
set regs [all_registers]
set known 0; set rest 0; set all 0
array set fam {}; array set worst {}; array set src {}
foreach q [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 200000 -endpoint_path_count 1 -slack_max -0.9e-9] {
  incr all
  set e [get_full_name [get_property $q endpoint]]
  if {[string match "reader.beatPacker*" $e] || [string match "spad_mems_*" $e] || [string match "read_issue_q*" $e]} { incr known; continue }
  incr rest
  regsub -all {\[[0-9]+\]} $e {[*]} ef; regsub {/[^/]*$} $ef "" ef
  set s [get_property $q slack]
  set fam($ef) [expr {[info exists fam($ef)] ? $fam($ef)+1 : 1}]
  if {![info exists worst($ef)] || $s < $worst($ef)} { set worst($ef) $s; set sp [get_full_name [get_property $q startpoint]]; regsub -all {\[[0-9]+\]} $sp {[*]} sp; set src($ef) $sp }
}
puts "TOTAL failing endpoints beyond -900 ps: $all  (three known groups: $known, everything else: $rest)"
set l {}; foreach k [array names fam] { lappend l [list $k $worst($k)] }
foreach e [lrange [lsort -real -increasing -index 1 $l] 0 24] {
  set k [lindex $e 0]
  puts [format "REST %5d endpoints  worst %6s ps  %-55s from %s" $fam($k) [ps $worst($k)] [string range $k 0 54] [string range $src($k) 0 70]]
}
exit
