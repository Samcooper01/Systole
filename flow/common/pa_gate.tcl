# Router pin-access gate, run inside the ORFS environment (make run RUN_SCRIPT=...): the same
# load_design prelude and the same pin_access call global_route.tcl makes, on the database AFTER
# detailed placement (3_place.odb). Why there: on the bare floorplan the block's own signal pins are
# unplaced and the router's reader crashes in its above-top-layer pin handler (signal 11 in
# TopLayerBTermHandler::stackVias); after io placement the standard cells are still unlegalized and
# overlapping cells produce hundreds of false refusals (290 FAx1/SN pins, 2026-09-27). After
# detailed placement the check is exactly the one global route makes; clock-tree synthesis does not
# move a macro pin, so a macro pin that passes here passes there.
source $::env(SCRIPTS_DIR)/load.tcl
load_design 3_place.odb 3_place.sdc
set additional_args ""
append_env_var additional_args dbProcessNode -db_process_node 1
append_env_var additional_args VIA_IN_PIN_MIN_LAYER -via_in_pin_bottom_layer 1
append_env_var additional_args VIA_IN_PIN_MAX_LAYER -via_in_pin_top_layer 1
puts "PIN ACCESS START [clock format [clock seconds] -format %H:%M:%S]"
pin_access {*}$additional_args
puts "ROUTER PIN ACCESS OK [clock format [clock seconds] -format %H:%M:%S]"
