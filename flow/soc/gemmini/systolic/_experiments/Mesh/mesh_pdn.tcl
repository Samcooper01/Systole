# Custom PDN for the Mesh: the 64 Tile macros block M1-M7 (real routing) with VDD/VSS pins on
# M6, so the ONLY layers free over the tiles are M8/M9. Put the global power mesh there and
# drop down to the tile M6 pins through the channels (where M3-M7 are free).
source $::env(SCRIPTS_DIR)/util.tcl

add_global_connection -net {VDD} -inst_pattern {.*} -pin_pattern {^VDD$} -power
add_global_connection -net {VSS} -inst_pattern {.*} -pin_pattern {^VSS$} -ground
set_voltage_domain -name {CORE} -power {VDD} -ground {VSS}

# Core grid: followpin rails on M1/M2 (in the std-cell rows between tiles), global straps on
# M8 (horizontal) + M9 (vertical) which are free over the tiles. Ring on M8/M9.
define_pdn_grid -name {top} -voltage_domains {CORE} -pins {M9}
add_pdn_stripe -grid {top} -layer {M1} -width {0.018} -pitch {0.54} -offset {0} -followpins
add_pdn_stripe -grid {top} -layer {M2} -width {0.018} -pitch {0.54} -offset {0} -followpins
# Small M5/M6 core ring at the die edge (fits the tight margin): closes the boundary so the edge
# followpin rows and M6 straps connect, instead of being left as unrepairable channels.
add_pdn_ring   -grid {top} -layers {M5 M6} -widths {0.504 0.544} -spacings {0.096} -core_offset {0.504}
# M6 core straps: PDN auto-cuts them around the macros, so they run only in the channels, where
# they abut the tiles' M6 power pins at the tile edges (delivering power laterally, no M7 needed).
add_pdn_stripe -grid {top} -layer {M6} -width {0.288} -pitch {4.0} -offset {1.0} -extend_to_boundary
# Global M8/M9 mesh over everything (the only layers free above the tiles).
add_pdn_stripe -grid {top} -layer {M8} -width {1.0} -pitch {20.0} -offset {5.0}
add_pdn_stripe -grid {top} -layer {M9} -width {1.0} -pitch {20.0} -offset {5.0}
# Connect chain. M2->M6 and M6->M8 via stacks form only where the intermediate layers are free,
# i.e. in the channels (over a tile, M3-M7 are blocked, so no via is attempted there).
add_pdn_connect -grid {top} -layers {M1 M2}
add_pdn_connect -grid {top} -layers {M2 M5}
add_pdn_connect -grid {top} -layers {M5 M6}
add_pdn_connect -grid {top} -layers {M6 M8}
add_pdn_connect -grid {top} -layers {M8 M9}
# The tiles' M6 pins tie into the M6 core straps by abutment in the channels, so no separate
# macro grid (which would try to via M6->M8 over the tile body and hit the M7 obstruction).
