# 2026-11-17, chip top (fp6): the router's pin access check on one macro with an EDITED abstract: technology LEF,
# EXP_LEF (the macro's LEF copy under test), EXP_DEF (from pa/todef.tcl). Prints PA OK or the refused pin.
read_lef /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lef/asap7_tech_1x_201209.lef
read_lef $::env(EXP_LEF)
read_def $::env(EXP_DEF)
# EXP_SKIP: pins of the macro to disconnect first (the router skips an unconnected pin), to test one pin at a time
if {[info exists ::env(EXP_SKIP)]} { set _i [lindex [[ord::get_db_block] getInsts] 0]; foreach _p $::env(EXP_SKIP) { [$_i findITerm $_p] disconnect } }
set_routing_layers -signal M2-M9
set_routing_layers -clock M6-M9
puts "PA START"
if {[catch {pin_access} m]} { puts "PA FAILED: $m" } else { puts "PA OK" }
exit
