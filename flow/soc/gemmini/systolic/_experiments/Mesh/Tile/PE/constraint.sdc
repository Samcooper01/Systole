# ============================================================================
# Timing constraints for one Systole PE (PE_16384), ASAP7.
# Units: time in ps, capacitance in fF (ASAP7 liberty: time_unit = 1 ps,
# capacitive_load_unit = 1 ff).
#
# Modeling intent: in the systolic array every PE (Processing Element) boundary
# connects register-to-register to an IDENTICAL neighbor PE on the SAME clock
# net. So the boundary is referenced to the REAL clock (there is no separate
# virtual clock, which would otherwise inject a fake post-CTS skew), the
# input/output budgets are a neighbor register's real clock-to-output and setup,
# and the driver and load are real ASAP7 cells. Values are grounded, single-point
# budgets, not a flat percentage of the period.
# ============================================================================

current_design PE_16384

# ---------------------------------------------------------------------------
# Clock
# ---------------------------------------------------------------------------
set clk_name core_clock
set clk_port clock
# Period in ps; overridable via env SYSTOLE_CLK_PS (used by sweep.sh). Default
# 1800 ps is an achievable baseline for one PE.
set clk_period [expr {[info exists ::env(SYSTOLE_CLK_PS)] ? $::env(SYSTOLE_CLK_PS) : 1800}]
create_clock -name $clk_name -period $clk_period [get_ports $clk_port]

# Clock non-idealities: real skew + jitter margin, and a realistic clock slew.
# These are absolute (they do not scale with the period). Pre-CTS estimates; the
# real tree replaces the transition after Clock Tree Synthesis (CTS).
set_clock_uncertainty 25.0 [get_clocks $clk_name]
set_clock_transition  15.0 [get_clocks $clk_name]

# ---------------------------------------------------------------------------
# Boundary: the neighbor is an identical PE register on the same clock
# ---------------------------------------------------------------------------
# Grounded in the ASAP7 Regular-Threshold-Voltage (RVT) D flip-flop (DFFHQNx1)
# at the typical (TT) corner:
#   clock-to-output (CLK -> QN) about 70 ps at a moderate load -> input delay
#   setup (on D)                about 30 ps                     -> output delay
# Driver stand-in for the neighbor's output: BUFx4 (a mid-strength buffer, pin Y).
# Load stand-in for the neighbor's input pin: about 0.54 fF (one gate input).
set in_delay  70.0
set out_delay 30.0
set drv_cell  BUFx4_ASAP7_75t_R
set drv_pin   Y
set out_load  0.54

# reset is SYNCHRONOUS (the Chisel default), so it is a normal timed input, NOT a
# false path. (An asynchronous reset would instead get set_false_path on its
# deassertion.) So we time every non-clock input, reset included.
set data_inputs [all_inputs -no_clocks]

set_input_delay  $in_delay  -clock $clk_name $data_inputs
set_output_delay $out_delay -clock $clk_name [all_outputs]
set_driving_cell -lib_cell $drv_cell -pin $drv_pin $data_inputs
set_load $out_load [all_outputs]

# ---------------------------------------------------------------------------
# Design-rule limits (slew / fanout ceilings)
# ---------------------------------------------------------------------------
# Tighten the library default max transition (320 ps) to keep signal slews
# healthy, and cap fanout per net. Max capacitance is left to the per-pin
# library limits.
set_max_transition 160.0 [current_design]
set_max_fanout     32    [current_design]

# ---------------------------------------------------------------------------
# On-chip variation (OCV) margin
# ---------------------------------------------------------------------------
# Flat derate as a simple OCV proxy (ASAP7 ships no statistical Advanced/
# Parametric On-Chip Variation data): late paths 3% slower, early paths 3% faster.
set_timing_derate -early 0.97
set_timing_derate -late  1.03
