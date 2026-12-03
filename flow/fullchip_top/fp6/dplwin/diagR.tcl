# Read-only: where are the cells that failed in window R, and what do the rows of window R look like?
read_db $::env(ODB_IN)
set block [ord::get_db_block]; set u [expr {double([$block getDbUnitsPerMicron])}]
set mesh [$block findInst system.tile_prci_domain.element_reset_domain_rockettile.gemmini.ex_controller.mesh.mesh.hw]
set mb [$mesh getBBox]; set mxl [$mb xMin]; set mxh [$mb xMax]; set myl [$mb yMin]; set myh [$mb yMax]
puts [format "DIAG mesh box %.3f %.3f %.3f %.3f" [expr {$mxl/$u}] [expr {$myl/$u}] [expr {$mxh/$u}] [expr {$myh/$u}]]
set cx [expr {($mxl + $mxh) / 2}]
set n 0; set xlo 2000000000; set xhi -2000000000; array set cnt {}
foreach r [$block getRows] { set bb [$r getBBox]
  if {[$bb yMin] >= $myl - 3000 && [$bb yMax] <= $myh + 3000 && [$bb xMin] >= $cx} { incr n; if {[$bb xMin] < $xlo} {set xlo [$bb xMin]}; if {[$bb xMax] > $xhi} {set xhi [$bb xMax]}
    set k "[format %.3f [expr {[$bb xMin]/$u}]]..[format %.3f [expr {[$bb xMax]/$u}]] sites [$r getSiteCount]"; if {![info exists cnt($k)]} {set cnt($k) 0}; incr cnt($k) } }
puts "DIAG rows right of mesh centre: $n"; foreach k [lsort [array names cnt]] { puts "DIAG   rows $k : $cnt($k)" }
set fh [open $::env(FAIL)]; set names [split [string trim [read $fh]] "\n"]; close $fh
array set hx {}; array set hy {}; array set ms {}
foreach nm $names { set i [$block findInst $nm]; if {$i eq "NULL"} { puts "DIAG missing $nm"; continue }
  set bb [$i getBBox]; set x [expr {[$bb xMin]/$u}]; set y [expr {[$bb yMin]/$u}]
  set kx [expr {int($x/100)*100}]; set ky [expr {int($y/250)*250}]; set m [[$i getMaster] getName]
  foreach {a k} [list hx $kx hy $ky ms $m] { if {![info exists ${a}($k)]} { set ${a}($k) 0 }; incr ${a}($k) } }
foreach k [lsort -integer [array names hx]] { puts "DIAG failing x from $k um: $hx($k)" }
foreach k [lsort -integer [array names hy]] { puts "DIAG failing y from $k um: $hy($k)" }
set l {}; foreach k [array names ms] { lappend l [list $ms($k) $k] }; foreach e [lrange [lsort -integer -decreasing -index 0 $l] 0 7] { puts "DIAG failing master $e" }
# all movable cells of window R: x histogram
array set ax {}; set over 0; set tot 0
foreach i [$block getInsts] { if {[$i isFixed]} continue; set bb [$i getBBox]; set x [expr {([$bb xMin]+[$bb xMax])/2}]; set y [expr {([$bb yMin]+[$bb yMax])/2}]
  if {$x < $cx || $y < $myl - 3000 || $y > $myh + 3000} continue
  incr tot; if {$x < $mxh} { incr over }; set k [expr {int($x/$u/100)*100}]; if {![info exists ax($k)]} {set ax($k) 0}; incr ax($k) }
puts "DIAG window R movable (approx) $tot, of which centre over the mesh box $over"
foreach k [lsort -integer [array names ax]] { puts "DIAG all x from $k um: $ax($k)" }
puts "DIAG DONE"; exit
