# Ring-less block PDN for the systolic tiles (PE, cluster, ...). Identical to the standard ASAP7
# BLOCK strategy EXCEPT the perimeter power ring is removed. These blocks abut in a regular array,
# so the perimeter must stay free for the abutment signal pins (a on M4, vertical on M5). The
# M4/M5 ring sat right over the edge pins and blocked the parent's access to them (DRT-0073). The
# INTERIOR M5 straps (offset 1.5 um, pitch ~3 um) are well clear of the edge pins at x~0, so
# dropping just the ring exposes the edge pins while still powering every cell.
source $::env(SCRIPTS_DIR)/util.tcl

add_global_connection -net {VDD} -inst_pattern {.*} -pin_pattern {^VDD$} -power
add_global_connection -net {VSS} -inst_pattern {.*} -pin_pattern {^VSS$} -ground
set_voltage_domain -name {CORE} -power {VDD} -ground {VSS}

# Power pins exposed on M5 (the straps). No ring.
define_pdn_grid -name {top} -voltage_domains {CORE} -pins {M5}

# Follow-pin rails power the standard-cell rows.
add_pdn_stripe -grid {top} -layer {M1} -width {0.018} -pitch {0.54} -offset {0} -followpins
add_pdn_stripe -grid {top} -layer {M2} -width {0.018} -pitch {0.54} -offset {0} -followpins

# Interior M5 vertical straps distribute power. NO perimeter ring.
add_pdn_stripe -grid {top} -layer {M5} -width {0.12} -spacing {0.072} -pitch {2.976} -offset {1.5}

add_pdn_connect -grid {top} -layers {M1 M2}
add_pdn_connect -grid {top} -layers {M2 M5}
