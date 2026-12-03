# 2026-10-27 5:30 AM (v6c): PRE_DETAIL_PLACE for floorplan v6. Clear the corner under the macro's bottom-right of standard
# cells before detailed placement (wp27's route stalled there: the DMA reader's beat packer and response data packed into
# the 10 um slot between the reader fence's top (1118) and the macro (1128)). Done here, not before global placement:
# v6b put a blockage and a lower fence into global placement and it diverged twice (GPL-0305, the crossbar fence region
# lost usable area). Detailed placement moves the cells out (max displacement 80 um); the corner keeps only wires.
set _b [ord::get_db_block]; set _u [[ord::get_db_tech] getDbUnitsPerMicron]
odb::dbBlockage_create $_b [expr {int(870.0*$_u)}] [expr {int(1100.0*$_u)}] [expr {int(1079.0*$_u)}] [expr {int(1128.0*$_u)}]
puts "CORNER BLOCKAGE (870,1100)-(1079,1128) um before detailed placement"
source /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/evict_from_macros.tcl
