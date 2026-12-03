read_db /home/sam/Geetus2.0/Systole/flow/_probe/wp35c_s2/results/asap7/Scratchpad/base/3_4_place_resized.odb
set m [[ord::get_db_block] findInst acc_subsystem]
puts "MACRO MASTER LIB [[[$m getMaster] getLib] getName]"
exit
