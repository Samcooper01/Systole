# 2026-11-17: dry test of clock/pre_cts.tcl on the fp5 floorplan database (cells unplaced: only the logic is tested)
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
read_db $::env(ODB)
read_sdc $::env(SDC)
source $::env(ORFS)/flow/platforms/asap7/setRC.tcl
source /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/clock/pre_cts.tcl
write_sdc $::env(OUT_ODB).sdc
write_db $::env(OUT_ODB)
puts "TEST PRE DONE"
exit
