#!/bin/bash
# 2026-11-17: launcher for closure_wi.sh inside a unit (the steps start their own memory-capped units).
cd /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp5/plan && bash closure_wi.sh > closure_wi.out 2>&1
