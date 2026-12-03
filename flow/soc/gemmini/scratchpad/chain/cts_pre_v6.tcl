# PRE_CTS for the Scratchpad shell probes (2026-10-23): clock input beside the accumulator macro's clock pin, then
# every sink group behind its own buffer (clock_groups.tcl); clock_balance.tcl (POST_CTS) lines the groups up.
# (2026-10-23 11:55 AM) Clock wires on upper metal. The stock ASAP7 setRC.tcl models every clock wire at
# 5.14e-2 per um, four times the M6/M7 resistance (1.19e-2 / 1.25e-2) and worse than any real layer; the tool then
# repeated the 1.4 mm input net 6 levels deep and the shell's clock latency reached 2.6 ns. HR_CLK_RC_LAYER picks the
# layer the clock is modeled on (the run also routes clocks from MIN_CLK_ROUTING_LAYER up, so the model holds).
if {[info exists ::env(HR_CLK_RC_LAYER)] && $::env(HR_CLK_RC_LAYER) ne ""} {
  set_wire_rc -clock -layer $::env(HR_CLK_RC_LAYER)
  puts "CLOCK RC: clock wires modeled on $::env(HR_CLK_RC_LAYER)"
}
source /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/clock_port_move.tcl
source /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/clock_groups_v6.tcl
