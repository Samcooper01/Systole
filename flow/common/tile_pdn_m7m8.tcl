# Ring-less macro-aware PDN for a level whose macros expose Metal 6 power pins (the C1
# cluster). Straps live entirely ABOVE the macro's layers: Metal 7 (vertical) + Metal 8
# (horizontal), so no C2-level strap ever shares a layer with a macro's signal pins (a Metal 5
# strap in the same column as a C1 Metal 5 pin blocked pin access: DRT-0073) or with the
# macro's own Metal 6 power. The per-macro grid connects the macro's Metal 6 pins up to Metal 7.
# Layer ladder: PE M5 -> C1 M5/M6 -> C2 M7/M8 (pins M8) -> C3 M8/M9 -> Mesh M9.
source $::env(SCRIPTS_DIR)/util.tcl
add_global_connection -net {VDD} -inst_pattern {.*} -pin_pattern {^VDD$} -power
add_global_connection -net {VSS} -inst_pattern {.*} -pin_pattern {^VSS$} -ground
set_voltage_domain -name {CORE} -power {VDD} -ground {VSS}
define_pdn_grid -name {top} -voltage_domains {CORE} -pins {M8}
add_pdn_stripe -grid {top} -layer {M1} -width {0.018} -pitch {0.54} -offset {0} -followpins
add_pdn_stripe -grid {top} -layer {M2} -width {0.018} -pitch {0.54} -offset {0} -followpins
add_pdn_stripe -grid {top} -layer {M7} -width {0.416} -spacing {0.20} -pitch {8.0} -offset {2.0} -extend_to_boundary
add_pdn_stripe -grid {top} -layer {M8} -width {0.400} -spacing {0.20} -pitch {8.0} -offset {2.0} -extend_to_boundary
add_pdn_connect -grid {top} -layers {M1 M2}
add_pdn_connect -grid {top} -layers {M2 M7}
add_pdn_connect -grid {top} -layers {M7 M8}
set macro_names {}
foreach macro [find_macros] { dict set macro_names [[$macro getMaster] getName] 1 }
set macro_names [dict keys $macro_names]
set halo_x $::env(MACRO_ROWS_HALO_X) ; set halo_y $::env(MACRO_ROWS_HALO_Y)
define_pdn_grid -macro -cells $macro_names -halo "$halo_x $halo_y $halo_x $halo_y" -voltage_domains {CORE} -name ElementGrid
add_pdn_connect -grid {ElementGrid} -layers {M6 M7}
