# Wide-wire non-default rule for the vertical systolic abutment nets.
#
# Why: the detailed router bridges the channel between two Processing Elements with a
# minimum-width (0.024 micrometer) Metal 5 wire, but the Processing Element pin pads are
# wider (0.096 micrometer input, 0.168 micrometer output), all centered on the same track.
# The concentric width changes (wide pad, narrow wire, medium pad) form stepped,
# non-rectangular Metal 5 shapes that violate the ASAP7 rectangle-only rule at every
# vertical abutment. Routing these nets at the pad width makes the wire subsume both pads
# into one continuous rectangle, so the union is a single rectangle and the rule is met.
#
# Applied only to the internal vertical families (b, partial sum, control, id, last, valid);
# the horizontal Metal 4 `a` nets already form clean rectangles and are left at default.
# Sourced at PRE_GLOBAL_ROUTE so both global and detailed routing honor the width.

set block [ord::get_db_block]
set tech [ord::get_db_tech]
set dbu [$tech getDbUnitsPerMicron]

set ndr [odb::dbTechNonDefaultRule_create $block "WIDE_ABUT_M5"]
set wide [expr { round(0.168 * $dbu) }]
foreach ln {M5} {
  set layer [$tech findLayer $ln]
  set lr [odb::dbTechLayerRule_create $ndr $layer]
  $lr setWidth $wide
}

# internal vertical abutment wires from gen_cluster.py:
#   b_<r>_<c>, cc_<r>_<c> (partial sum), csh_ (control shift), cdf_/cpr_ (control),
#   id_<r>_<c>, la_ (last), va_ (valid)
set pat {^(b_|cc_|csh_|cdf_|cpr_|id_|la_|va_)}
set n 0
foreach net [$block getNets] {
  if { [regexp $pat [$net getName]] } {
    $net setNonDefaultRule $ndr
    incr n
  }
}
puts "WIDE_ABUT_M5: Metal 5 width [expr {$wide / double($dbu)}]um assigned to $n vertical abutment nets"
