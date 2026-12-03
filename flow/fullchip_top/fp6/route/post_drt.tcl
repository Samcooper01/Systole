# POST_DETAIL_ROUTE_TCL (chip top fp6): put the rail via cuts back, then save the routed database at once
# (5_2_route_raw.odb). Why the extra save: the flow's script runs the antenna check and an "unrouted nets" test
# after this hook and writes nothing if either stops it; a top with a few unrouted nets must still be kept.
source /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/route/pdn_v1.tcl
pdn_v1_restore
write_db $::env(RESULTS_DIR)/5_2_route_raw.odb
puts "TOP DRT: routed database saved as 5_2_route_raw.odb"
