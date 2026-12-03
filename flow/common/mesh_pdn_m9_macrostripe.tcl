# Ring-less macro-aware PDN for a level whose macros expose Metal 9 power pins (the C3
# cluster). Straps live entirely ABOVE the macro's layers: Metal 9 (vertical) only
# (horizontal), so no C2-level strap ever shares a layer with a macro's signal pins (a Metal 5
# strap in the same column as a C1 Metal 5 pin blocked pin access: DRT-0073) or with the
# macro's own Metal 6 power. The per-macro grid connects the macro's Metal 6 pins up to Metal 7.
# Layer ladder: PE M5 -> C1 M5/M6 -> C2 M7/M8 (pins M8) -> C3 M8/M9 -> Mesh M9.
source $::env(SCRIPTS_DIR)/util.tcl
add_global_connection -net {VDD} -inst_pattern {.*} -pin_pattern {^VDD$} -power
add_global_connection -net {VSS} -inst_pattern {.*} -pin_pattern {^VSS$} -ground
set_voltage_domain -name {CORE} -power {VDD} -ground {VSS}
define_pdn_grid -name {top} -voltage_domains {CORE} -pins {M9}
add_pdn_stripe -grid {top} -layer {M1} -width {0.018} -pitch {0.54} -offset {0} -followpins
add_pdn_stripe -grid {top} -layer {M2} -width {0.018} -pitch {0.54} -offset {0} -followpins
add_pdn_stripe -grid {top} -layer {M9} -width {0.400} -spacing {0.20} -pitch {8.0} -offset {10.1} -extend_to_boundary
add_pdn_connect -grid {top} -layers {M1 M2}
add_pdn_connect -grid {top} -layers {M2 M9}
# No macro grid: the C3 macros expose Metal 9 pins and there is no Metal 10, so the Mesh Metal 9
# straps (same pitch/offset as C3) connect to them by same-net overlap; a via-connect has nothing to via.
# Alignment: pitch 8 offset 2, right-column macro origin x=1688=8*211 -> both columns hit. If pdngen
# objects, the Mesh floorplan fails in ~1 min and this is the place to iterate.
set macro_names {}

# Offset = the macro origin (8.1um) + the offset the macro's OWN grid used (2.0um), so the
# parent's Metal 9 straps land exactly on the macros' Metal 9 power pins, which is the only way
# they connect: same layer, no via possible. With the flow's plain 2.0 offset and a macro placed
# at 8.1, every pin misses its strap (measured: 4 of 642 VDD pin shapes contacted, 0 of 642 VSS,
# and 4 places where the parent's VDD strap sat on the macro's VSS pin).

# The core grid's straps are cut at every macro boundary (that is what pdngen does over a macro),
# so they stop 1.7um short of the macros' Metal 9 power pins and the two grids never touch. Give the
# macros their own grid that redraws the SAME strap pattern across them, in the macro's own frame
# and with the macro's own 2.0um offset, so each strap lands exactly on the pin beneath it. Contact
# is by same-layer overlap; there is no layer above Metal 9 to via from.
foreach macro [find_macros] { dict set macro_names [[$macro getMaster] getName] 1 }
set macro_names [dict keys $macro_names]
define_pdn_grid -macro -cells $macro_names -halo "0 0 0 0" -voltage_domains {CORE} -name MacroM9
add_pdn_stripe -grid {MacroM9} -layer {M9} -width {0.400} -spacing {0.20} -pitch {8.0} -offset {2.0} -extend_to_boundary
