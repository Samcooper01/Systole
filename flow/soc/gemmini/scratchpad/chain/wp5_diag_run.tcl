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

proc gates {p} {
  global block dbu
  foreach pt [get_property $p points] {
    set pin [get_property $pt pin]; if {[get_property $pin direction] ne "output"} continue
    set c [get_cells -of_objects $pin]; set m [get_property $c ref_name]; if {[string match BUF* $m]} continue
    set i [$block findInst [get_full_name $c]]; set loc "?"
    if {$i ne "NULL"} { lassign [$i getLocation] x y; set loc [format "%.0f,%.0f" [expr {$x/double($dbu)}] [expr {$y/double($dbu)}]] }
    puts "     [get_full_name $pin] $m @$loc"
  }
}

set regs [all_registers]
proc one {lab p} { if {$p eq ""} { puts "NONE $lab"; return }; kind $lab $p; gates $p }
one macro_rt [lindex [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 1] 0]
one bytesRead_to_macro [lindex [find_timing_paths -from [get_pins -quiet {reader.beatPacker/bytesRead*/CLK}] -to [get_pins -quiet {acc_subsystem/n12*}] -sort_by_slack -group_path_count 1] 0]
one bytesRead_loop [lindex [find_timing_paths -to [get_pins -quiet {reader.beatPacker/bytesRead*/D}] -sort_by_slack -group_path_count 1] 0]
one buffer [lindex [find_timing_paths -to [get_pins -quiet {reader.beatPacker/buffer*/D}] -sort_by_slack -group_path_count 1] 0]
# OTHER families
array set cnt {}; array set worst {}
foreach q [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 200000 -endpoint_path_count 1 -slack_max -900] {
  set e [get_full_name [get_property $q endpoint]]; set s0 [get_full_name [get_property $q startpoint]]
  if {[string match "reader.beatPacker*" $s0] || [string match "reader.beatPacker*" $e]} continue
  regsub -all {\[[0-9]+\]} $e {[*]} ef; regsub {/[^/]*$} $ef "" ef; regsub -all {_[0-9]+(\$|_|$)} $ef {_N\1} ef
  regsub -all {\[[0-9]+\]} $s0 {[*]} sf; regsub {/[^/]*$} $sf "" sf
  set k "$ef  <-  $sf"; set cnt($k) [expr {[info exists cnt($k)] ? $cnt($k)+1 : 1}]
  set s [get_property $q slack]; if {![info exists worst($k)] || $s < $worst($k)} { set worst($k) $s }
}
set l {}; foreach k [array names cnt] { lappend l [list $k $cnt($k)] }
foreach e [lrange [lsort -integer -decreasing -index 1 $l] 0 11] { set k [lindex $e 0]; puts [format "OTHER %5d worst %6.0f  %s" $cnt($k) $worst($k) [string range $k 0 150]] }
exit
