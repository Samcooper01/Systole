#!/bin/bash
# Stop the Scratchpad shell build and its chain by PID: scans /proc for the shell's work dir or the
# chain scripts in a command line, never matching itself (its own command line is only this path).
me=$$; pids=""
for d in /proc/[0-9]*; do p=${d#/proc/}; [ "$p" = "$me" ] && continue
  c=$(tr '\0' ' ' < $d/cmdline 2>/dev/null) || continue
  case "$c" in *scratchpad/Scratchpad/*|*shell_only_chain.sh*|*chain/shell_build.sh*) pids="$pids $p";; esac
done
echo "killing:$pids"; [ -n "$pids" ] && kill $pids 2>/dev/null; sleep 2
for p in $pids; do [ -d /proc/$p ] && kill -9 $p 2>/dev/null; done; echo done
