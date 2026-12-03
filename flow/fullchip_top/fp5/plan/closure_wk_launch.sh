#!/bin/bash
# 2026-11-17: launcher for closure_wk.sh inside a unit (the steps start their own memory-capped units).
cd /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp5/plan && bash closure_wk.sh > closure_wk.out 2>&1
