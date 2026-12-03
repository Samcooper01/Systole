# 2026-11-15: synthesis-only constraints for the flat top's glue logic (estimate run; the real top constraints come later).
# One 1 GHz core clock (Sam 11-15); the debug and serial-link clocks are separate and asynchronous to it.
create_clock -name core_clock -period 1000 [get_ports clock_uncore]
create_clock -name jtag_clock -period 10000 [get_ports jtag_TCK]
create_clock -name serial_clock -period 4000 [get_ports serial_tl_0_clock_in]
set_clock_groups -asynchronous -group core_clock -group jtag_clock -group serial_clock
