proc ps {s} { if {abs($s) < 1e-3} { return [format %.0f [expr {$s*1e12}]] } else { return [format %.0f $s] } }
set block [ord::get_db_block]; set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
proc xy {c} { global block dbu; set i [$block findInst [get_full_name $c]]; if {$i eq "NULL"} {return {}}; lassign [$i getLocation] x y; return [list [expr {$x/double($dbu)}] [expr {$y/double($dbu)}]] }
proc kind {label p} {
  set real 0; set nbuf 0; set cbuf 0.0; set creal 0.0; set net 0.0; set prev ""; set wire 0.0; set pxy {}
  set xs {}; set ys {}
  foreach pt [get_property $p points] {
    set pin [get_property $pt pin]; set arr [get_property $pt arrival]; set c [get_cells -of_objects $pin]; set m [get_property $c ref_name]
    set d 0.0; if {$prev ne ""} { set d [expr {$arr-$prev}] }; set prev $arr
    if {[get_property $pin direction] eq "output"} {
      if {[string match BUF* $m]} { incr nbuf; set cbuf [expr {$cbuf+$d}] } else { incr real; set creal [expr {$creal+$d}] }
      set q [xy $c]
      if {[llength $q]} { lappend xs [lindex $q 0]; lappend ys [lindex $q 1]; if {[llength $pxy]} { set wire [expr {$wire+abs([lindex $q 0]-[lindex $pxy 0])+abs([lindex $q 1]-[lindex $pxy 1])}] }; set pxy $q }
    } else { set net [expr {$net+$d}] }
  }
  set bb "?"; if {[llength $xs]} { set bb [format "x %.0f-%.0f y %.0f-%.0f" [tcl::mathfunc::min {*}$xs] [tcl::mathfunc::max {*}$xs] [tcl::mathfunc::min {*}$ys] [tcl::mathfunc::max {*}$ys]] }
  puts [format "%-20s slack %6s | logic gates %3d = %5s ps | buffers %3d = %5s ps | net %5s ps | travel %5.0f um | %s" $label [ps [get_property $p slack]] $real [ps $creal] $nbuf [ps $cbuf] [ps $net] $wire $bb]
  puts "      [get_full_name [get_property $p startpoint]] -> [get_full_name [get_property $p endpoint]]"
}

proc gates {p} {
  global block dbu
  foreach pt [get_property $p points] {
    set pin [get_property $pt pin]; if {[get_property $pin direction] ne "output"} continue
    set c [get_cells -of_objects $pin]; set m [get_property $c ref_name]; if {[string match BUF* $m]} continue
    set i [$block findInst [get_full_name $c]]; set loc "?"
    if {$i ne "NULL"} { lassign [$i getLocation] x y; set loc [format "%.0f,%.0f" [expr {$x/double($dbu)}] [expr {$y/double($dbu)}]] }
    puts "     [get_full_name $pin] $m @$loc"
  }
}
foreach {lab pat} {beatPacker {reader.beatPacker/buffer*/D} read_issue_q {read_issue_q.ram_ext.Memory*/D}} {
  set p [lindex [find_timing_paths -to [get_pins -quiet $pat] -sort_by_slack -group_path_count 1] 0]
  if {$p eq ""} { puts "NONE $lab"; continue }
  kind $lab $p; gates $p
}
exit
