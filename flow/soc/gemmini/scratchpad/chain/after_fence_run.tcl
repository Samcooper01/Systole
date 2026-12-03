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
# 1. old paths
foreach ep {acc_subsystem/bank_ios_1_0_read_req_valid acc_subsystem/n8} {
  set p [lindex [find_timing_paths -to [get_pins $ep] -sort_by_slack -group_path_count 1] 0]
  if {$p ne ""} { puts "OLD to $ep : slack [ps [get_property $p slack]] from [get_full_name [get_property $p startpoint]]" }
}
# 2. worst path split + what the source flop is
set regs [all_registers]
set p [lindex [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 1] 0]
set cell 0.0; set net 0.0; set prev ""; set n 0; set maxfo 0; set maxfonet ""
foreach pt [get_property $p points] {
  set pin [get_property $pt pin]; set arr [get_property $pt arrival]; incr n
  if {$prev ne ""} { set d [expr {$arr-$prev}]; if {[get_property $pin direction] eq "output"} {set cell [expr {$cell+$d}]} else {set net [expr {$net+$d}]} }
  set prev $arr
}
puts "WORST slack [ps [get_property $p slack]] points=$n cell=[ps $cell] net=[ps $net]"
set src [get_cells -of_objects [get_property $p startpoint]]
puts "SRC [get_full_name $src] master [get_property $src ref_name] @[loc [get_full_name $src]]"
set qn [get_nets -of_objects [get_pins -of_objects $src -filter "direction==output"]]
foreach q $qn { puts "SRC net [get_full_name $q] fanout [llength [get_pins -of_objects $q -filter direction==input]]" }
# the path's real logic gates (non-buffer)
foreach pt [get_property $p points] {
  set pin [get_property $pt pin]; set c [get_cells -of_objects $pin]
  set m [get_property $c ref_name]
  if {[get_property $pin direction] eq "output" && ![string match BUF* $m] && ![string match "*INV*" $m]} { puts "  GATE [get_full_name $c] $m @[loc [get_full_name $c]]" }
}
# 3. scatter of the writer request queue storage
set xs {}; set ys {}; set k 0
foreach i [$block getInsts] { if {[string match "writer_req_writer_req_q.ram_ext/Memory*" [$i getName]]} { lassign [$i getLocation] x y; lappend xs [expr {$x/$dbu}]; lappend ys [expr {$y/$dbu}]; incr k } }
if {$k} { puts "WRQ storage flops=$k x [tcl::mathfunc::min {*}$xs]-[tcl::mathfunc::max {*}$xs] y [tcl::mathfunc::min {*}$ys]-[tcl::mathfunc::max {*}$ys]" }
# 4. failing endpoint families (top 400 endpoints)
array set fam {}
foreach q [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 400 -endpoint_path_count 1] {
  set e [get_full_name [get_property $q endpoint]]; regsub -all {\[[0-9]+\]} $e {[*]} e; regsub {/[^/]*$} $e "" e
  set fam($e) [expr {[info exists fam($e)]?$fam($e)+1:1}]
}
set l {}; foreach k [array names fam] { lappend l [list $k $fam($k)] }
foreach e [lrange [lsort -integer -decreasing -index 1 $l] 0 7] { puts "FAM [lindex $e 1] [lindex $e 0]" }
exit
