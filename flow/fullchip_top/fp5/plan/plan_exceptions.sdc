# 2026-11-17: fp5 clock plan exception. The frozen Scratchpad's reset pin needs about 1.98 ns of setup and a hold
# window that together exceed one 1 ns cycle: its internal reset tree was never timed (its IO was false-pathed when it
# was built), so its internal flops leave reset over more than one cycle whatever the top does. Reset is held for
# thousands of cycles and released while the Scratchpad is idle (no command reaches Gemmini until long after), so a
# release spread over up to three cycles is functionally safe. Setup over three cycles, hold at the original edge.
set_multicycle_path -setup 3 -from [get_cells {system.chipyard_prcictrl_domain.resetSynchronizer.nodeOut_member_allClocks_uncore_reset_catcher.io_sync_reset_chain.output_chain.io_q$_DFF_PP0_}] -to [get_pins {system.tile_prci_domain.element_reset_domain_rockettile.gemmini.spad.hw/reset}]
set_multicycle_path -hold 2 -from [get_cells {system.chipyard_prcictrl_domain.resetSynchronizer.nodeOut_member_allClocks_uncore_reset_catcher.io_sync_reset_chain.output_chain.io_q$_DFF_PP0_}] -to [get_pins {system.tile_prci_domain.element_reset_domain_rockettile.gemmini.spad.hw/reset}]
