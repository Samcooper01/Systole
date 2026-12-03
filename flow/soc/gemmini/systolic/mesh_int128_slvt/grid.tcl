# grid placement: blk_r_c at (col c, row r), row 0 at bottom so the chain flows up.
# 6um channels (not 2um as at the rungs below): with tapcell rows kept 1um clear of each macro,
# a 2um channel holds no rows at all, so clock-tree synthesis had to put its buffers in the strip
# above the top macros and the clock then had to cross 1684um of blocked macro to reach a pin.
place_macro -macro_name {blk_0_0} -location {2.160 2.160} -orientation R0
place_macro -macro_name {blk_0_1} -location {1692.160 2.160} -orientation R0
place_macro -macro_name {blk_1_0} -location {2.160 1692.160} -orientation R0
place_macro -macro_name {blk_1_1} -location {1692.160 1692.160} -orientation R0
