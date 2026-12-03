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
proc ps0 {s} { if {abs($s) < 1e-3} { return [format %.0f [expr {$s*1e12}]] } else { return [format %.0f $s] } }
set block [ord::get_db_block]; set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
proc xy {c} { global block dbu; set i [$block findInst [get_full_name $c]]; if {$i eq "NULL"} {return {}}; lassign [$i getLocation] x y; return [list [expr {$x/double($dbu)}] [expr {$y/double($dbu)}]] }
proc kind {label p} {
  set real 0; set nbuf 0; set cbuf 0.0; set creal 0.0; set net 0.0; set prev ""; set wire 0.0; set pxy {}
  set xs {}; set ys {}
  foreach pt [get_property $p points] {
    set pin [get_property $pt pin]; set arr [get_property $pt arrival]; set c [get_cells -of_objects $pin]; set m [get_property $c ref_name]
    set d 0.0; if {$prev ne ""} { set d [expr {$arr-$prev}] }; set prev $arr
    if {[get_property $pin direction] eq "output"} {
      if {[string match BUF* $m]} { incr nbuf; set cbuf [expr {$cbuf+$d}] } else { incr real; set creal [expr {$creal+$d}] }
      set q [xy $c]
      if {[llength $q]} { lappend xs [lindex $q 0]; lappend ys [lindex $q 1]; if {[llength $pxy]} { set wire [expr {$wire+abs([lindex $q 0]-[lindex $pxy 0])+abs([lindex $q 1]-[lindex $pxy 1])}] }; set pxy $q }
    } else { set net [expr {$net+$d}] }
  }
  set bb "?"; if {[llength $xs]} { set bb [format "x %.0f-%.0f y %.0f-%.0f" [tcl::mathfunc::min {*}$xs] [tcl::mathfunc::max {*}$xs] [tcl::mathfunc::min {*}$ys] [tcl::mathfunc::max {*}$ys]] }
  puts [format "%-20s slack %6s | logic gates %3d = %5s ps | buffers %3d = %5s ps | net %5s ps | travel %5.0f um | %s" $label [ps [get_property $p slack]] $real [ps $creal] $nbuf [ps $cbuf] [ps $net] $wire $bb]
  puts "      [get_full_name [get_property $p startpoint]] -> [get_full_name [get_property $p endpoint]]"
}
proc ps {s} { if {abs($s) < 1e-3} { return [format %.1f [expr {$s*1e12}]] } else { return [format %.1f $s] } }
set regs [all_registers]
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
set regs [all_registers]
kind "worst overall" [lindex [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 1] 0]
foreach b {0 1 2 3} { set p [lindex [find_timing_paths -to [get_pins -quiet "spad_mems_${b}.mem.mem_ext/phys/*"] -sort_by_slack -group_path_count 1] 0]; if {$p ne ""} { kind "sram $b write in" $p } }
kind "writer bytes_sent" [lindex [find_timing_paths -to [get_pins -quiet {writer/total_bytes_sent*/D}] -sort_by_slack -group_path_count 1] 0]
kind "write_norm_q" [lindex [find_timing_paths -to [get_pins -quiet {write_norm_q.ram_ext/Memory*/D}] -sort_by_slack -group_path_count 1] 0]
kind "writer_req_q" [lindex [find_timing_paths -to [get_pins -quiet {writer_req_writer_req_q.ram_ext/Memory*/D}] -sort_by_slack -group_path_count 1] 0]
kind "pixel rep storage" [lindex [find_timing_paths -to [get_pins -quiet {mvin_scale_pixel_repeater/req_bits_in*/D}] -sort_by_slack -group_path_count 1] 0]
foreach pat {buffer_1 buffer_ reader. zero_writer} {
  set ys {}; set xs {}
  foreach i [$block getInsts] { if {[string match "${pat}*" [$i getName]] && [[$i getMaster] isSequential]} { lassign [$i getLocation] x y; lappend xs [expr {$x/$dbu}]; lappend ys [expr {$y/$dbu}] } }
  set k [llength $ys]; if {!$k} { puts "WHERE $pat none"; continue }; set ys [lsort -real $ys]; set xs [lsort -real $xs]
  puts [format "WHERE %-12s flops=%6d y p5/p50/p95 %4.0f/%4.0f/%4.0f x p5/p50/p95 %4.0f/%4.0f/%4.0f" $pat $k [lindex $ys [expr {$k/20}]] [lindex $ys [expr {$k/2}]] [lindex $ys [expr {$k*19/20}]] [lindex $xs [expr {$k/20}]] [lindex $xs [expr {$k/2}]] [lindex $xs [expr {$k*19/20}]]]
}
exit
