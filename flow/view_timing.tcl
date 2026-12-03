# ============================================================================
# view_timing.tcl - open a block stage in the OpenROAD GUI with TIMING loaded,
# so a critical path can be highlighted on the layout (flight lines through each
# pin). Driven by env vars so it works for any block/stage:
#   ODB    = the .odb to view              (e.g. .../Tile/base/4_cts.odb)
#   SDCF   = the matching .sdc             (has the clock definition)
#   PELIB  = optional macro Liberty        (e.g. PE_16384_ss.lib)
#   TO     = optional -to filter for the path to show (e.g. "io_out_c*")
# Slow-corner (SS) platform Liberty is loaded for worst-case setup analysis.
# ============================================================================

set LIBDIR /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM
foreach f [glob $LIBDIR/*_SS_nldm_*.lib.gz] {
  if {[string match *SRAM* $f]} continue   ;# this block has no SRAM
  read_liberty $f
}
if {[info exists ::env(PELIB)] && $::env(PELIB) ne ""} {
  read_liberty $::env(PELIB)
}

read_db  $::env(ODB)
read_sdc $::env(SDCF)

# Print the path of interest to the console so the stage-by-stage delay is visible
# in text alongside the layout.
set to_filter ""
if {[info exists ::env(TO)] && $::env(TO) ne ""} {
  set to_filter [get_ports $::env(TO)]
}
puts "======================================================================"
if {$to_filter ne ""} {
  puts "Worst setup path to \[$::env(TO)\] output ports:"
  report_checks -to $to_filter -path_delay max -group_count 1 \
    -fields {slew cap net fanout} -format full_clock_expanded
} else {
  puts "Worst setup path (global):"
  report_checks -path_delay max -group_count 1 \
    -fields {slew cap net fanout} -format full_clock_expanded
}
puts "======================================================================"
puts "GUI: open the 'Timing Report' widget (Windows menu), pick Setup, click"
puts "Update, then click the top row to highlight that path on the layout."
puts "======================================================================"

# Best-effort: auto-render the global worst setup path on open.
catch { gui::show_worst_path_internal setup } err
