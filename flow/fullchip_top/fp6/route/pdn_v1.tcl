# pdn_v1.tcl (2026-11-17, chip top fp6): hide the power rails' Metal 1 to Metal 2 via cuts from the routers and put them
# back afterwards.
# Why: the top's power grid has 65,739 rail via arrays holding 502 million cuts. The detailed router's pin access stores
# every cut as its own shape (44 GB peak with them, a few GB without the grid) and the global router's start-up went
# from 25 GB past the 54 GB cap on the same shapes (unit systole-fp6-grt2, out of memory 10:16 PM).
# How: all the arrays share 44 generated via definitions. Shrinking a definition to one cut shrinks every array at once
# (removing the 65,739 boxes one by one is a list walk each, about 40 minutes). The Metal 1 and Metal 2 rails are
# separate wire shapes and stay, so both routers still keep off the rails.
# The original cut counts go to the file PDN_V1_FILE (default route/pdn_v1_saved.txt), so the shrink can be done in one
# session (before global route) and undone in another (after detailed route).
# Trade-off: the detailed router cannot see cut spacing between its own Metal 1 to Metal 2 vias and the hidden rail cuts,
# so the routed database needs a design rule check with the full arrays back before any cleanliness claim.
proc pdn_v1_file {} { expr {[info exists ::env(PDN_V1_FILE)] ? $::env(PDN_V1_FILE) : "/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/route/pdn_v1_saved.txt"} }
proc pdn_v1_strip {} {
  set n 0; set cuts 0; set lines {}
  foreach v [[ord::get_db_block] getVias] {
    if {![$v hasParams] || [[$v getBottomLayer] getName] ne "M1"} continue
    set p [$v getViaParams]; set r [$p getNumCutRows]; set c [$p getNumCutCols]
    if {$r * $c <= 1} continue
    lappend lines "[$v getName] $r $c"
    $p setNumCutRows 1; $p setNumCutCols 1; $v setViaParams $p
    incr n
  }
  if {$n == 0} { puts "PDN_V1 strip: nothing to shrink (already done?)"; return }
  set fh [open [pdn_v1_file] w]; puts $fh [join $lines "\n"]; close $fh
  puts "PDN_V1 strip: $n rail via definitions shrunk to one cut; original counts in [pdn_v1_file]"
}
proc pdn_v1_restore {} {
  set b [ord::get_db_block]; set n 0
  set fh [open [pdn_v1_file]]; set lines [split [string trim [read $fh]] "\n"]; close $fh
  foreach l $lines {
    lassign $l name r c
    set v [$b findVia $name]; if {$v eq "NULL"} { error "PDN_V1 restore: no via $name" }
    set p [$v getViaParams]; $p setNumCutRows $r; $p setNumCutCols $c; $v setViaParams $p
    if {[llength [$v getBoxes]] != $r * $c + 2} { error "PDN_V1 restore: $name has [llength [$v getBoxes]] boxes, expected [expr {$r * $c + 2}]" }
    incr n
  }
  puts "PDN_V1 restore: $n rail via definitions back to full cut counts"
}
