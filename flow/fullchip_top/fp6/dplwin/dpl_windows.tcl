# 2026-11-17, chip top (fp6): legalization by windows.
#
# Why: OpenROAD's detailed placement keeps one 48-byte record per placement site of the whole core rectangle (measured:
# the 128x128 Mesh's 12.15 mm2 core took 40.06 GB = 833 M sites x 48 bytes). The chip top's core is 19.75 mm2 = 1355 M
# sites = 65 GB, more than this machine's 62 GB, although the Mesh macro covers most of it and holds no sites at all.
# The first placement run was killed by its 40 GB cap one minute into detailed placement for exactly this reason.
#
# What: the rows that hold cells form four compact rectangles around the largest macro:
#   L  the full-height column left of the macro (every other macro of this chip is in it),
#   B  the strip below the macro, right of the column,
#   T  the strip above the macro, right of the column,
#   R  the strip right of the macro.
# For each window in turn this file removes the rows of the other windows, shrinks the block's core area to the window,
# marks the cells of the other windows fixed, runs the tool's own command (detailed_placement, improve_placement,
# check_placement, filler_placement), then puts the rows, the core area and the cell statuses back. The rows below and
# above the macro run the full width of the die, so they are cut at the column's right edge for the duration of a
# window (the two pieces are disjoint and on the same site grid, so a placement legal in the pieces is legal in the row).
# Cells never move between windows. A cell whose centre is on rows belongs to that window; a cell left on top of the
# macro by global placement belongs to the window whose rows are nearest.
# The tool's commands are replaced by wrappers of the same name, so the flow's own stage scripts run unchanged.
# Source this file from a PRE_<STEP>_TCL hook.
#
# Two earlier versions failed, and why:
#   1. Cells on the macro were split at its centre line: 18,716 cells lying just inside its top and bottom edges went
#      to the 12 um strip on the right, up to 1700 um away; 911 could not be placed.
#   2. L was only the part of the column beside the macro (horizontal cuts at the macro's bottom and top). The
#      Scratchpad's bottom edge is 10 um above that cut, so the cells the legalizer pushes off the Scratchpad's bottom
#      edge had a 10 um slab instead of the 200 um strip below; 1784 could not be placed.
#
# The placement check and the window boundary: the tool takes into its check every fixed cell that touches the outline of
# the rows, touching included. With the other windows' rows removed, a cell of a neighbouring window that abuts this
# window's boundary from outside (an endcap of the row just above the strip, a cell ending exactly on the column's cut
# line) is therefore checked against rows that are not there and reported ("Placed in rows", "Site aligned"; 5 cells
# in window B on the first full run). Such a cell is checked properly in its own window. So after a failed
# check_placement the wrapper reads the violation markers the tool saved: a marker whose box has no area in common with
# this window is ignored, every other marker (and every overlap marker, whose box is not in chip coordinates) is a real
# failure. Windows hold disjoint rows and every cell is inside the rows of its own window, so no violation can exist
# between two windows that the per-window checks miss.
#
# Guard: before a command runs on a window, its site-record memory is estimated and the run stops if it is above
# DW_MAX_GB (default 30).
namespace eval dw { variable bytes_per_site 48 }

proc dw::origin {row} {
  set o [$row getOrigin]
  if {[llength $o] == 2 && [string is integer -strict [lindex $o 0]]} { return $o }
  return [list [$o getX] [$o getY]]
}

# One pass over the design: movable cells (object, centre, status) and the largest fixed macro.
proc dw::scan {} {
  set block [ord::get_db_block]
  set mov {}; set big_a 0; set big {}
  foreach inst [$block getInsts] {
    set bb [$inst getBBox]
    if {[$inst isFixed]} {
      if {[[$inst getMaster] isBlock]} {
        set xl [$bb xMin]; set yl [$bb yMin]; set xh [$bb xMax]; set yh [$bb yMax]
        set a [expr {double($xh - $xl) * ($yh - $yl)}]
        if {$a > $big_a} { set big_a $a; set big [list $xl $yl $xh $yh [$inst getName]] }
      }
      continue
    }
    lappend mov $inst [expr {([$bb xMin] + [$bb xMax]) / 2}] [expr {([$bb yMin] + [$bb yMax]) / 2}] [$inst getPlacementStatus]
  }
  if {$big eq ""} { error "DPL WINDOWS: no fixed macro found" }
  return [list $mov $big]
}

# Window boundaries from the rows. cx = the macro's centre; ylo = top of the highest full-width row below the macro;
# yhi = bottom of the lowest full-width row above it; lx = right end of the rows left of the macro (the cut line of the
# column); rx = left end of the rows right of the macro.
proc dw::bounds {big} {
  lassign $big bxl byl bxh byh
  set cx [expr {($bxl + $bxh) / 2}]; set cy [expr {($byl + $byh) / 2}]
  set ylo -2000000000; set yhi 2000000000
  set rows [[ord::get_db_block] getRows]
  foreach r $rows {
    if {[$r getDirection] ne "HORIZONTAL"} { error "DPL WINDOWS: row [$r getName] is not horizontal" }
    set bb [$r getBBox]
    if {[$bb xMin] < $cx && [$bb xMax] > $cx} {
      if {[$bb yMax] <= $cy} { if {[$bb yMax] > $ylo} { set ylo [$bb yMax] } } else { if {[$bb yMin] < $yhi} { set yhi [$bb yMin] } }
    }
  }
  if {$ylo > $byl || $yhi < $byh} { error "DPL WINDOWS: a full-width row crosses the largest macro (ylo $ylo yhi $yhi macro $byl $byh)" }
  set lx -2000000000; set rx 2000000000
  foreach r $rows {
    set bb [$r getBBox]
    if {[$bb yMin] >= $ylo && [$bb yMax] <= $yhi} {
      if {[$bb xMax] <= $cx} { if {[$bb xMax] > $lx} { set lx [$bb xMax] } } elseif {[$bb xMin] >= $cx} { if {[$bb xMin] < $rx} { set rx [$bb xMin] } }
    }
  }
  if {$lx < 0} { error "DPL WINDOWS: no rows left of the largest macro" }
  return [list $cx $ylo $yhi $lx $rx]
}

# Window of a cell centre: on rows -> that window; over the macro -> the window whose rows are nearest.
proc dw::pt_win {x y ylo yhi lx rx} {
  if {$x <= $lx} { return L }
  if {$y < $ylo} { return B }; if {$y >= $yhi} { return T }
  if {$x >= $rx} { return R }
  set w L; set d [expr {$x - $lx}]
  if {$y - $ylo < $d} { set w B; set d [expr {$y - $ylo}] }
  if {$yhi - $y < $d} { set w T; set d [expr {$yhi - $y}] }
  if {$rx - $x < $d} { set w R }
  return $w
}

# Leave only the rows of window w: remove the others, and replace a row that crosses the column's cut line by its piece
# inside w. Returns: descriptions of the removed rows (for dw::put_rows), the temporary pieces, the number of rows now
# present, the number of distinct row positions in y, and the site-record memory estimate in GB.
proc dw::take_rows {w cx ylo yhi lx} {
  set block [ord::get_db_block]; set saved {}; set temp {}; set kept 0; set xmin 2000000000; set xmax -2000000000; set sw 1
  foreach r [$block getRows] {
    set bb [$r getBBox]; set xl [$bb xMin]; set yl [$bb yMin]; set xh [$bb xMax]; set yh [$bb yMax]
    set keep 0; set piece {}
    if {$yl >= $ylo && $yh <= $yhi} {
      if {$xl < $cx && $xh > $cx} { error "DPL WINDOWS: row [$r getName] crosses the largest macro" }
      set keep [expr {($xh <= $cx ? "L" : "R") eq $w}]
    } else {
      set strip [expr {$yh <= $ylo ? "B" : "T"}]
      if {$xh <= $lx} { set keep [expr {$w eq "L"}] } elseif {$xl >= $lx} { set keep [expr {$w eq $strip}] } else {
        lassign [dw::origin $r] ox oy; set sp [$r getSpacing]; set k [expr {($lx - $ox) / $sp}]
        if {$k <= 0 || $k >= [$r getSiteCount]} { error "DPL WINDOWS: cannot cut row [$r getName] at $lx" }
        if {$w eq "L"} { set piece [list $ox $k] } elseif {$w eq $strip} { set piece [list [expr {$ox + $k * $sp}] [expr {[$r getSiteCount] - $k}]] }
      }
    }
    if {!$keep} {
      lassign [dw::origin $r] ox oy
      set desc [list [$r getName] [$r getSite] $ox $oy [$r getOrient] [$r getDirection] [$r getSiteCount] [$r getSpacing]]
      lappend saved $desc
      odb::dbRow_destroy $r
      if {$piece eq ""} { continue }
      lassign $desc n site ox oy ori dir cnt sp; lassign $piece px pcnt
      lappend temp [odb::dbRow_create $block ${n}_dw $site $px $oy $ori $dir $pcnt $sp]
      set xl $px; set xh [expr {$px + $pcnt * $sp}]
    }
    incr kept; set ys($yl) 1; if {$xl < $xmin} { set xmin $xl }; if {$xh > $xmax} { set xmax $xh }
    if {$kept == 1} { set sw [[lindex [$block getRows] 0] getSite]; set sw [$sw getWidth] }
  }
  $block setCoreArea [$block computeCoreArea]
  set ny [array size ys]
  set gb [expr {$kept ? double($ny) * (($xmax - $xmin) / $sw) * $dw::bytes_per_site / 1073741824.0 : 0.0}]
  return [list $saved $temp $kept $ny $gb]
}
proc dw::put_rows {saved temp} {
  set block [ord::get_db_block]
  foreach r $temp { odb::dbRow_destroy $r }
  foreach s $saved { lassign $s n site ox oy ori dir cnt sp; odb::dbRow_create $block $n $site $ox $oy $ori $dir $cnt $sp }
  $block setCoreArea [$block computeCoreArea]
}

# Run one command once per window. cmd is a list (command and arguments).
proc dw::each {cmd} {
  set t0 [clock seconds]
  set block [ord::get_db_block]
  set max_gb [expr {[info exists ::env(DW_MAX_GB)] ? $::env(DW_MAX_GB) : 30}]
  lassign [dw::scan] mov big
  lassign [dw::bounds $big] cx ylo yhi lx rx
  set nrows0 [llength [$block getRows]]; set core0 [$block getCoreArea]
  set c0 [list [$core0 xMin] [$core0 yMin] [$core0 xMax] [$core0 yMax]]
  foreach w {B T R L} { set n($w) 0 }
  set mw {}
  foreach {inst x y st} $mov { set w [dw::pt_win $x $y $ylo $yhi $lx $rx]; incr n($w); lappend mw $inst $st $w }
  unset mov
  set u [expr {double([$block getDbUnitsPerMicron])}]
  puts [format "DPL WINDOWS %s: around macro %s; column left of x %.3f, strips below y %.3f, above y %.3f and right of x %.3f um; movable cells below %d, above %d, right %d, left %d; rows %d" \
    [lindex $cmd 0] [lindex $big 4] [expr {$lx / $u}] [expr {$ylo / $u}] [expr {$yhi / $u}] [expr {$rx / $u}] $n(B) $n(T) $n(R) $n(L) $nrows0]
  set result ""
  foreach w {B T R L} {
    # DW_ONLY (2026-11-20): run only the named windows. filler_placement loads the design into its own copy only on the
    # first call in a process (dpl/src/FillerPlacement.cpp), so a second window reused the first one's core and crashed
    # (segmentation fault in Grid::markHopeless). Filler therefore runs one window per process.
    if {[info exists ::env(DW_ONLY)] && $::env(DW_ONLY) ne "" && [lsearch -exact $::env(DW_ONLY) $w] < 0} { continue }
    lassign [dw::take_rows $w $cx $ylo $yhi $lx] saved temp kept ny gb
    set code 0; set res ""; set opts {}
    if {$kept == 0} {
      if {$n($w) > 0} { set code 1; set res "DPL WINDOWS: window $w has $n($w) movable cells and no rows" }
    } elseif {$gb > $max_gb} {
      set code 1; set res [format "DPL WINDOWS: window %s needs about %.1f GB of site records, above the %s GB limit" $w $gb $max_gb]
    } else {
      set held {}
      foreach {inst st iw} $mw { if {$iw ne $w} { $inst setPlacementStatus FIRM; lappend held $inst $st } }
      puts [format "DPL WINDOWS %s: window %s: %d rows at %d positions in y, %d movable cells, about %.1f GB of site records" [lindex $cmd 0] $w $kept $ny $n($w) $gb]
      set is_check [string match *check_placement [lindex $cmd 0]]
      if {$is_check} { dw::clear_markers }
      set code [catch {uplevel #0 $cmd} res opts]
      if {$code && $is_check} {
        lassign [dw::check_split] real foreign
        puts "DPL WINDOWS [lindex $cmd 0]: window $w: $real violations on this window's cells, $foreign on cells of other windows that only touch its boundary (ignored here, checked in their own window)"
        if {$real == 0 && $foreign > 0} { set code 0; set res ""; dw::clear_markers }
      }
      foreach {inst st} $held { $inst setPlacementStatus $st }
    }
    dw::put_rows $saved $temp
    if {$code} { puts "DPL WINDOWS [lindex $cmd 0]: window $w FAILED: $res"; return -code error $res }
    set result $res
  }
  set core1 [$block getCoreArea]; set c1 [list [$core1 xMin] [$core1 yMin] [$core1 xMax] [$core1 yMax]]
  set nrows1 [llength [$block getRows]]
  if {$nrows1 != $nrows0 || $c1 ne $c0} { error "DPL WINDOWS: rows or core area not restored (rows $nrows0 -> $nrows1, core $c0 -> $c1)" }
  puts "DPL WINDOWS [lindex $cmd 0]: all windows done in [expr {[clock seconds] - $t0}] s; rows and core area restored"
  return $result
}

# The tool's saved placement violations (marker category DPL), split into those on this window (real) and those on
# cells with no area inside this window's rows (foreign). Call while the window's rows are the only rows: the block's
# core area is then the window's rectangle. Returns {-1 0} when the tool saved no markers (failure of unknown kind).
proc dw::check_split {} {
  set block [ord::get_db_block]; set core [$block getCoreArea]
  set cat [$block findMarkerCategory DPL]
  if {$cat eq "NULL" || $cat eq ""} { return {-1 0} }
  set real 0; set foreign 0; set seen 0
  foreach sub [$cat getMarkerCategories] {
    set overlap [string match -nocase *overlap* [$sub getName]]
    foreach m [$sub getMarkers] {
      incr seen
      if {$overlap} { incr real; continue }
      set bb [$m getBBox]
      set dx [expr {min([$bb xMax], [$core xMax]) - max([$bb xMin], [$core xMin])}]
      set dy [expr {min([$bb yMax], [$core yMax]) - max([$bb yMin], [$core yMin])}]
      if {$dx > 0 && $dy > 0} { incr real } else { incr foreign }
    }
  }
  if {$seen == 0} { return {-1 0} }
  return [list $real $foreign]
}
proc dw::clear_markers {} {
  set cat [[ord::get_db_block] findMarkerCategory DPL]
  if {$cat ne "NULL" && $cat ne ""} { odb::dbMarkerCategory_destroy $cat }
}

proc dw::noop {} { return "" }

foreach _c {detailed_placement improve_placement check_placement filler_placement} {
  if {[info commands ::dw_orig_$_c] eq "" && [info commands ::$_c] ne ""} {
    rename ::$_c ::dw_orig_$_c
    proc ::$_c {args} "return \[dw::each \[linsert \$args 0 ::dw_orig_$_c\]\]"
  }
}
puts "DPL WINDOWS: detailed_placement, improve_placement, check_placement and filler_placement now run window by window"
