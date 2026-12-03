# 2026-11-17 what-if: the execute controller never writes the scratchpad banks (Gemmini ex_write_to_spad = false),
# so the Scratchpad's bank write valids are tied to 0 by the glue.
set_case_analysis 0 [get_pins {system.tile_prci_domain.element_reset_domain_rockettile.gemmini.spad.hw/io_srams_write_*_valid}]
# what-if: the replay ports' ready registers rd1 and rd2 have no reset (RTL change: plain Reg, read only when sent1/sent2)
set_false_path -from [get_cells {system.chipyard_prcictrl_domain.resetSynchronizer.nodeOut_member_allClocks_uncore_reset_catcher.io_sync_reset_chain.output_chain.io_q$_DFF_PP0_}] -to [get_cells {system.tile_prci_domain.element_reset_domain_rockettile.gemmini.spad_read_resp_rp*.rd*}]
