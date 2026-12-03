# Pre-build a structurally balanced H-tree to the macro clock pins, then let the flow's own
# clock-tree synthesis run on top of it.
#
# Why a hook rather than a replacement: clock-tree synthesis is not optional in the flow, and a
# tree it did not build is one it will happily rebuild. Marking the hand-built buffers dont-touch
# keeps them, but the later synthesis step then errors with ODB-0370, which a stage would treat as
# a failure. Left unmarked, synthesis keeps the hand-built buffers and adds its own around them,
# which is the outcome this hook is tuned for.
#
# Parameters come from the environment so a trial can be run without editing a file:
#   HTREE_PITCH_UM  repeater spacing along a branch, in microns (default 120)
#   HTREE_LEAF      macro clock pins per leaf buffer (default 1)
source /home/sam/Geetus2.0/Systole/flow/common/htree_clock.tcl
set _ht_pitch 120
set _ht_leaf 1
if { [info exists ::env(HTREE_PITCH_UM)] && $::env(HTREE_PITCH_UM) ne "" } {
  set _ht_pitch $::env(HTREE_PITCH_UM)
}
if { [info exists ::env(HTREE_LEAF)] && $::env(HTREE_LEAF) ne "" } {
  set _ht_leaf $::env(HTREE_LEAF)
}
htree_build clock $_ht_pitch $_ht_leaf

# Restrict clock routing to upper (thick, low-R) layers DURING CTS, when the clock is actually routed.
# Guarded so only blocks that opt in (SYSTOLE_CTS_CLK_HILAYER) get it. The pre_grt equivalent is too
# late (the clock is already routed by then), which is why the pre_grt M6 restriction was a no-op.
if { [info exists ::env(SYSTOLE_CTS_CLK_HILAYER)] && $::env(SYSTOLE_CTS_CLK_HILAYER) ne "" } {
  set _cts_hi [expr {[info exists ::env(MAX_ROUTING_LAYER)] ? $::env(MAX_ROUTING_LAYER) : "M7"}]
  puts "pre_cts: restricting clock routing to $::env(SYSTOLE_CTS_CLK_HILAYER)-$_cts_hi (effective at CTS)"
  set_routing_layers -clock $::env(SYSTOLE_CTS_CLK_HILAYER)-$_cts_hi
}

# Optional useful clock skew on selected sinks (one-directional dataflow only). See htree_clock.tcl.
if { [info exists ::env(SYSTOLE_USKEW_PAT)] && $::env(SYSTOLE_USKEW_PAT) ne "" } {
  set _un [expr {[info exists ::env(SYSTOLE_USKEW_N)] ? $::env(SYSTOLE_USKEW_N) : 3}]
  htree_useful_skew $::env(SYSTOLE_USKEW_PAT) $_un
}
