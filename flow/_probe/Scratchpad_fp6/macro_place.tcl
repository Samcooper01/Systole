# floorplan v6 (2026-10-26): SRAM gaps widened (bank 1|2 gap was wp26's third hot spot); the macro at (208, 1128), origin on the 8 um strap pitch
place_macro -macro_name {spad_mems_0.mem.mem_ext/phys} -location {60.000 60.000} -orientation MY
place_macro -macro_name {spad_mems_1.mem.mem_ext/phys} -location {292.810 60.000} -orientation R0
place_macro -macro_name {spad_mems_2.mem.mem_ext/phys} -location {535.620 60.000} -orientation MY
place_macro -macro_name {spad_mems_3.mem.mem_ext/phys} -location {768.430 60.000} -orientation R0
place_macro -macro_name {acc_subsystem} -location {208.000 1128.000} -orientation R0
