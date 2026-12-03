#!/bin/bash
# 2026-11-17: path report for the wj binding loop (same settings as closure_wj.sh step A)
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp5/plan
cd /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp5 && PRE=$P/insert_spad_regs.tcl SKIP='^(io_srams_read_|io_acc_read_|reset$|io_srams_write_)' CASE_SDC=$P/case_no_exwrite3.sdc OTDIR=libs_onetree_e6 TAG=_wjloop2 TCL=plan/wj_loop2.tcl LOG=plan/wj_loop2.log bash run_tt_sta.sh
