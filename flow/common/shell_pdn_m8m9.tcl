# Power grid for the Scratchpad SHELL (patch 0010) over the AccumulatorSubsystem macro, which
# routes signals up to Metal 7 and exposes its power PINS on Metal 8 (its own straps, pitch 8.0,
# offset 2.0, width 0.400, spacing 0.20: accsub_pdn_m7m8.tcl), next to FakeRAM SRAM macros whose
# power pins are on Metal 4 (obstructions on Metal 1 to 4 only).
#
# The shell's straps: Metal 8 (horizontal) and Metal 9 (vertical) above the macro's signal layers,
# the Mesh idiom. The Metal 8 straps use the SAME pitch, offset, width and spacing as the macro's
# Metal 8 pins, and the macro is placed by hand with its origin on the strap pitch (macro_place.tcl),
# so the shell's Metal 8 straps land exactly on the macro's Metal 8 pins: same-net, same-layer
# overlap is the contact (mesh_pdn_m9_aligned.tcl: with a mismatched offset 4 of 642 pins touched).
# The Metal 9 straps cross the macro's Metal 8 pins too and via down onto them (AccGrid), a second,
# alignment-independent contact. The standard cells and the FakeRAM macros are served by the
# platform's Metal 5 / Metal 6 straps, connected up through Metal 7 to Metal 8 outside the macro.
# Layer ladder: FakeRAM M4 -> shell M5/M6 -> M7 -> M8/M9 (pins M9); AccumulatorSubsystem M8 -> M8/M9.
source $::env(SCRIPTS_DIR)/util.tcl

add_global_connection -net {VDD} -inst_pattern {.*} -pin_pattern {^VDD$} -power
add_global_connection -net {VSS} -inst_pattern {.*} -pin_pattern {^VSS$} -ground
global_connect
set_voltage_domain -name {CORE} -power {VDD} -ground {VSS}

define_pdn_grid -name {top} -voltage_domains {CORE} -pins {M9}
add_pdn_stripe -grid {top} -layer {M1} -width {0.018} -pitch {0.54} -offset {0} -followpins
add_pdn_stripe -grid {top} -layer {M2} -width {0.018} -pitch {0.54} -offset {0} -followpins
add_pdn_stripe -grid {top} -layer {M5} -width {0.12}  -spacing {0.072} -pitch {5.4} -offset {0.300}
add_pdn_stripe -grid {top} -layer {M6} -width {0.288} -spacing {0.096} -pitch {5.4} -offset {0.513}
add_pdn_stripe -grid {top} -layer {M7} -width {0.416} -spacing {0.20}  -pitch {8.0} -offset {2.0} -extend_to_boundary
add_pdn_stripe -grid {top} -layer {M8} -width {0.400} -spacing {0.20}  -pitch {8.0} -offset {2.0} -extend_to_boundary
add_pdn_stripe -grid {top} -layer {M9} -width {0.400} -spacing {0.20}  -pitch {8.0} -offset {2.0} -extend_to_boundary
add_pdn_connect -grid {top} -layers {M1 M2}
add_pdn_connect -grid {top} -layers {M2 M5}
add_pdn_connect -grid {top} -layers {M5 M6}
add_pdn_connect -grid {top} -layers {M6 M7}
add_pdn_connect -grid {top} -layers {M7 M8}
add_pdn_connect -grid {top} -layers {M8 M9}

# the FakeRAM SRAM macros: Metal 4 pins picked up by the Metal 5 straps crossing them
define_pdn_grid -name {SramGrid} -voltage_domains {CORE} -macro -cells {mem_ext_phys} \
  -orient {R0 R180 MX MY R90 R270 MXR90 MYR90} -halo {1.0 1.0 1.0 1.0}
add_pdn_connect -grid {SramGrid} -layers {M4 M5}

# the accumulator macro: its Metal 8 pins under the shell's Metal 9 straps
define_pdn_grid -name {AccGrid} -voltage_domains {CORE} -macro -cells {AccumulatorSubsystem} \
  -halo {1.0 1.0 1.0 1.0}
add_pdn_connect -grid {AccGrid} -layers {M8 M9}
