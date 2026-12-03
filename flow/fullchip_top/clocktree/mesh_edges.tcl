# 2026-11-16: what drives each Mesh input pin and what each Mesh output pin drives (fp2 netlist, before placement):
# constant ties, a register directly, or combinational logic first. Writes mesh_edges.tsv (pin, kind, cell master).
read_db $::env(ODB)
set blk [ord::get_db_block]
set m [$blk findInst {system.tile_prci_domain.element_reset_domain_rockettile.gemmini.ex_controller.mesh.mesh.hw}]
set f [open mesh_edges.tsv w]
array set cnt {}
foreach it [$m getITerms] {
  set mt [$it getMTerm]; if {[$mt getSigType] ne "SIGNAL"} continue
  set dir [$mt getIoType]; set n [$it getNet]; set pin [$mt getName]
  if {$n eq "NULL"} { set k "$dir:unconnected"; set mas - } else {
    set k "$dir:"; set mas {}
    if {$dir eq "INPUT"} {
      set drv {}
      foreach o [$n getITerms] { if {[$o isOutputSignal]} { set drv $o } }
      if {$drv eq {}} { if {[llength [$n getBTerms]]} { append k port } else { append k nodriver } ; set mas - } else {
        set mas [[[$drv getInst] getMaster] getName]
        if {[regexp {^(DFF|DHL|DLL|SDF|ASYNC)} $mas]} { append k reg } elseif {[regexp {^TIE} $mas]} { append k tie } elseif {[[[$drv getInst] getMaster] isBlock]} { append k macro } else { append k logic } }
    } else {
      set ks {}
      foreach o [$n getITerms] { if {[$o isInputSignal] && [$o getInst] ne $m} {
        set mm [[[$o getInst] getMaster] getName]; lappend mas $mm
        if {[regexp {^(DFF|DHL|DLL|SDF)} $mm]} { lappend ks reg } elseif {[[[$o getInst] getMaster] isBlock]} { lappend ks macro } else { lappend ks logic } } }
      if {$ks eq {}} { append k noload } else { append k [join [lsort -unique $ks] +] }
    }
  }
  if {[info exists cnt($k)]} { incr cnt($k) } else { set cnt($k) 1 }
  puts $f "$pin\t$k\t[lindex $mas 0]"
}
close $f
foreach k [lsort [array names cnt]] { puts "EDGE $k $cnt($k)" }
