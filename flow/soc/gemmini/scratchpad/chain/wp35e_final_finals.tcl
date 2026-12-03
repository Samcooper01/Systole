# 2026-11-01: the frozen shell's final DEF and netlist from its threshold-voltage-swapped database (wp35e, 239 hold
# swaps; _SL/_L/_R cells differ only in their implant layer, so the routing is unchanged), for the final layout merge.
# Env: FIN_IN (6_final_vt.odb), FIN_OUT (results directory)
read_db $::env(FIN_IN)
set n 0; foreach i [[ord::get_db_block] getInsts] { if {[regexp {_ASAP7_75t_(L|R)$} [[$i getMaster] getName]]} { incr n } }
write_def $::env(FIN_OUT)/6_final.def
write_verilog $::env(FIN_OUT)/6_final.v
puts "FINALS written ($n low / regular threshold-voltage cells)"
exit
