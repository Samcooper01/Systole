# Build a structurally balanced H-tree to the macro clock pins, instead of letting clock-tree
# synthesis grow one.
#
# Why: at the 64x64 the automatic tree delivers the clock to two ADJACENT macros 286 ps apart
# (blk_0_0 at 1113 ps, blk_1_0 at 827 ps) on a 1349 ps period, and every clock-tree-synthesis knob
# produces the identical tree (15 buffers, 341.7 ps estimated skew, whether the sinks are clustered
# in pairs, in quadrants, or not at all). Skew converts into period roughly one for one, so this is
# the largest remaining term at the top of the ladder.
#
# Each sink gets its OWN leaf buffer by default: a macro's clock pin presents the capacitance of
# that macro's entire internal tree, so one buffer driving four of them is slower than the whole
# automatic tree (measured: 4.4 ns insertion with a fanout-of-four leaf, against 1.1 ns).
#
# A regular grid of identical macros is the one case where a hand-built tree beats a grown one:
# split the sink set in half, then in half again, put a buffer at each branch point, and every
# root-to-sink path is identical by construction. Long branches get repeater chains, with the SAME
# number of repeaters in both halves of every split, so the balance survives the buffering.
#
# Usage: htree_build ?port? ?repeater_pitch_um?   (call before clock-tree synthesis)

proc htree_buffer_master {} {
  set db [ord::get_db]
  set vt $::env(PRIMARY_VT_TAG)
  foreach cand [list BUFx24_ASAP7_75t_$vt BUFx16f_ASAP7_75t_$vt BUFx12f_ASAP7_75t_$vt] {
    foreach lib [$db getLibs] {
      set m [$lib findMaster $cand]
      if { $m ne "NULL" } { return $m }
    }
  }
  error "htree: no buffer master found for threshold flavour $vt"
}

# Collect the placement row SEGMENTS once. These are the legal space, exactly.
#
# Why segments and not "anywhere outside a macro": the floorplan cuts each row around the macros it
# crosses, so a 1700um die with a 4x4 macro array has 6288 distinct row heights and 30960 segments,
# and those segments are the only places a standard cell may legally sit. Pushing a buffer out of a
# macro is not sufficient. The leaf buffer for blk_0_0 sits on a clock pin at y = 2.138, the macro
# starts at y = 2.016, and the nearest edge is 0.122um below it; leaving by that edge with any pad
# at all lands under y = 1.08, which is the lowest row origin on the die. The cell is then off the
# rows entirely and detailed placement fails with DPL-0036, naming it.
proc htree_init_sites {block} {
  set ::htree_seg {}
  foreach row [$block getRows] {
    set b [$row getBBox]
    lappend ::htree_seg [list [$b yMin] [$b xMin] [$b xMax]]
  }
  set ::htree_site [[[lindex [$block getRows] 0] getSite] getWidth]
}

# Nearest legal origin for a cell of the given width, measured from the point we WANT it at.
# Manhattan distance to the segment, with x clamped so the whole cell stays inside it and snapped
# to the site grid. Ties do not matter; being on a row does.
proc htree_site_near {tx ty w} {
  set best -1
  set bx 0 ; set by 0 ; set bx0 0
  foreach s $::htree_seg {
    lassign $s y x0 x1
    if { $x1 - $x0 < $w } { continue }
    set hi [expr {$x1 - $w}]
    set x [expr {$tx < $x0 ? $x0 : ($tx > $hi ? $hi : $tx)}]
    set d [expr {abs($x - $tx) + abs($y - $ty)}]
    if { $best < 0 || $d < $best } {
      set best $d ; set bx $x ; set by $y ; set bx0 $x0
    }
  }
  if { $best < 0 } { error "htree: no placement row segment wide enough for a clock buffer" }
  # Snap to the site grid measured from the SEGMENT's own start, not from zero: the core area does
  # not begin on a site boundary here (it starts at 1um, the site is 0.054um), so snapping against
  # the origin would land the cell between sites.
  set bx [expr {$bx0 + (($bx - $bx0) / $::htree_site) * $::htree_site}]
  return [list $bx $by $best]
}

# Nearest legal origin for a BRANCH point, chosen to keep its two legs EQUAL rather than to sit
# close to the ideal midpoint.
#
# A midpoint is equidistant from its two children by construction, which is the whole point of an
# H-tree. But the midpoint is usually inside a macro, and the snap that rescues it onto a legal row
# does not move it symmetrically: if the nearest free row happens to lie beside one child, the
# branch point lands almost on top of that child. Measured on the 64x64 with the midpoint fix in
# place: 4 of 15 branch points had legs more than 5 percent apart and the worst pair was 5.4um
# against 416.6um, a 77x imbalance, on a tree whose construction was correct.
#
# So the snap optimises the property the tree is built for. Imbalance dominates the cost; total
# length breaks ties, because a balanced pair of long legs still delivers the clock at the same
# time to both children while a short unbalanced pair does not.
proc htree_site_balanced {ax ay bx by w} {
  set best -1 ; set bx0 0 ; set bsx 0 ; set bsy 0
  foreach s $::htree_seg {
    lassign $s y x0 x1
    if { $x1 - $x0 < $w } { continue }
    set hi [expr {$x1 - $w}]
    # The best x on this row for balance is the one nearest the midpoint of the two children,
    # clamped into the segment; imbalance grows monotonically as x leaves that point.
    set tx [expr {($ax + $bx) / 2}]
    set x [expr {$tx < $x0 ? $x0 : ($tx > $hi ? $hi : $tx)}]
    set d1 [expr {abs($x - $ax) + abs($y - $ay)}]
    set d2 [expr {abs($x - $bx) + abs($y - $by)}]
    set imb [expr {abs($d1 - $d2)}]
    set len [expr {$d1 > $d2 ? $d1 : $d2}]
    set cost [expr {$imb * 16 + $len}]
    if { $best < 0 || $cost < $best } {
      set best $cost ; set bsx $x ; set bsy $y ; set bx0 $x0
    }
  }
  if { $best < 0 } { error "htree: no placement row segment wide enough for a clock buffer" }
  set bsx [expr {$bx0 + (($bsx - $bx0) / $::htree_site) * $::htree_site}]
  return [list $bsx $bsy]
}

# One buffer instance as near (x,y) as a legal site allows, driving a fresh net.
# Returns {input_iterm output_net actual_x actual_y}: the caller needs where the buffer ACTUALLY
# went, not where it was asked for, or the repeater spacing on the branch above it is computed
# against a location nothing sits at.
proc htree_cell {block master x y} {
  incr ::htree_count
  lassign [htree_site_near $x $y [$master getWidth]] lx ly moved
  if { $moved > 0 } {
    incr ::htree_moved
    if { $moved > $::htree_worst } { set ::htree_worst $moved }
  }
  set inst [odb::dbInst_create $block $master "htree_buf_$::htree_count"]
  $inst setLocation $lx $ly
  $inst setPlacementStatus PLACED
  # Tell clock-tree synthesis this net is already buffered, so it leaves the tree alone.
  #
  # It recognises a finished clock net by finding an instance that is both a known clock buffer
  # master and marked as source type TIMING (TritonCTS.cpp: `isTimingBuffer`), and then reports
  # CTS-0105 / CTS-0110 and skips the net. Without the mark, synthesis and the post-synthesis
  # resizer add their OWN buffers on top of a hand-built tree and place them over macros, and the
  # stage dies in the legalizer naming those additions (clkbuf_*_htree_net_*, wire77*) rather than
  # anything this script created. Marking is cheaper and safer than dont-touch, which survives the
  # stage but makes a later step error with ODB-0370.
  $inst setSourceType "TIMING"
  set net [odb::dbNet_create $block "htree_net_$::htree_count"]
  $net setSigType CLOCK
  odb::dbITerm_connect [$inst findITerm Y] $net
  return [list [$inst findITerm A] $net $lx $ly]
}

# Repeater chain from `net` at (x0,y0) to a sink point (x1,y1); returns the final net.
# `k` repeaters are used whatever the distance, so sibling branches stay matched.
proc htree_link {block master net x0 y0 x1 y1 k} {
  for {set i 1} {$i <= $k} {incr i} {
    set fx [expr {$x0 + ($x1 - $x0) * $i / ($k + 1)}]
    set fy [expr {$y0 + ($y1 - $y0) * $i / ($k + 1)}]
    lassign [htree_cell $block $master $fx $fy] in out
    odb::dbITerm_connect $in $net
    set net $out
  }
  return $net
}

# Recursive split. Returns the input iterm of the subtree's root buffer, and its location, as
# {iterm x y}.
proc htree_split {block master sinks pitch {leaf 1}} {
  set n [llength $sinks]

  # A leaf buffer goes at the centre of the handful of sinks it drives.
  if { $n <= $leaf } {
    set cx 0 ; set cy 0
    foreach s $sinks { set cx [expr {$cx + [lindex $s 1]}] ; set cy [expr {$cy + [lindex $s 2]}] }
    lassign [htree_cell $block $master [expr {$cx / $n}] [expr {$cy / $n}]] my_in my_net px py
    foreach s $sinks {
      set it [lindex $s 0]
      odb::dbITerm_disconnect $it
      odb::dbITerm_connect $it $my_net
    }
    return [list $my_in $px $py]
  }

  # Split along the longer axis so both halves stay compact.
  set xs {} ; set ys {}
  foreach s $sinks { lappend xs [lindex $s 1] ; lappend ys [lindex $s 2] }
  set xr [expr {[lindex [lsort -integer $xs] end] - [lindex [lsort -integer $xs] 0]}]
  set yr [expr {[lindex [lsort -integer $ys] end] - [lindex [lsort -integer $ys] 0]}]
  set idx [expr {$xr >= $yr ? 1 : 2}]
  set sorted [lsort -integer -index $idx $sinks]
  set half [expr {$n / 2}]
  set halves [list [lrange $sorted 0 [expr {$half - 1}]] [lrange $sorted $half end]]

  # Build BOTH children first, then put this branch point at the MIDPOINT OF THE CHILDREN.
  #
  # This is the whole trick of an H-tree and the thing the first version got wrong. It placed each
  # branch buffer at the centroid of all the sinks below it, which is not the same point: the
  # centroid is pulled toward whichever half holds more sinks or sits further out. From the
  # midpoint, the two legs are equal by construction, because a midpoint is equidistant from its
  # two children in Manhattan distance as well as Euclidean.
  #
  # On the 64x64's symmetric 4x4 grid the two points nearly coincided and the centroid version
  # measured 32.8 ps of skew, so the bug stayed hidden. On the 128x128 it did not: the four macro
  # clock pins all sit low on their macros, the root's centroid landed at x=1301 while its two
  # children were at x=19 and x=1739, and the legs came out 1282 um and 438 um. That is a 3x
  # imbalance at the top of the tree, and it routed to 1435 ps of skew against 43.8 ps estimated.
  #
  # The midpoint is also robust to the legal-site snap that follows it, as long as the children are
  # symmetric about it: the snap moves the branch point off the midpoint, but it moves it away from
  # both children by the same amount.
  set kids {}
  foreach grp $halves { lappend kids [htree_split $block $master $grp $pitch $leaf] }
  set c1 [lindex $kids 0] ; set c2 [lindex $kids 1]
  lassign [htree_site_balanced [lindex $c1 1] [lindex $c1 2] \
                               [lindex $c2 1] [lindex $c2 2] [$master getWidth]] mx my
  lassign [htree_cell $block $master $mx $my] my_in my_net px py

  # One repeater count for both legs, from the longer one, so buffering cannot reintroduce the
  # imbalance the midpoint just removed.
  set maxd 0
  set pair {}
  foreach kid $kids {
    set d [expr {abs([lindex $kid 1] - $px) + abs([lindex $kid 2] - $py)}]
    if { $d > $maxd } { set maxd $d }
    lappend pair $d
  }
  # Record the PAIR, not the individual legs. Legs at different levels of the tree are different
  # lengths by design; the property that decides skew is whether the two legs leaving the SAME
  # branch point match. Reporting a global shortest-to-longest ratio measures the tree's depth, not
  # its balance, and would call a perfect tree imbalanced.
  lappend ::htree_pairs $pair
  set k [expr {int($maxd / $pitch)}]
  foreach kid $kids {
    set leg [htree_link $block $master $my_net $px $py [lindex $kid 1] [lindex $kid 2] $k]
    odb::dbITerm_connect [lindex $kid 0] $leg
  }
  return [list $my_in $px $py]
}

proc htree_build {{port_name clock} {pitch_um 120} {leaf 1}} {
  set block [ord::get_db_block]
  set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
  set pitch [expr {$pitch_um * $dbu}]
  set sinks {}
  foreach inst [$block getInsts] {
    if { ![[$inst getMaster] isBlock] } { continue }
    set it [$inst findITerm $port_name]
    if { $it eq "NULL" } { continue }
    set bb [$it getBBox]
    lappend sinks [list $it [expr {([$bb xMin] + [$bb xMax]) / 2}] [expr {([$bb yMin] + [$bb yMax]) / 2}]]
  }
  set n [llength $sinks]
  if { $n < 2 } { puts "htree: only $n macro clock pin(s); nothing to balance" ; return }
  set ::htree_count 0
  set ::htree_moved 0
  set ::htree_pairs {}
  set ::htree_worst 0
  htree_init_sites $block
  set master [htree_buffer_master]
  lassign [htree_split $block $master $sinks $pitch $leaf] root_in rx ry
  set port_net [$block findNet $port_name]
  if { $port_net eq "NULL" } { error "htree: no net named $port_name" }

  # Drive the tree from a buffer sitting AT the clock port, rather than letting the port itself
  # drive the root buffer at the far side of the die.
  #
  # Why: the root buffer belongs at the centre of the sinks, and the port is on the die edge, so
  # connecting them directly leaves one unbuffered net most of a die long hanging off the port.
  # Two things go wrong with that. The block's exported clock pin capacitance becomes that net's
  # wire capacitance: measured on the 64x64, 7.8 fF with the flow's own tree against 108.4 fF with
  # this one, a 14x load handed to the parent. And the via that lands on the port sits in the
  # middle of the parent's via window, so `carve_pin_obs.py` can only cut slivers around it and the
  # pin-access gate fails the clock pin one rung up. A buffer at the port keeps that net a micron
  # long; everything after it is buffer-to-buffer.
  set bt [$block findBTerm $port_name]
  set placed 0
  if { $bt ne "NULL" } {
    foreach bp [$bt getBPins] {
      foreach bx [$bp getBoxes] {
        set px [expr {([$bx xMin] + [$bx xMax]) / 2}]
        set py [expr {([$bx yMin] + [$bx yMax]) / 2}]
        lassign [htree_cell $block $master $px $py] p_in p_net
        odb::dbITerm_connect $p_in $port_net
        odb::dbITerm_connect $root_in $p_net
        set placed 1
        break
      }
      if { $placed } { break }
    }
  }
  if { !$placed } { odb::dbITerm_connect $root_in $port_net }
  puts "htree: $::htree_count buffers ([$master getName]) driving $n macro clock pins, repeater\
 pitch ${pitch_um}um, $::htree_moved moved onto a row, worst move\
 [format %.1f [expr {$::htree_worst * 1.0 / $dbu}]]um[expr {$placed ? ", root driven from a buffer at the port" : ""}]"
  # Leg balance is the number that decides whether this tree is worth anything, so print it rather
  # than discovering it after a route: a matched pair of legs at every branch point is the entire
  # mechanism, and the previous version looked fine at the clock-tree stage while carrying a 3x
  # imbalance at its root.
  set worst 1.0 ; set worst_lo 0 ; set worst_hi 0 ; set nbad 0
  foreach pr $::htree_pairs {
    set a [lindex $pr 0] ; set b [lindex $pr 1]
    set lo [expr {$a < $b ? $a : $b}] ; set hi [expr {$a > $b ? $a : $b}]
    set r [expr {($hi + 1.0) / ($lo + 1.0)}]
    if { $r > 1.05 } { incr nbad }
    if { $r > $worst } { set worst $r ; set worst_lo $lo ; set worst_hi $hi }
  }
  puts "htree: [llength $::htree_pairs] branch points, $nbad with legs more than 5 percent apart;\
 worst pair [format %.1f [expr {$worst_lo*1.0/$dbu}]]um vs [format %.1f [expr {$worst_hi*1.0/$dbu}]]um\
 (ratio [format %.2f $worst])"
}

# Useful clock skew: insert `nbuf` delay buffers in front of every macro clock pin whose instance
# name matches `pattern`, delaying that tile's clock. For the Mesh, the partial-sum data flows ONE
# way (lower row -> upper row; there is no upper->lower path), so delaying the UPPER row's clock buys
# the critical up-path more setup time with no reverse-path penalty and no change to same-row paths.
# The inserted buffers reuse htree_cell (placed on a row, marked TIMING so CTS leaves them alone).
proc htree_useful_skew {pattern nbuf} {
  set block [ord::get_db_block]
  set master [htree_buffer_master]
  htree_init_sites $block
  set done 0
  foreach inst [$block getInsts] {
    if { ![[$inst getMaster] isBlock] } { continue }
    if { ![string match $pattern [$inst getName]] } { continue }
    set it [$inst findITerm clock]
    if { $it eq "NULL" } { continue }
    set drivenet [$it getNet]
    if { $drivenet eq "NULL" } { continue }
    set bb [$it getBBox]
    set sx [expr {([$bb xMin] + [$bb xMax]) / 2}]
    set sy [expr {([$bb yMin] + [$bb yMax]) / 2}]
    odb::dbITerm_disconnect $it
    set cur $drivenet
    for {set i 0} {$i < $nbuf} {incr i} {
      lassign [htree_cell $block $master $sx $sy] bin bnet lx ly
      odb::dbITerm_connect $bin $cur
      set cur $bnet
    }
    odb::dbITerm_connect $it $cur
    incr done
  }
  puts "useful skew: $nbuf buffers inserted before $done sink(s) matching '$pattern'"
}
