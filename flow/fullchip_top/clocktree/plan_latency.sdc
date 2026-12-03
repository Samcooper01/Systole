# 2026-11-16: the planned top clock latencies, as ideal clock latency, layered on two_clock.sdc. Relative to the clock
# at the Mesh's clock pin (0): every other sink 7.5 ns later (a real delay line at the root of the main tree, so the
# design still works at lower frequencies); the Scratchpad shell 6.5 ns (its own clock tree is about 1 ns).
set_clock_latency 7500 [get_clocks {core_clock proc_clock}]
set_clock_latency 0 [get_pins {system.tile_prci_domain.element_reset_domain_rockettile.gemmini.ex_controller.mesh.mesh.hw/clock}]
set_clock_latency 6500 [get_pins {system.tile_prci_domain.element_reset_domain_rockettile.gemmini.spad.hw/clock}]
