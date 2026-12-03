# Ring-less macro-aware PDN for the Scratchpad SHELL (patch 0010): a level whose big macro
# (AccumulatorSubsystem) exposes Metal 6 power pins and is routed up to Metal 6, next to FakeRAM
# SRAM macros whose power pins are on Metal 4.
#
# Straps for the standard cells and the big macro live ABOVE that macro's layers: Metal 7
# (vertical) and Metal 8 (horizontal), the C1 -> C2 idiom (tile_pdn_m7m8.tcl). A per-macro grid
# connects the macro's Metal 6 power pins up to the Metal 7 straps. The FakeRAM macros obstruct
# only Metal 1 to 4, so the platform's Metal 5 / Metal 6 straps cross them and a Metal 4 to 5
# connection in their own grid picks up their pins, exactly as the platform's default grid does.
# Layer ladder here: FakeRAM M4 -> shell M5/M6 -> M7/M8 (pins M8); AccumulatorSubsystem M6 -> M7.
source $::env(SCRIPTS_DIR)/util.tcl

add_global_connection -net {VDD} -inst_pattern {.*} -pin_pattern {^VDD$} -power
add_global_connection -net {VSS} -inst_pattern {.*} -pin_pattern {^VSS$} -ground
global_connect
set_voltage_domain -name {CORE} -power {VDD} -ground {VSS}

define_pdn_grid -name {top} -voltage_domains {CORE} -pins {M8}
add_pdn_stripe -grid {top} -layer {M1} -width {0.018} -pitch {0.54} -offset {0} -followpins
add_pdn_stripe -grid {top} -layer {M2} -width {0.018} -pitch {0.54} -offset {0} -followpins
add_pdn_stripe -grid {top} -layer {M5} -width {0.12}  -spacing {0.072} -pitch {5.4} -offset {0.300}
add_pdn_stripe -grid {top} -layer {M6} -width {0.288} -spacing {0.096} -pitch {5.4} -offset {0.513}
add_pdn_stripe -grid {top} -layer {M7} -width {0.416} -spacing {0.20}  -pitch {8.0} -offset {2.0} -extend_to_boundary
add_pdn_stripe -grid {top} -layer {M8} -width {0.400} -spacing {0.20}  -pitch {8.0} -offset {2.0} -extend_to_boundary
add_pdn_connect -grid {top} -layers {M1 M2}
add_pdn_connect -grid {top} -layers {M2 M5}
add_pdn_connect -grid {top} -layers {M5 M6}
add_pdn_connect -grid {top} -layers {M6 M7}
add_pdn_connect -grid {top} -layers {M7 M8}

# the FakeRAM SRAM macros: Metal 4 pins picked up by the Metal 5 straps crossing them
define_pdn_grid -name {SramGrid} -voltage_domains {CORE} -macro -cells {mem_ext_phys} \
  -orient {R0 R180 MX MY R90 R270 MXR90 MYR90} -halo {2.0 2.0 2.0 2.0}
add_pdn_connect -grid {SramGrid} -layers {M4 M5}

# the accumulator macro: Metal 6 power pins up to the Metal 7 straps
set halo_x $::env(MACRO_ROWS_HALO_X) ; set halo_y $::env(MACRO_ROWS_HALO_Y)
define_pdn_grid -name {AccGrid} -voltage_domains {CORE} -macro -cells {AccumulatorSubsystem} \
  -halo "$halo_x $halo_y $halo_x $halo_y"
add_pdn_connect -grid {AccGrid} -layers {M6 M7}
