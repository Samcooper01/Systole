set ORFS /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; set NL $ORFS/flow/platforms/asap7/lib/NLDM
source $ORFS/flow/platforms/asap7/liberty_suppressions.tcl
foreach v {SLVT LVT RVT} {
  foreach l {AO OA SIMPLE} { read_liberty $NL/asap7sc7p5t_${l}_${v}_TT_nldm_211120.lib.gz }
  read_liberty $NL/asap7sc7p5t_INVBUF_${v}_TT_nldm_220122.lib.gz
  read_liberty $NL/asap7sc7p5t_SEQ_${v}_TT_nldm_220123.lib
}
set S /home/sam/Geetus2.0/Systole/flow/_probe
read_liberty $S/accsub_real_v11/AccumulatorSubsystem_tt.lib
read_liberty $S/scratchpad_export/mem_ext_tt.lib
set R $S/scratchpad_export2/results/asap7/Scratchpad/base
read_db $R/6_final.odb
read_sdc $R/6_final.sdc
read_spef $R/6_final.spef
set_propagated_clock [all_clocks]
set_clock_latency -source 0 [all_clocks]
# 2026-11-17 accw4: are the move-in dequeue flops and the io_dma_read_resp feedthrough structurally blocked from
# io_acc_write_0_valid when the three move-in queues toward the accumulator are EMPTY? Case analysis on the queue state
# flops (the engine removes an arc only where a constant is controlling, so a surviving path means a possible glitch).
# ASAP7 flops output QN = not(register value).
set port [get_ports io_acc_write_0_valid]
set Q {mvin_rep_out mvin_scale_acc_out zero_writer_rep_out}
foreach q $Q {
  set cs [get_cells -quiet "${q}_*ptr*"]; set mf [get_cells -quiet "${q}_maybe_full*"]
  puts "QUEUE $q: [llength $cs] pointer flops, [llength $mf] full flags"
  foreach c [concat $cs $mf] { set n [get_full_name $c]; if {![regexp {deq_ptr_[0-9]+\$} $n]} { puts "   $n  [get_property $c ref_name]  outs: [lmap p [get_pins -of_objects $c -filter {direction == output}] {get_full_name $p}]" } }
}
proc survivors {tag} {
  global port
  foreach mm {max min} {
    set n 0; set out {}
    foreach p [find_timing_paths -from $port -path_delay $mm -group_path_count 100000 -endpoint_path_count 1 -unique_paths_to_endpoint -slack_max 1e30] {
      set ep [get_full_name [get_property $p endpoint]]
      if {[string match acc_subsystem/* $ep]} { incr n } else { lappend out "$ep [format %.1f [get_property $p slack]]" }
    }
    puts "CASE $tag $mm: $n accumulator macro endpoints, [llength $out] other endpoints"
    foreach l [lrange $out 0 39] { puts "    $l" }
  }
}
survivors none
foreach ptr {0 1} {
  foreach q $Q {
    foreach c [get_cells "${q}_*ptr*"] { set_case_analysis [expr {1 - $ptr}] [get_pins -of_objects $c -filter {direction == output}] }
    foreach c [get_cells "${q}_maybe_full*"] { set_case_analysis 1 [get_pins -of_objects $c -filter {direction == output}] }
  }
  survivors "all three queues empty, pointers at $ptr"
}
puts "PROBE DONE"
