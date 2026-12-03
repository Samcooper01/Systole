# 2026-11-15: margin at 1 GHz typical (ideal clocks, no wires) on every path into and out of each uncore block, to decide
# which clock domain the uncore runs on once the processor gets its own slower clock (option A)
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
read_db $::env(ODB)
read_sdc $::env(SDC)
foreach inst [[ord::get_db_block] getInsts] {
  if {![[$inst getMaster] isBlock]} { continue }
  set n [$inst getName]; set m [[$inst getMaster] getName]
  if {![regexp {CLINT|TLPLIC|TLDebug|SerialPhy|cc_banks|cc_dir|mem_1_ext|mem_ext|mem_0_ext} $m]} { continue }
  foreach dir {output input} {
    set pins [get_pins -quiet -filter "direction == $dir" $n/*]
    if {[llength $pins] == 0} { puts [format "%-24s %-6s no %s pins" $m $dir $dir]; continue }
    set p [find_timing_paths -path_delay max -through $pins -group_path_count 1]
    if {[llength $p] == 0} { puts [format "%-24s %-6s no constrained path" $m $dir]; continue }
    set p [lindex $p 0]
    puts [format "%-24s %-6s worst slack %8.1f ps  %s -> %s" $m $dir [get_property $p slack] \
      [get_full_name [get_property $p startpoint]] [get_full_name [get_property $p endpoint]]]
  }
}
puts "UNCORE STA DONE"
exit
