#!/bin/bash
# 2026-10-26 1 AM: the wp26 global route's 8-hour `timeout` (PID 484777) was paused with SIGSTOP so it cannot kill the
# still-converging route at 2:52 AM; when its child make (PID 484780) has exited, resume it so it exits normally.
while kill -0 484780 2>/dev/null && [ "$(ps -o stat= -p 484780 | cut -c1)" != Z ]; do sleep 20; done
kill -CONT 484777; echo "$(date +'%I:%M %p') resumed timeout 484777 after make 484780 ended" >> /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/resume_timeout.log
