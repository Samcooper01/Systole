# ============================================================================
# Timing constraints for one integer Systole Processing Element (PE_256), ASAP7.
# Same modeling as the floating-point PE: the systolic boundary is register-to-
# register to an identical neighbor on the same clock, so budgets are a real
# neighbor register's clock-to-output / setup, driver and load are real cells.
# Units: time in ps, capacitance in fF.
# ============================================================================

current_design PE_256

set clk_name core_clock
set clk_port clock
# Period in ps; overridable via env SYSTOLE_CLK_PS. Set aggressive so timing-driven
# optimization actually pushes for Fmax rather than resting at a loose target.
set clk_period [expr {[info exists ::env(SYSTOLE_CLK_PS)] ? $::env(SYSTOLE_CLK_PS) : 800}]
create_clock -name $clk_name -period $clk_period [get_ports $clk_port]

set_clock_uncertainty 25.0 [get_clocks $clk_name]
set_clock_transition  15.0 [get_clocks $clk_name]

# Boundary: identical neighbor PE register on the same clock (DFFHQNx1 at TT).
set in_delay  70.0
set out_delay 30.0
# Driving cell follows whichever threshold-voltage flavour is primary (PRIMARY_VT_TAG:
# R / L / SL). Hardcoding the RVT name broke the SLVT re-harden at synthesis (STA-0453).
set drv_cell  BUFx4_ASAP7_75t_$::env(PRIMARY_VT_TAG)
set drv_pin   Y
set out_load  0.54

set data_inputs [all_inputs -no_clocks]
set_input_delay  $in_delay  -clock $clk_name $data_inputs
set_output_delay $out_delay -clock $clk_name [all_outputs]
set_driving_cell -lib_cell $drv_cell -pin $drv_pin $data_inputs
set_load $out_load [all_outputs]

# max transition 160 ps: tightening this to 70 backfired (the optimizer over-buffered the
# array multiplier and the period got WORSE, 561 vs 669 MHz), so the slews were a symptom
# of the multiplier depth, not a fixable cause. 160/32 is the better-performing point.
set_max_transition 160.0 [current_design]
set_max_fanout     32    [current_design]

set_timing_derate -early 0.97
set_timing_derate -late  1.03
