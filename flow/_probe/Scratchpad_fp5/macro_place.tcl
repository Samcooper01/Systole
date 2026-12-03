# floorplan v5 (2026-10-25): the SRAM row as in v4; the accumulator macro at (176, 1128), origin on the 8 um strap pitch
place_macro -macro_name {spad_mems_0.mem.mem_ext/phys} -location {60.000 60.000} -orientation MY
place_macro -macro_name {spad_mems_1.mem.mem_ext/phys} -location {252.810 60.000} -orientation R0
place_macro -macro_name {spad_mems_2.mem.mem_ext/phys} -location {425.620 60.000} -orientation MY
place_macro -macro_name {spad_mems_3.mem.mem_ext/phys} -location {618.430 60.000} -orientation R0
place_macro -macro_name {acc_subsystem} -location {176.000 1128.000} -orientation R0
