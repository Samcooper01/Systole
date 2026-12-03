source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/liberty_suppressions.tcl
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_AO_SLVT_SS_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_INVBUF_SLVT_SS_nldm_220122.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_OA_SLVT_SS_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SEQ_SLVT_SS_nldm_220123.lib
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SIMPLE_SLVT_SS_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Systole/flow/_probe/accsub_fake_abs_v3/AccumulatorSubsystem_ss.lib
read_liberty /home/sam/eda/srams_systole/mem_ext/mem_ext.lib
read_liberty /home/sam/Geetus2.0/Systole/flow/_probe/accsub_fake_abs_v3/AccumulatorSubsystem_ss.lib
read_db /home/sam/Geetus2.0/Systole/flow/_probe/pin_loop/wp9/3_place.odb
read_sdc /home/sam/Geetus2.0/Systole/flow/_probe/pin_loop/wp9/3_place.sdc
source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/setRC.tcl
estimate_parasitics -placement
set VARIANT A
# What-if (2026-10-22): the DMA engines at half rate on the same clock (patch 0002/0003 pattern). Paths between
# DMA-region registers get 2 cycles. Counted after a timing-repair pass against -470 ps (1 GHz typical).
proc ps {s} { if {abs($s) < 1e-3} { return [format %.0f [expr {$s*1e12}]] } else { return [format %.0f $s] } }
set pats {reader* writer/* writer_req_q* write_dispatch_q* write_norm_q* write_scale_q* write_issue_q* \
          mvin_scale_pixel_repeater* zero_writer* mvin_rep_out* reader_resp* mvin_scale_acc_out* dma_read_pipe* \
          buffer* xbar* widget* read_issue_q*}
set hr {}
foreach c [all_registers] { set n [get_full_name $c]; foreach p $pats { if {[string match $p $n]} { lappend hr $c; break } } }
puts "WHATIF $VARIANT: [llength $hr] registers in the half-rate region"
if {$VARIANT eq "A"} {
  set_multicycle_path -setup 2 -from $hr -to $hr
  set_multicycle_path -hold 1 -from $hr -to $hr
} else {
  set_multicycle_path -setup 2 -from $hr
  set_multicycle_path -hold 1 -from $hr
}
set regs [all_registers]
repair_timing -setup -setup_margin 0 -max_utilization 70 -skip_pin_swap
estimate_parasitics -placement
array set cnt {}; array set worst {}; set n470 0; set n700 0
foreach q [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 300000 -endpoint_path_count 1 -slack_max -470] {
  incr n470; set s [get_property $q slack]; if {$s < -700} { incr n700 }
  set e [get_full_name [get_property $q endpoint]]; regsub -all {\[[0-9]+\]} $e {[*]} e; regsub {/[^/]*$} $e "" e; regsub -all {_[0-9]+(\$|_|$)} $e {_N\1} e
  set cnt($e) [expr {[info exists cnt($e)] ? $cnt($e)+1 : 1}]; if {![info exists worst($e)] || $s < $worst($e)} { set worst($e) $s }
}
puts "WHATIF $VARIANT after repair: endpoints beyond -470 ps (short of 1 GHz typical): $n470; beyond -700: $n700"
set l {}; foreach k [array names cnt] { lappend l [list $k $cnt($k)] }
foreach e [lrange [lsort -integer -decreasing -index 1 $l] 0 11] { set k [lindex $e 0]; puts [format "WHATIF %s %6d worst %6s  %s" $VARIANT $cnt($k) [ps $worst($k)] [string range $k 0 100]] }
exit
