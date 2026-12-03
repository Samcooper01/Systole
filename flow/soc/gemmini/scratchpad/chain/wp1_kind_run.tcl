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
set regs [all_registers]
kind "worst overall" [lindex [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 1] 0]
foreach b {0 2 3} { kind "sram $b write in" [lindex [find_timing_paths -to [get_pins -quiet "spad_mems_${b}.mem.mem_ext/phys/*"] -sort_by_slack -group_path_count 1] 0] }
kind "writer bytes_sent" [lindex [find_timing_paths -to [get_pins -quiet {writer/total_bytes_sent*/D}] -sort_by_slack -group_path_count 1] 0]
kind "write_norm_q" [lindex [find_timing_paths -to [get_pins -quiet {write_norm_q.ram_ext/Memory*/D}] -sort_by_slack -group_path_count 1] 0]
kind "writer_req_q" [lindex [find_timing_paths -to [get_pins -quiet {writer_req_writer_req_q.ram_ext/Memory*/D}] -sort_by_slack -group_path_count 1] 0]
kind "pixel rep storage" [lindex [find_timing_paths -to [get_pins -quiet {mvin_scale_pixel_repeater/req_bits_in*/D}] -sort_by_slack -group_path_count 1] 0]
# SRAM write-data pin locations (where each bank wants its data)
foreach b {0 1 2 3} {
  set i [$block findInst "spad_mems_${b}.mem.mem_ext/phys"]; set xs {}; set ys {}
  foreach it [$i getITerms] { if {[string match "wd_in*" [[$it getMTerm] getName]]} { lassign [$it getAvgXY] ok x y; if {$ok} { lappend xs [expr {$x/double($dbu)}]; lappend ys [expr {$y/double($dbu)}] } } }
  if {[llength $xs]} { puts [format "SRAM %d wd_in pins: %d at x %.0f-%.0f y %.0f-%.0f" $b [llength $xs] [tcl::mathfunc::min {*}$xs] [tcl::mathfunc::max {*}$xs] [tcl::mathfunc::min {*}$ys] [tcl::mathfunc::max {*}$ys]] }
}
exit
