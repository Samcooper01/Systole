# 10-06 bank placement MIRRORED left to right (4:45 AM): the new pin plan puts the scaler outputs and accumulator
# write port on the LEFT edge (the 10-06 build had them on the right, away from its left-side banks); global
# route was congested where those nets crossed the bank array (shift by 60 um did not help: 10024 violations).
# Mirroring restores the 10-06 geometry relative to the pins: x -> 689.233 - x - 33.25, orientation MY o old
# (bank pins face the core: R180 -> MX, MY -> R0).
place_macro -macro_name {acc_mems_0/mem.mem.mem_0_ext/bank_0} -location {606.707 270.416} -orientation MX
place_macro -macro_name {acc_mems_0/mem.mem.mem_0_ext/bank_1} -location {649.957 93.824} -orientation MX
place_macro -macro_name {acc_mems_0/mem.mem.mem_0_ext/bank_2} -location {649.957 270.416} -orientation MX
place_macro -macro_name {acc_mems_0/mem.mem.mem_0_ext/bank_3} -location {606.707 93.824} -orientation MX
place_macro -macro_name {acc_mems_0/mem.mem.mem_0_ext/bank_4} -location {520.207 447.024} -orientation R0
place_macro -macro_name {acc_mems_0/mem.mem.mem_0_ext/bank_5} -location {606.707 447.024} -orientation R0
place_macro -macro_name {acc_mems_0/mem.mem.mem_0_ext/bank_6} -location {649.957 447.024} -orientation R0
place_macro -macro_name {acc_mems_0/mem.mem.mem_0_ext/bank_7} -location {563.457 447.024} -orientation R0

