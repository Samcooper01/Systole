read_lef /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lef/asap7_tech_1x_201209.lef
read_db /home/sam/Geetus2.0/Systole/flow/_probe/wp25_s2/results/asap7/Scratchpad/base/4_cts.odb
set b [ord::get_db_block]
foreach n {net600653 net645331 net610494 net605767 net606444 net606898 net619098 net606574 net598572 net596631 net606784 net603740 net595711 net602051 net594636 net594647 net602963 net619087 net597585 net600548 net594506 net609405 net612282 net619175 net603773 net607949 net602840 net596061 net604758 net604285 net603514 net601740 net606821 net606649 net600471 net603623 net615739 net604457 net600903 net610375 } {
  set net [$b findNet $n]; if {$net eq "NULL"} continue
  set pts {}
  foreach it [$net getITerms] { set i [$it getInst]; lassign [$i getLocation] x y; lappend pts "[$i getName]([expr {$x/1000}],[expr {$y/1000}])" }
  foreach bt [$net getBTerms] { lappend pts "PORT:[$bt getName]" }
  puts "CROSS $n [llength $pts]: [lrange $pts 0 5]"
}
exit
