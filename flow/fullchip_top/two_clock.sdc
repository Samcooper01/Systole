# 2026-11-16: chip-top constraints for the two-clock design (SystoleFP8SaturnMesh1L0TwoClockConfig, patch 0031).
# core_clock: the 1 GHz clock on clock_uncore (Gemmini, the accelerator macros, the uncore).
# proc_clock: the processor tile clock, 1 GHz divided by 2 inside the chip (system.tile_clock_div: a toggle flop enables
#   a latch-plus-AND clock gate on core_clock). It rises with every second core_clock rising edge: high 0.5 ns, low
#   1.5 ns, period 2 ns = source edges 1, 2 and 5.
# The two are synchronous and edge-aligned, so every crossing is an ordinary timed path. No exceptions: the default
# analysis times slow-to-fast and fast-to-slow paths at 1 ns, which is safe (the rational crossings in the RTL only
# transfer in the fast cycle that ends on a slow edge).
create_clock -name core_clock -period 1000 [get_ports clock_uncore]
# The gate's AND cell has a tool-generated name, so find it from the latch it follows: the cell whose input is the latch
# output net is the gate; its output pin is the generated clock's source point.
set _tc_latch_net [get_nets {system.tile_clock_div.gate.en_latched}]
set _tc_and_in [get_pins -of_objects $_tc_latch_net -filter "direction == input"]
if {[llength $_tc_and_in] != 1} { error "two_clock.sdc: expected one cell on the divider latch output, found [llength $_tc_and_in]" }
set _tc_and [get_cells -of_objects $_tc_and_in]
set _tc_out [get_pins -of_objects $_tc_and -filter "direction == output"]
create_generated_clock -name proc_clock -source [get_ports clock_uncore] -edges {1 2 5} $_tc_out
create_clock -name jtag_clock -period 10000 [get_ports jtag_TCK]
create_clock -name serial_clock -period 4000 [get_ports serial_tl_0_clock_in]
set_clock_groups -asynchronous -group {core_clock proc_clock} -group jtag_clock -group serial_clock
