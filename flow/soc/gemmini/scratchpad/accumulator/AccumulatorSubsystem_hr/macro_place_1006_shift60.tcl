# 10-06 bank placement shifted 60 um right (1:15 AM): the new pin plan puts ~4660 pins on the left edge and the
# banks at x 6 left them a 6 um channel (global route congestion at x 0-100, y 100-400); 66 um now.
place_macro -macro_name {acc_mems_0/mem.mem.mem_0_ext/bank_0} -location {109.276 270.416} -orientation R180
place_macro -macro_name {acc_mems_0/mem.mem.mem_0_ext/bank_1} -location {66.026 93.824} -orientation R180
place_macro -macro_name {acc_mems_0/mem.mem.mem_0_ext/bank_2} -location {66.026 270.416} -orientation R180
place_macro -macro_name {acc_mems_0/mem.mem.mem_0_ext/bank_3} -location {109.276 93.824} -orientation R180
place_macro -macro_name {acc_mems_0/mem.mem.mem_0_ext/bank_4} -location {195.776 447.024} -orientation MY
place_macro -macro_name {acc_mems_0/mem.mem.mem_0_ext/bank_5} -location {109.276 447.024} -orientation MY
place_macro -macro_name {acc_mems_0/mem.mem.mem_0_ext/bank_6} -location {66.026 447.024} -orientation MY
place_macro -macro_name {acc_mems_0/mem.mem.mem_0_ext/bank_7} -location {152.526 447.024} -orientation MY

