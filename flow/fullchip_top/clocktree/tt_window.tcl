# 2026-11-16: fp2 typical-corner timing (ideal clocks, no wires), two clocks: failing endpoints by block pair AND by launch -> capture clock, so the processor self-loops (now 2 ns) and the crossings (1 ns) show separately
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
read_db $::env(ODB)
read_sdc $::env(SDC)
# 2026-11-16: the window for X, the extra latency of every non-Mesh sink over the tool's ideal-mode Mesh model
set M system.tile_prci_domain.element_reset_domain_rockettile.gemmini.ex_controller.mesh.mesh.hw
set S system.tile_prci_domain.element_reset_domain_rockettile.gemmini.spad.hw
proc w {tag args} {
  set p [find_timing_paths {*}$args -group_path_count 1 -endpoint_path_count 1]
  if {[llength $p] == 0} { puts [format "WINDOW %-44s none" $tag]; return }
  set p [lindex $p 0]
  puts [format "WINDOW %-44s %9.1f ps  %s -> %s" $tag [get_property $p slack] [get_full_name [get_property $p startpoint]] [get_full_name [get_property $p endpoint]]]
}
w "A setup Mesh->glue (X >= -A)" -from [get_cells $M] -path_delay max
w "B setup glue->Mesh (X <= B)" -to [get_cells $M] -path_delay max
w "C hold Mesh->glue (X <= C)" -from [get_cells $M] -path_delay min
w "D hold glue->Mesh (X >= -D)" -to [get_cells $M] -path_delay min
w "E setup Spad->glue" -from [get_cells $S] -path_delay max
w "F setup glue->Spad" -to [get_cells $S] -path_delay max
w "G hold Spad->glue" -from [get_cells $S] -path_delay min
w "H hold glue->Spad" -to [get_cells $S] -path_delay min
exit
