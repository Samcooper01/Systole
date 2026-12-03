# Ring-less macro-aware PDN for a cluster of abutting systolic tiles (4x4 PEs, and up).
# Same as the ASAP7 BLOCKS strategy but WITHOUT the perimeter power ring: these clusters
# abut in a larger array, so their perimeter must stay free for the boundary signal pins.
# The M5/M6 ring wrapped the perimeter and blocked the boundary-facing edge pins of the
# outer-ring tiles (DRT-0073 on the left-column in_a pins). Straps extend to the die
# boundary instead of to a ring. The per-macro ElementGrid still connects every PE's power.
source $::env(SCRIPTS_DIR)/util.tcl

add_global_connection -net {VDD} -inst_pattern {.*} -pin_pattern {^VDD$} -power
add_global_connection -net {VSS} -inst_pattern {.*} -pin_pattern {^VSS$} -ground
set_voltage_domain -name {CORE} -power {VDD} -ground {VSS}

# Standard-cell grid: follow-pin rails + M5/M6 straps, NO ring.
define_pdn_grid -name {top} -voltage_domains {CORE} -pins {M6}
add_pdn_stripe -grid {top} -layer {M1} -width {0.018} -pitch {0.54} -offset {0} -followpins
add_pdn_stripe -grid {top} -layer {M2} -width {0.018} -pitch {0.54} -offset {0} -followpins
add_pdn_stripe -grid {top} -layer {M5} -width {0.12} -spacing {0.072} -pitch {2.16} \
  -offset {1.50} -extend_to_boundary
add_pdn_stripe -grid {top} -layer {M6} -width {0.288} -spacing {0.096} -pitch {4.32} \
  -offset {1.504} -extend_to_boundary
add_pdn_connect -grid {top} -layers {M1 M2}
add_pdn_connect -grid {top} -layers {M2 M5}
add_pdn_connect -grid {top} -layers {M5 M6}

# Per-macro ElementGrid: connect each PE macro's power pins. The halo keeps the PDN off the
# macro pin regions so it does not block pin access.
set macro_names {}
foreach macro [find_macros] {
  set macro_name [[$macro getMaster] getName]
  dict set macro_names $macro_name 1
}
set macro_names [dict keys $macro_names]
set halo_x $::env(MACRO_ROWS_HALO_X)
set halo_y $::env(MACRO_ROWS_HALO_Y)
define_pdn_grid -macro -cells $macro_names \
  -halo "$halo_x $halo_y $halo_x $halo_y" \
  -voltage_domains {CORE} -name ElementGrid
add_pdn_connect -grid {ElementGrid} -layers {M5 M6}
