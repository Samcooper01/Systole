# Rewrite a block's abstract LEF with DETAILED obstructions (tracing real metal),
# undoing ORFS's -bloat_occupied_layers blanket so a parent router can reach pins on
# lower metal layers. Run right after ORFS generate_abstract, with WORK = block folder:
#   WORK=<block> openroad -exit detailed_abstract.tcl
#
# ALSO: grow each io_* signal pin from a single-track edge STUB into a real LANDING
# PAD. The hardened PE leaves its io_out_*/io_in_* pins as ~24 nm x 84 nm slivers on
# the macro boundary; a parent router tiling 256 of them cannot always land a via on
# such a target (DRT-0255). We widen each pin LATERALLY (perpendicular to its escape
# direction, giving several candidate tracks) plus a small inward extension for via
# depth, staying clear of the escape direction and clipped to the macro outline.
set odb    [lindex [glob $::env(WORK)/results/asap7/*/base/6_final.odb] 0]
read_db    $odb
set block  [ord::get_db_block]
set dbu    [[ord::get_db_tech] getDbUnitsPerMicron]

# macro outline (clip pads to this)
set bb   [$block getBBox]
set bxmn [$bb xMin] ; set bymn [$bb yMin] ; set bxmx [$bb xMax] ; set bymx [$bb yMax]

# io_in and io_out b-pins are INTERLEAVED on the same edge only ~0.144 um apart, so the
# pad must be just VIA-SIZED (landable) without crowding the neighbor stub. 0.036 um/side
# -> ~0.10 um pad, leaving ~0.08 um clearance to the un-grown neighbor.
# lateral half-growth (perpendicular to the escape) is configurable: the accumulator subsystem's pins
# sit two tracks (0.096 um) apart, so its default 0.036 pads abut the neighbour's; it exports with
# ABSTRACT_PAD_LAT = 0.024 (pads 0.072 um, 0.024 um apart).
set lat_um [expr {[info exists ::env(ABSTRACT_PAD_LAT)] ? $::env(ABSTRACT_PAD_LAT) : 0.036}]
set LAT  [expr {round($lat_um * $dbu)}] ;# lateral half-growth (perp. to escape) - via-sized
set INW  [expr {round(0.080 * $dbu)}] ;# inward extension for via landing depth
set EDGE [expr {round(0.250 * $dbu)}] ;# "near an edge" tolerance for escape-side detection

proc clip {v lo hi} { return [expr {$v < $lo ? $lo : ($v > $hi ? $hi : $v)}] }

set grown 0
foreach bterm [$block getBTerms] {
  set nm [$bterm getName]
  # Grow ONLY the io_out_* passthrough pins - those are the tiny edge stubs that failed
  # detailed route (DRT-0255). The io_in_* pins already had clean access at global route;
  # growing them pushed their pads into internal metal and BROKE access (DRT-0073), so
  # leave every input pin at its original geometry.
  # ALSO grow the bare `clock` stub: a 0.024 x 0.084 um Metal 5 sliver at the PE bottom edge,
  # 0.3 um from io_in_b[0]; both failed access together (DRT-0073) when placement was unlucky.
  # Systole (patch 0010): which pins to grow is configurable. The systolic cells grow only their
  # io_out_* stubs and clock (the io_in_* pads pushed into internal metal, see above); a block whose
  # ports carry generated names (the AccumulatorSubsystem: 17k Yosys-named slivers on Metal 4 / 5,
  # every one of them refused by the parent's pin-access check, DRT-0073) sets
  # ABSTRACT_GROW_PINS to "*" in its export environment.
  set grow_pats [expr {[info exists ::env(ABSTRACT_GROW_PINS)] ? $::env(ABSTRACT_GROW_PINS) : "io_out_* clock"}]
  set want 0
  foreach gp $grow_pats { if {[string match $gp $nm]} { set want 1; break } }
  if {!$want} { continue }
  if {[$bterm getSigType] ne "SIGNAL"} { continue }
  foreach bpin [$bterm getBPins] {
    foreach box [$bpin getBoxes] {
      set L  [$box getTechLayer]
      set x1 [$box xMin] ; set y1 [$box yMin] ; set x2 [$box xMax] ; set y2 [$box yMax]
      # which macro edge is this stub on? escape is toward that edge; widen the OTHER axis.
      set nearL [expr {$x1 - $bxmn < $EDGE}] ; set nearR [expr {$bxmx - $x2 < $EDGE}]
      set nearB [expr {$y1 - $bymn < $EDGE}] ; set nearT [expr {$bymx - $y2 < $EDGE}]
      if {$nearT || $nearB} {
        # vertical escape (top/bottom): widen in X, extend inward in Y
        set nx1 [clip [expr {$x1 - $LAT}] $bxmn $bxmx]
        set nx2 [clip [expr {$x2 + $LAT}] $bxmn $bxmx]
        set ny1 [expr {$nearT ? [clip [expr {$y1 - $INW}] $bymn $bymx] : $y1}]
        set ny2 [expr {$nearB ? [clip [expr {$y2 + $INW}] $bymn $bymx] : $y2}]
      } else {
        # horizontal escape (left/right): widen in Y, extend inward in X
        set ny1 [clip [expr {$y1 - $LAT}] $bymn $bymx]
        set ny2 [clip [expr {$y2 + $LAT}] $bymn $bymx]
        set nx1 [expr {$nearR ? [clip [expr {$x1 - $INW}] $bxmn $bxmx] : $x1}]
        set nx2 [expr {$nearL ? [clip [expr {$x2 + $INW}] $bxmn $bxmx] : $x2}]
      }
      odb::dbBox_create $bpin $L $nx1 $ny1 $nx2 $ny2
      incr grown
    }
  }
}
puts "detailed_abstract: grew $grown io-pin boxes into landing pads (lat [expr {$LAT*1.0/$dbu}] um, inward [expr {$INW*1.0/$dbu}] um)"

set design [$block getName]
set outlef [file join [file dirname $odb] $design.lef]
write_abstract_lef $outlef
puts "detailed_abstract: rewrote $outlef with detailed obstructions + pin landing pads"
