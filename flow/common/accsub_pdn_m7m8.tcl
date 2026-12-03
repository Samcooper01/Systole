# Power grid for the AccumulatorSubsystem MACRO (patch 0010): the platform's standard-cell grid
# (Metal 1/2 rails, Metal 5/6 straps, the FakeRAM banks' Metal 4 pins picked up by the Metal 5
# straps that cross them) plus Metal 7 (vertical) and Metal 8 (horizontal) straps, and the block's
# power PINS on Metal 8. The macro's signals stop at Metal 7, so a parent whose straps live on
# Metal 8 / Metal 9 can contact these pins from above (the C2 -> C3 -> Mesh idiom): capped at
# Metal 6 the block overflowed global routing (GRT-0116 at 30 percent), and with Metal 6 pins under
# Metal 7 signals no parent grid could bridge to them (PDN-0006 / PDN-0233).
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

# the FakeRAM bank macros: Metal 4 pins picked up by the Metal 5 straps crossing them
define_pdn_grid -name {BankGrid} -voltage_domains {CORE} -macro -cells {mem_0_bank_ext_phys} \
  -orient {R0 R180 MX MY R90 R270 MXR90 MYR90} -halo {2.0 2.0 2.0 2.0}
add_pdn_connect -grid {BankGrid} -layers {M4 M5}
