# ============================================================================
# flow/common/block.sdc - shared timing constraints for any Systole logic block
# (Tile, Mesh, ...). Same grounded, in-array boundary model as the PE constraints,
# but not hardcoded to one design: the top is whatever ORFS elaborated, and the
# clock port is `clock` (the Chisel convention across all Systole modules).
#
# Units: time in ps, capacitance in fF (ASAP7 liberty: time_unit 1ps, cap 1ff).
# Boundary model: each block boundary connects register-to-register to a neighbor
# on the SAME clock net, so I/O is referenced to the real clock; input/output
# budgets are a neighbor DFF's clock-to-output / setup; driver and load are real
# ASAP7 cells. See flow/PE/constraint.sdc for the fully annotated rationale.
# ============================================================================

set clk_name core_clock
set clk_port clock
set clk_period [expr {[info exists ::env(SYSTOLE_CLK_PS)] ? $::env(SYSTOLE_CLK_PS) : 1800}]
create_clock -name $clk_name -period $clk_period [get_ports $clk_port]

set_clock_uncertainty 25.0 [get_clocks $clk_name]
set_clock_transition  15.0 [get_clocks $clk_name]

# Boundary budgets grounded in the ASAP7 RVT DFF (DFFHQNx1) at the typical corner.
# Setup uses -max (small: inputs arrive early = realistic). Hold uses -min (SYSTOLE_IN_HOLD_PS,
# large when set): it models that the driving register + routing hold the input stable well
# past the clock edge, so a macro-heavy block's thousands of short input->register paths do
# NOT trip hold (that boundary hold is the parent's job, not this standalone macro's).
set in_delay      [expr {[info exists ::env(SYSTOLE_IN_DELAY_PS)] ? $::env(SYSTOLE_IN_DELAY_PS) : 70.0}]
set in_hold_delay [expr {[info exists ::env(SYSTOLE_IN_HOLD_PS)]  ? $::env(SYSTOLE_IN_HOLD_PS)  : $in_delay}]
set out_delay 30.0
# Driving cell follows whichever threshold-voltage flavour is primary (PRIMARY_VT_TAG:
# R / L / SL). Hardcoding the RVT name broke the SLVT re-harden at synthesis (STA-0453).
set drv_cell  BUFx4_ASAP7_75t_$::env(PRIMARY_VT_TAG)
set drv_pin   Y
set out_load  0.54

set data_inputs [all_inputs -no_clocks]
set_input_delay -max $in_delay      -clock $clk_name $data_inputs
set_input_delay -min $in_hold_delay -clock $clk_name $data_inputs
set_output_delay $out_delay -clock $clk_name [all_outputs]
set_driving_cell -lib_cell $drv_cell -pin $drv_pin $data_inputs
set_load $out_load [all_outputs]

set_max_transition 160.0 [current_design]
set_max_fanout     32    [current_design]

set_timing_derate -early 0.97
set_timing_derate -late  1.03

# ---- probe only (2026-10-19, chain/pin_loop.sh): the shell's port paths are placeholders (the real
# budgets come from the top later), and timing-driven placement buffered 380k cells chasing them and
# crashed (2026-10-06). Cutting them leaves the placer register-to-register timing only.
set_false_path -from $data_inputs
set_false_path -to [all_outputs]
