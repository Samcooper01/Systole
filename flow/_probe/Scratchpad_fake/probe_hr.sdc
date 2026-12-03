# Probe constraints with patch 0024: register-to-register only (probe_regonly.sdc), plus the half-rate region's
# two-cycle paths (flow/common/half_rate_region.sdc), including the macro data-pin crossing (list made by the chain).
source /home/sam/Geetus2.0/Systole/flow/_probe/Scratchpad_fake/probe_regonly.sdc
set hr_macro_pins_file /home/sam/Geetus2.0/Systole/flow/_probe/Scratchpad_fake/hr_macro_data_pins.txt
source /home/sam/Geetus2.0/Systole/flow/common/half_rate_region.sdc
