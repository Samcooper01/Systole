# Keep Metal 6 clear along the top/bottom edges for the parent (edge_blockage.tcl), and constrain
# the CLOCK to the thick upper metals.
#
# Why the second half exists: nothing in the flow ever calls `set_routing_layers -clock`.
# `floorplan.tcl` calls it with `-signal` only, and although the ASAP7 platform config defines
# MIN_CLK_ROUTING_LAYER = M4, the only files in the whole flow that read that variable are four
# sky130 designs' own fastroute.tcl. So by default the clock on this design may route on M2, which
# is 2.5x more resistive than M6 and the reason a clock branch on a 1.7mm die needs a chain of
# repeaters to survive. Putting the clock on thick metal is ordinary practice; the open flow simply
# leaves it switched off.
#
# This runs as a pre-global-route hook rather than a floorplan edit on purpose: set_routing_layers
# configures the global router in the running process, and the global router runs in this stage.
# Changing it in floorplan.tcl would mean re-running floorplan and placement (about 50 minutes) to
# test a routing decision.
source /home/sam/Geetus2.0/Systole/flow/common/edge_blockage.tcl
set _clk_lo [expr {[info exists ::env(SYSTOLE_CLK_MIN_LAYER)] ? $::env(SYSTOLE_CLK_MIN_LAYER) : "M5"}]
set _clk_hi [expr {[info exists ::env(MAX_ROUTING_LAYER)] ? $::env(MAX_ROUTING_LAYER) : "M7"}]
puts "pre_grt_clock_layers: restricting clock routing to ${_clk_lo}-${_clk_hi}"
set_routing_layers -clock ${_clk_lo}-${_clk_hi}
