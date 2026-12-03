# AccumulatorSubsystem with patch 0025 (2026-10-23): the shared block constraints, then one budget per boundary pin
# (tools/macro_budget.py, converged against the Scratchpad shell; flow/_probe/accsub_fake_abs_v4/macro_budget.sdc):
# set_input_delay -max / set_output_delay -max per pin, and the half-rate two-cycle exception on the data pins.
source /home/sam/Geetus2.0/Systole/flow/common/block.sdc
source /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_0025/macro_budget.sdc
