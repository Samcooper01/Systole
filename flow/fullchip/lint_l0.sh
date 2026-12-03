#!/bin/bash
# 2026-11-15: Verilator lint of the assembled full-chip RTL (every module resolves, every port connects).
source /home/sam/miniforge3/etc/profile.d/conda.sh; cd /home/sam/chipyard-saturn && source env.sh >/dev/null 2>&1
echo "LINT START $(date '+%I:%M %p')" > /home/sam/Geetus2.0/Systole/flow/fullchip/lint_l0.log
/usr/bin/time -v verilator --lint-only --timing -Wno-fatal --timescale 1ns/1ps --max-num-width 1048576 +define+CLOCK_PERIOD=1.0 +define+RESET_DELAY=777.7 +define+PRINTF_COND=TestDriver.printf_cond +define+STOP_COND=!TestDriver.reset +define+MODEL=TestHarness +define+RANDOMIZE_MEM_INIT +define+RANDOMIZE_REG_INIT +define+RANDOMIZE_GARBAGE_ASSIGN +define+RANDOMIZE_INVALID_ASSIGN -Wno-lint -Wno-style -Wwarn-PINMISSING -Wwarn-WIDTH -Wwarn-PINCONNECTEMPTY -Wwarn-IMPLICIT -Wno-MULTIDRIVEN +define+VERILATOR --top-module TestDriver -f /home/sam/Geetus2.0/Systole/flow/fullchip/lint_files_l0.f >> /home/sam/Geetus2.0/Systole/flow/fullchip/lint_l0.log 2>&1
echo "LINT END rc=$? $(date '+%I:%M %p')" >> /home/sam/Geetus2.0/Systole/flow/fullchip/lint_l0.log
