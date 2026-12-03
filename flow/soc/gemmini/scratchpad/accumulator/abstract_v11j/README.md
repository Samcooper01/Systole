# The closed AccumulatorSubsystem macro's abstract (v11j, 2026-11-01)

The v11j macro, built once to the frozen Scratchpad shell's pins (docs/pd-sticking-points.md entry 45):
the coarse LEF (Library Exchange Format) abstract, the three corner timing models, the boundary budget
constraints, the boundary signature and the pin rename maps, exactly as the export wrote them to
`flow/_probe/accsub_real_v11/`. Point the shell's `ACC_ABS` at this directory
(`flow/_probe/Scratchpad_fp6/config_final.mk` uses the probe copy).

Result, typical corner only: the macro alone at 1 GHz, setup +3.7 ps and hold at or above -1 ps on every
endpoint; the frozen shell timed against these models, setup +22 ps and hold +2 ps with 0 failing
endpoints. The slow corner is not closed (-357 ps against a 900 ps clock). The macro's detailed route
ends at 5 violations, all end-of-line flags on its outline that only exist while it is routed alone.

Not included: the macro's `6_final.gds` (Graphic Design System II layout), needed only by the final
merge; its source is `AccumulatorSubsystem_v11/results/asap7/AccumulatorSubsystem/base/6_final.gds`.
