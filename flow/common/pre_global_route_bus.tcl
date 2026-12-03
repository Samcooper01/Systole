# PRE_GLOBAL_ROUTE hook for a tiled level with bus planning: keep the Metal 6 edge strips clear
# for the parent (edge_blockage.tcl), then pre-route every pin-aligned abutment / boundary net
# as a fixed pad-width wire (preroute_abutment.tcl) so the routers only handle what is left.
set here [file dirname [file normalize [info script]]]
source [file join $here edge_blockage.tcl]
source [file join $here preroute_abutment.tcl]
