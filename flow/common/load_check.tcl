# 2026-11-17: MM_EXTRA measurement for min_model.tcl. How does the latest arrival at an output move when a load is
# hung on the port? OpenSTA's write_timing_model builds each output's delay table as
#   arrival - driver delay(total capacitance of the output net, wire included) + driver delay(table load)
# (MakeTimingModel::makeGateModelTable), so a parent that looks the table up at its own load gets the delay of a driver
# that has lost its internal wire. This measures the truth on the block's database: per pin of MM_LOADPINS (a file, one
# output per line) and per load of MM_LOADS (fF), the latest rise and fall arrival. Output: load_check.tsv beside MM_TSV
#   pin  driver cell  load  rise latest  fall latest      (ps from the clock port)
# RESULT 2026-11-17 (accumulator, 15 outputs): the model is right. The output pin carries the capacitance of its net
# inside the block as its capacitance attribute and a parent adds it to its own load before the lookup; the table read
# at that capacitance matches the measured arrival within 0.5 ps. Only the row at load 0 of this script is valid on a
# net with parasitics: a set_load after the first timing update does not move the arrival (the reduced parasitic is
# kept), so loads other than 0 are only honoured on nets without a parasitic network.
set lc_f [open $::env(MM_LOADPINS)]; set lc_pins [split [string trim [read $lc_f]] \n]; close $lc_f
set lc_o [open [file dirname $::env(MM_TSV)]/load_check.tsv w]
foreach lc_L $::env(MM_LOADS) {
  foreach lc_n $lc_pins { set_load -pin_load $lc_L [get_ports $lc_n] }
  find_timing_paths -path_delay max -group_path_count 1
  foreach lc_n $lc_pins {
    set lc_v [lindex [[$top find_pin $lc_n] vertices] end]; set lc_row {}
    foreach lc_rf {rise fall} { lappend lc_row [format %.2f [expr {[[sta::vertex_worst_arrival_path_rf $lc_v $lc_rf max] arrival] * 1e12}]] }
    set lc_c ?
    catch { set lc_c [get_property [get_cells -of_objects [lindex [get_pins -of_objects [get_nets $lc_n] -filter "direction == output"] 0]] ref_name] }
    puts $lc_o "$lc_n\t$lc_c\t$lc_L\t[join $lc_row \t]"
  }
}
foreach lc_n $lc_pins { set_load -pin_load 0 [get_ports $lc_n] }
close $lc_o
puts "LOADCHECK [llength $lc_pins] pins x [llength $::env(MM_LOADS)] loads"
