# 2026-11-15: flat-top floorplan v1 (fp1). Die 5128 x 3888 um. The Mesh on the right with a skew-register band below
# (inputs b, d) and above (outputs c, b); the Scratchpad shell on the left, mirrored so its execution buses (its left edge)
# face the Mesh; the transposer between them; the core cluster above the Scratchpad, the L2 banks, uncore and serial PHY
# (physical layer) below it. Origins on the 8 um grid where the block allows.
place_macro -macro_name {system.tile_prci_domain.element_reset_domain_rockettile.gemmini.ex_controller.mesh.mesh.hw} -location {1600 200} -orientation R0
place_macro -macro_name {system.tile_prci_domain.element_reset_domain_rockettile.gemmini.spad.hw} -location {40 1032} -orientation MY
place_macro -macro_name {system.tile_prci_domain.element_reset_domain_rockettile.gemmini.ex_controller.mesh.transposer} -location {1160 1736} -orientation R0
place_macro -macro_name {system.tile_prci_domain.element_reset_domain_rockettile.vector_unit.vu} -location {40 2904} -orientation R0
place_macro -macro_name {system.tile_prci_domain.element_reset_domain_rockettile.vector_unit.vmu} -location {40 3240} -orientation R0
place_macro -macro_name {system.tile_prci_domain.element_reset_domain_rockettile.fpuOpt} -location {376 2904} -orientation R0
place_macro -macro_name {system.tile_prci_domain.element_reset_domain_rockettile.core} -location {376 3080} -orientation R0
place_macro -macro_name {system.tile_prci_domain.element_reset_domain_rockettile.dcache} -location {552 2904} -orientation R0
place_macro -macro_name {system.tile_prci_domain.element_reset_domain_rockettile.ptw} -location {552 3200} -orientation R0
place_macro -macro_name {system.tile_prci_domain.element_reset_domain_rockettile.gemmini.tlb.tlbs_0.tlb} -location {728 3200} -orientation R0
place_macro -macro_name {system.tile_prci_domain.element_reset_domain_rockettile.frontend} -location {848 2904} -orientation R0
place_macro -macro_name {system.tile_prci_domain.element_reset_domain_rockettile.gemmini.reservation_station} -location {1096 2904} -orientation R0
place_macro -macro_name {system.tile_prci_domain.element_reset_domain_rockettile.gemmini.mod_1} -location {1096 3048} -orientation R0
place_macro -macro_name {system.tile_prci_domain.element_reset_domain_rockettile.gemmini.mod} -location {1248 2904} -orientation R0
place_macro -macro_name {system.coh_wrapper.l2.inclusive_cache_bank_sched.bankedStore.cc_banks_0.cc_banks_0_ext} -location {40 40} -orientation R90
place_macro -macro_name {system.coh_wrapper.l2.inclusive_cache_bank_sched.bankedStore.cc_banks_1.cc_banks_0_ext} -location {40 120} -orientation R90
place_macro -macro_name {system.coh_wrapper.l2.inclusive_cache_bank_sched.bankedStore.cc_banks_2.cc_banks_0_ext} -location {40 200} -orientation R90
place_macro -macro_name {system.coh_wrapper.l2.inclusive_cache_bank_sched.bankedStore.cc_banks_3.cc_banks_0_ext} -location {40 280} -orientation R90
place_macro -macro_name {system.coh_wrapper.l2.inclusive_cache_bank_sched.directory.cc_dir.cc_dir_ext} -location {40 360} -orientation R90
place_macro -macro_name {system.bank.ram.mem.mem_1_ext} -location {400 360} -orientation R90
place_macro -macro_name {system.serial_tl_domain.phy} -location {40 480} -orientation R0
place_macro -macro_name {system.tlDM.dmInner.dmInner} -location {1400 40} -orientation R0
place_macro -macro_name {system.clint_domain.clint} -location {1480 40} -orientation R0
place_macro -macro_name {system.plic_domain.plic} -location {1520 40} -orientation R0
