# 2026-11-16: fp2 typical-corner timing (ideal clocks, no wires), two clocks: failing endpoints by block pair AND by launch -> capture clock, so the processor self-loops (now 2 ns) and the crossings (1 ns) show separately
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
read_db $::env(ODB)
read_sdc $::env(SDC)
read_sdc $::env(PLAN_SDC)
set paths [find_timing_paths -path_delay max -group_path_count 200000 -endpoint_path_count 1 -slack_max 0 -sort_by_slack]
puts "TT FAILING ENDPOINTS: [llength $paths]"
set cls [dict create]
foreach p $paths {
  set s [get_full_name [get_property $p startpoint]]; set e [get_full_name [get_property $p endpoint]]
  proc k {n} {
    foreach {pat lab} {mesh.mesh.hw Mesh spad.hw Scratchpad transposer Transposer vector_unit.vu VectorBackend vector_unit.vmu VectorMemUnit fpuOpt FPU dcache DCache frontend Frontend ptw PTW \.core/ Rocket gemmini.mod_1/ LoopMatmul gemmini.mod/ LoopConv reservation_station ResStation tlbs_0.tlb DTLB cc_banks L2bank cc_dir L2dir clint CLINT plic PLIC dmInner Debug serial_tl_domain.phy SerialPhy} {
      if {[regexp $pat $n]} { return $lab } }
    if {[regexp {/} $n] || [regexp {\$} $n]} { return glue } ; return port
  }
  set lc [get_property [get_property $p startpoint_clock] full_name]; set cc [get_property [get_property $p endpoint_clock] full_name]
  set key "$lc->$cc [k $s] -> [k $e]"
  set sl [get_property $p slack]
  if {![dict exists $cls $key]} { dict set cls $key [list 0 0] }
  lassign [dict get $cls $key] n w
  dict set cls $key [list [expr {$n+1}] [expr {min($w,$sl)}]]
}
foreach key [lsort [dict keys $cls]] { lassign [dict get $cls $key] n w; puts [format "CLASS %-60s %7d endpoints, worst %9.1f ps" $key $n $w] }
set paths [find_timing_paths -path_delay min -group_path_count 200000 -endpoint_path_count 1 -slack_max 0 -sort_by_slack]
puts "TT HOLD FAILING ENDPOINTS: [llength $paths]"
set cls [dict create]
foreach p $paths {
  set s [get_full_name [get_property $p startpoint]]; set e [get_full_name [get_property $p endpoint]]
  proc k {n} {
    foreach {pat lab} {mesh.mesh.hw Mesh spad.hw Scratchpad transposer Transposer vector_unit.vu VectorBackend vector_unit.vmu VectorMemUnit fpuOpt FPU dcache DCache frontend Frontend ptw PTW \.core/ Rocket gemmini.mod_1/ LoopMatmul gemmini.mod/ LoopConv reservation_station ResStation tlbs_0.tlb DTLB cc_banks L2bank cc_dir L2dir clint CLINT plic PLIC dmInner Debug serial_tl_domain.phy SerialPhy} {
      if {[regexp $pat $n]} { return $lab } }
    if {[regexp {/} $n] || [regexp {\$} $n]} { return glue } ; return port
  }
  set lc [get_property [get_property $p startpoint_clock] full_name]; set cc [get_property [get_property $p endpoint_clock] full_name]
  set key "$lc->$cc [k $s] -> [k $e]"
  set sl [get_property $p slack]
  if {![dict exists $cls $key]} { dict set cls $key [list 0 0] }
  lassign [dict get $cls $key] n w
  dict set cls $key [list [expr {$n+1}] [expr {min($w,$sl)}]]
}
foreach key [lsort [dict keys $cls]] { lassign [dict get $cls $key] n w; puts [format "HOLD %-60s %7d endpoints, worst %9.1f ps" $key $n $w] }
report_clock_properties
puts "proc_clock register sinks: [llength [all_registers -clock proc_clock -edge_triggered]]"
puts "core_clock register sinks: [llength [all_registers -clock core_clock -edge_triggered]]"
exit
