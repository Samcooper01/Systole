# 2026-11-15 night: the chip top's power grid (flat top, ChipTop). Offsets shifted from the platform's by a few nm (Metal 6
# 0.513 -> 0.525, Metal 8 and Metal 9 2.0 -> 2.004 / 2.010) so that macro origins on the 48 nm track grid can also put
# their power pins exactly on these strap lines (place_aligned.py); macro_bridge.tcl then joins them by abutment.
# Layer ladder: standard cells Metal 1/2 rails -> Metal 5 (vertical) / Metal 6 (horizontal), the platform pattern, which
# the small hardened blocks' Metal 6 power pins copy -> Metal 7 (vertical) -> Metal 8 (horizontal, the Scratchpad shell's
# Metal 8 edge pins) -> Metal 9 (vertical, the Mesh's and the shell's Metal 9 straps). Chip power pins on Metal 9.
add_global_connection -net {VDD} -inst_pattern {.*} -pin_pattern {^VDD$} -power
add_global_connection -net {VSS} -inst_pattern {.*} -pin_pattern {^VSS$} -ground
global_connect
set_voltage_domain -name {CORE} -power {VDD} -ground {VSS}
define_pdn_grid -name {top} -voltage_domains {CORE} -pins {M9}
add_pdn_stripe -grid {top} -layer {M1} -width {0.018} -pitch {0.54} -offset {0} -followpins
add_pdn_stripe -grid {top} -layer {M2} -width {0.018} -pitch {0.54} -offset {0} -followpins
add_pdn_stripe -grid {top} -layer {M5} -width {0.12}  -spacing {0.072} -pitch {5.4} -offset {0.300}
add_pdn_stripe -grid {top} -layer {M6} -width {0.288} -spacing {0.096} -pitch {5.4} -offset {0.525}
add_pdn_stripe -grid {top} -layer {M7} -width {0.416} -spacing {0.20}  -pitch {8.0} -offset {2.0}
add_pdn_stripe -grid {top} -layer {M8} -width {0.400} -spacing {0.20}  -pitch {8.0} -offset {2.004}
add_pdn_stripe -grid {top} -layer {M9} -width {0.400} -spacing {0.20}  -pitch {8.0} -offset {2.010}
add_pdn_connect -grid {top} -layers {M1 M2}
add_pdn_connect -grid {top} -layers {M2 M5}
add_pdn_connect -grid {top} -layers {M5 M6}
add_pdn_connect -grid {top} -layers {M6 M7}
add_pdn_connect -grid {top} -layers {M7 M8}
add_pdn_connect -grid {top} -layers {M8 M9}

# the FakeRAM memories (L2 banks and directory, the on-chip RAM): Metal 4 power pins picked up by the Metal 5 straps
# crossing them (their obstructions stop at Metal 4), the Scratchpad shell's proven SramGrid idiom
define_pdn_grid -name {SramGrid} -voltage_domains {CORE} -macro -cells {cc_banks_0_ext cc_dir_ext mem_1_ext} \
  -orient {R0 R180 MX MY} -halo {1.0 1.0 1.0 1.0}
add_pdn_connect -grid {SramGrid} -layers {M4 M5}
# pdngen runs right after this file (ORFS pdn.tcl); the same-layer bridges onto the hardened blocks, the Scratchpad
# shell and the Mesh are added after it by post_pdn.tcl (POST_PDN_TCL), so pdngen cannot rebuild over them
