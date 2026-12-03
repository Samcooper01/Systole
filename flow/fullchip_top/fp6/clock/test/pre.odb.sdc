###############################################################################
# Created by write_sdc
# Tue Nov 17 16:13:32 2026
###############################################################################
current_design ChipTop
###############################################################################
# Timing Constraints
###############################################################################
create_clock -name core_clock -period 1000.0000 [get_ports {clock_uncore}]
create_generated_clock -name proc_clock -source [get_ports {clock_uncore}] -edges {1 2 5} [get_pins {_1396573_/Y}]
create_clock -name jtag_clock -period 10000.0000 [get_ports {jtag_TCK}]
create_clock -name serial_clock -period 4000.0000 [get_ports {serial_tl_0_clock_in}]
set_clock_groups -name group1 -asynchronous \
 -group [get_clocks {jtag_clock}]\
 -group [get_clocks {serial_clock}]\
 -group [list [get_clocks {core_clock}]\
           [get_clocks {proc_clock}]]
###############################################################################
# Environment
###############################################################################
###############################################################################
# Design Rules
###############################################################################
