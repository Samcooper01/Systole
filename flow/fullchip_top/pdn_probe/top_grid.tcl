# 2026-11-15 night: the chip top's core power grid (no macro grids, no bridges): used first to learn where pdngen puts
# each layer's straps, so the macros can be placed with their power pins exactly on the strap lines.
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
add_pdn_stripe -grid {top} -layer {M6} -width {0.288} -spacing {0.096} -pitch {5.4} -offset {0.513}
add_pdn_stripe -grid {top} -layer {M7} -width {0.416} -spacing {0.20}  -pitch {8.0} -offset {2.0}
add_pdn_stripe -grid {top} -layer {M8} -width {0.400} -spacing {0.20}  -pitch {8.0} -offset {2.0}
add_pdn_stripe -grid {top} -layer {M9} -width {0.400} -spacing {0.20}  -pitch {8.0} -offset {2.0}
add_pdn_connect -grid {top} -layers {M1 M2}
add_pdn_connect -grid {top} -layers {M2 M5}
add_pdn_connect -grid {top} -layers {M5 M6}
add_pdn_connect -grid {top} -layers {M6 M7}
add_pdn_connect -grid {top} -layers {M7 M8}
add_pdn_connect -grid {top} -layers {M8 M9}
