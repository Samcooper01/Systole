# 2026-10-29 11:10 AM: shell_grt_layers.tcl, then the clock tree's non-default rules (CTS_NDR_*, wider spacing on 55
# top-level clock nets) cleared before the global route. wp35d's global route stopped twice on FastRoute's internal
# error GRT-0183 (heap underflow in 3D maze routing), both times in the round right after the router had itself dropped
# the rule from the memory 0/1 gap clock nets mid-run (GRT-0273); wp35d was far less congested than wp35c, so congestion
# is not the trigger. Without the rules the router never makes that mid-run change. Cost: the clock trunks lose their
# extra spacing (coupling, which this flow's timing does not model); layers and the clock wire model are unchanged.
source /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/shell_grt_layers.tcl
set _c 0
foreach _net [[ord::get_db_block] getNets] { set _r [$_net getNonDefaultRule]; if {$_r ne "NULL" && $_r ne ""} { $_net setNonDefaultRule NULL; incr _c } }
puts "CLOCK NDR CLEARED on $_c nets"
