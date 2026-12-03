# 2026-11-17: the frozen Scratchpad shell's OUTPUT ports, typical corner, real clock tree and parasitics: the earliest
# and the latest arrival at every output port, separately for launches from half-rate region registers (patch 0024)
# and from full-rate registers (and the hardened children). Why: write_timing_model records only the LATEST
# clock-to-output delay (OpenSTA MakeTimingModel.cc, min_max_ = max), so the chip-level hold check at a macro output
# uses the latest delay as the earliest one. This measures the real earliest delays. Read-only on the frozen database.
# Times are from the clock port (clock tree included), in ps. Writes outchar_tt.tsv:
#   port, class (hr | fr), latest arrival, earliest arrival, latest startpoint, earliest startpoint
set ORFS /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; set NL $ORFS/flow/platforms/asap7/lib/NLDM
set S /home/sam/Geetus2.0/Systole; set R $S/flow/_probe/scratchpad_export3/results/asap7/Scratchpad/base
source $ORFS/flow/platforms/asap7/liberty_suppressions.tcl
foreach v {SLVT LVT RVT} {
  foreach l {AO OA SIMPLE} { read_liberty $NL/asap7sc7p5t_${l}_${v}_TT_nldm_211120.lib.gz }
  read_liberty $NL/asap7sc7p5t_INVBUF_${v}_TT_nldm_220122.lib.gz
  read_liberty $NL/asap7sc7p5t_SEQ_${v}_TT_nldm_220123.lib
}
read_liberty $S/flow/_probe/accsub_real_v11/AccumulatorSubsystem_tt.lib
read_liberty $S/flow/_probe/scratchpad_export/mem_ext_tt.lib
read_db $R/6_final.odb
read_sdc $R/6_final.sdc
read_spef $R/6_final.spef
set_propagated_clock [all_clocks]
set_clock_latency -source 0 [all_clocks]
set_clock_uncertainty 0 [all_clocks]
set outs [all_outputs]
set_output_delay 0 -clock core_clock $outs
# the region's registers: the selection of flow/common/half_rate_region.sdc
set hr_insts {reader writer zero_writer zero_writer_pixel_repeater mvin_scale_pixel_repeater read_issue_q
              write_dispatch_q_q write_norm_q write_scale_q write_issue_q writer_req_q
              dma_read_pipe dma_read_pipe_1 dma_read_pipe_2 dma_read_pipe_3}
set hr_inline {reader_resp_ mvin_rep_out_ zero_writer_rep_out_ mvin_scale_acc_out_ acc_dma_out_ dma_read_top_}
set hr {}; set fr {}
foreach r [all_registers] {
  set n [get_full_name $r]; set parts [split $n /]; set k ""
  if {[llength $parts] > 1} {
    if {[lsearch -exact $hr_insts [lindex $parts 0]] >= 0} { set k [lindex $parts 0] }
  } else {
    foreach p $hr_inline { if {[string first $p $n] == 0} { set k $p; break } }
    if {$k eq ""} { foreach i $hr_insts { if {[string first "${i}." $n] == 0} { set k $i; break } } }
  }
  if {$k ne ""} { lappend hr $r } else { lappend fr $r }
}
puts "OUTCHAR registers: half rate [llength $hr], full rate (and children) [llength $fr]; outputs [llength $outs]"; flush stdout
set per [get_property [get_clocks core_clock] period]
set o [open [file dirname [info script]]/outchar_tt.tsv w]
foreach {cls regs} [list hr $hr fr $fr] {
  array unset A
  foreach mode {max min} {
    foreach p [find_timing_paths -from $regs -to $outs -path_delay $mode -slack_max 1e9 -group_path_count 10000000 -endpoint_path_count 1 -unique_paths_to_endpoint] {
      set e [get_full_name [get_property $p endpoint]]; set s [get_property $p slack]
      set a [expr {$mode eq "max" ? $per - $s : $s}]
      set A($e,$mode) [list $a [get_full_name [get_property $p startpoint]]]
    }
    puts "OUTCHAR $cls $mode done"; flush stdout
  }
  foreach k [array names A *,max] {
    set e [lindex [split $k ,] 0]
    set mn [expr {[info exists A($e,min)] ? $A($e,min) : {nan -}}]
    puts $o [format "%s\t%s\t%.1f\t%.1f\t%s\t%s" $e $cls [lindex $A($k) 0] [lindex $mn 0] [lindex $A($k) 1] [lindex $mn 1]]
  }
}
close $o
puts "OUTCHAR DONE"
exit
