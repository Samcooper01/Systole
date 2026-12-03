# Patch 0004 (PARKED, not applied): precompute VectorMemUnit first-beat values at enqueue

`apply.py` moves the three first-beat multiplies out of Saturn's AddrGen one-cycle loop (start
address, element limit, start index) into the queue-entry write at enqueue. Cycle behaviour is
unchanged.

Parked 2026-09-21 without verification or a full build. A synthesis-level probe showed it takes
about 80-150 ps off the load address loop, but the routed build needs about 320 ps there, and the
store request queue (229 ps over) and load instruction queue tails (119 ps over) fail on their own.
Closing VectorMemUnit at 1 GHz needs a look-ahead redesign of AddrGen's per-beat "done" logic, or
a slower clock domain for Saturn's memory unit (see the deferred clock-domain decision).
