# Open a hardened block's layout in the OpenROAD GUI. Pass the .odb via ODB env,
# else default to the PE final layout.  Usage:
#   ODB=<path>.odb openroad -gui /home/sam/Geetus2.0/Systole/flow/view.tcl
set odb $::env(ODB)
puts "Loading $odb ..."
read_db $odb
