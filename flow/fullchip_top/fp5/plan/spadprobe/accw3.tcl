# 2026-11-17: read-only timing probe INSIDE the frozen Scratchpad (database, parasitics, propagated clock: the same
# session the timing model was written from). Question: which internal endpoints set the pin window of
# io_acc_write_0_valid (model: setup +543, hold +910, a 1453 ps window, longer than the 1000 ps period)?
# For each endpoint reached from the port: margin = what the model writer computes (relative to the clock PORT edge):
#   setup margin = data delay from the port - clock delay to the endpoint + check setup
#   hold  margin = clock delay to the endpoint - data delay from the port + check hold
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
# all endpoints from the port, setup and hold, with a flag: is the endpoint's WORST path one that passes through the
# accumulator macro's combinational write-ready output (the execute-write-beats-move-in arbitration)?
set thru [get_pins acc_subsystem/_acc_mems_0_io_write_ready]
foreach port $::env(PORTS) {
  foreach mm {max min} {
    set S [dict create]
    foreach p [find_timing_paths -from [get_ports $port] -through $thru -path_delay $mm -group_path_count 100000 -endpoint_path_count 1 -unique_paths_to_endpoint -slack_max 1e30] {
      dict set S [get_full_name [get_property $p endpoint]] [get_property $p slack]
    }
    set o [open ${port}_$mm.tsv w]; set n 0
    foreach p [find_timing_paths -from [get_ports $port] -path_delay $mm -group_path_count 100000 -endpoint_path_count 1 -unique_paths_to_endpoint -slack_max 1e30] {
      set ep [get_full_name [get_property $p endpoint]]; set sl [get_property $p slack]
      puts $o "$ep\t[format %.1f $sl]\t[expr {[dict exists $S $ep] ? [format %.1f [dict get $S $ep]] : {-}}]"; incr n
    }
    close $o; puts "$port $mm: $n endpoints, [dict size $S] reachable through the write-ready output"
  }
}
puts "PROBE DONE"
exit
