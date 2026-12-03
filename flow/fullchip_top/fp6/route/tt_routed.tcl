# 2026-11-20, chip top (fp6): ROUTED typical-corner timing (copy of clock/tt_prop.tcl; only the parasitics differ).
# Original header: typical-corner timing of a database that has a clock tree. Propagated clocks, wires
# estimated from the placement, clock wires modeled on M7 (the layer range the clock is routed on). Run through
# run_tt_sta.sh (typical libraries, one-clock-tree-delay macro models, minimum-analysis macro models).
# Prints failing endpoints by launch clock -> capture clock and block pair, for setup and for hold, and the worst slacks.
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
if {[info exists ::env(TT_MINLIBS)]} { foreach l $::env(TT_MINLIBS) { read_liberty -min $l } }
read_db $::env(ODB)
read_sdc $::env(SDC)
# the clock gates' enable arcs are off (clock/pre_cts_v2.tcl explains why)
if {[file exists /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/clock/gate_arcs.sdc]} { source /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/clock/gate_arcs.sdc }
set_propagated_clock [all_clocks]
# ROUTED: parasitics extracted from the real routing (the flow's own final-report recipe: OpenRCX with the platform's
# rule file), written as SPEF (Standard Parasitic Exchange Format) and read back so the timing engine uses them.
proc mem {t} { set f [open /proc/self/status]; set s [read $f]; close $f
  regexp {VmRSS:\s+(\d+)} $s _ r; regexp {VmHWM:\s+(\d+)} $s _ h
  puts [format "MEM %s: now %.1f GB, peak %.1f GB" $t [expr {$r/1048576.0}] [expr {$h/1048576.0}]]; flush stdout }
mem loaded
define_process_corner -ext_model_index 0 X
extract_parasitics -ext_model_file $::env(ORFS)/flow/platforms/asap7/rcx_patterns.rules
mem extracted
write_spef $::env(SPEF_OUT)
mem spef_written
read_spef $::env(SPEF_OUT)
mem spef_read
proc blk {n} {
  foreach {pat lab} {mesh.mesh.hw Mesh spad.hw Scratchpad transposer Transposer vector_unit.vu VectorBackend vector_unit.vmu VectorMemUnit fpuOpt FPU dcache DCache frontend Frontend ptw PTW \.core/ Rocket gemmini.mod_1/ LoopMatmul gemmini.mod/ LoopConv reservation_station ResStation tlbs_0.tlb DTLB cc_banks L2bank cc_dir L2dir dmInner Debug clint CLINT plic PLIC serial_tl_domain.phy SerialPhy mem_0_0_ext BootMem} {
    if {[regexp $pat $n]} { return $lab } }
  if {[regexp {/} $n] || [regexp {\$} $n]} { return glue } ; return port
}
proc classes {minmax tag} {
  set paths [find_timing_paths -path_delay $minmax -group_path_count 200000 -endpoint_path_count 1 -slack_max 0 -sort_by_slack]
  puts "PROP $tag FAILING ENDPOINTS: [llength $paths]"
  set cls [dict create]
  foreach p $paths {
    set s [get_full_name [get_property $p startpoint]]; set e [get_full_name [get_property $p endpoint]]
    set lc ""; set cc ""
    catch { set lc [get_property [get_property $p startpoint_clock] full_name] }; catch { set cc [get_property [get_property $p endpoint_clock] full_name] }
    set key "$lc->$cc [blk $s] -> [blk $e]"; set sl [get_property $p slack]
    if {![dict exists $cls $key]} { dict set cls $key [list 0 0] }
    lassign [dict get $cls $key] n w
    dict set cls $key [list [expr {$n + 1}] [expr {min($w, $sl)}]]
  }
  foreach key [lsort [dict keys $cls]] { lassign [dict get $cls $key] n w; puts [format "PROP %s CLASS %-58s %7d endpoints, worst %9.1f ps" $tag $key $n $w] }
}
classes max SETUP
classes min HOLD
puts "PROP worst slack and total negative slack:"
report_worst_slack -max; report_worst_slack -min; report_tns
report_clock_skew
puts "PROP DONE"
exit
