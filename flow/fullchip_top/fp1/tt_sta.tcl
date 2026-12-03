# 2026-11-15: typical-corner timing on the floorplan database (ideal clocks, no wires): which kinds of paths fail at 1 GHz
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
read_db $::env(ODB)
read_sdc $::env(SDC)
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
  set key "[k $s] -> [k $e]"
  set sl [get_property $p slack]
  if {![dict exists $cls $key]} { dict set cls $key [list 0 0] }
  lassign [dict get $cls $key] n w
  dict set cls $key [list [expr {$n+1}] [expr {min($w,$sl)}]]
}
foreach key [lsort [dict keys $cls]] { lassign [dict get $cls $key] n w; puts [format "CLASS %-36s %7d endpoints, worst %9.1f ps" $key $n $w] }
exit
