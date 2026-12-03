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
array set cnt {}; array set worst {}; array set ex {}
set n 0
foreach q [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 200000 -endpoint_path_count 1 -slack_max -900] {
  incr n
  set e [get_full_name [get_property $q endpoint]]; set s0 [get_full_name [get_property $q startpoint]]; set s [get_property $q slack]
  if {[string match "reader.beatPacker*" $s0] || [string match "reader.beatPacker*" $e]} { set k "1 reader beat-packer loop (start or end in reader.beatPacker)"
  } elseif {[string match "spad_mems_*" $e]} { set k "2 SRAM write data (end at an SRAM pin)"
  } elseif {[string match "read_issue_q*" $e] || [string match "read_issue_q*" $s0]} { set k "3 zero-writer to read_issue_q distance"
  } else { set k "4 OTHER" }
  set cnt($k) [expr {[info exists cnt($k)] ? $cnt($k)+1 : 1}]
  if {![info exists worst($k)] || $s < $worst($k)} { set worst($k) $s; set ex($k) "$s0 -> $e" }
}
puts "FAILING beyond -900 ps (gate): $n endpoints"
foreach k [lsort [array names cnt]] { puts [format "CAUSE %-62s %6d endpoints  worst %6s ps" $k $cnt($k) [ps $worst($k)]]; puts "      e.g. [string range $ex($k) 0 160]" }
exit
