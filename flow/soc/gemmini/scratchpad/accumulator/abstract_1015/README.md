# The closed AccumulatorSubsystem macro's abstract (build of 2026-10-06, 1015.4 MHz typical / 783.6 slow / 0 violations)

The coarse LEF (Library Exchange Format) with carved pin windows and the three corner timing models,
exactly as `tools/export_macro.sh` wrote them, so the Scratchpad shell can be attempted on another
machine WITHOUT the 4.5 hour macro rebuild: point the shell's `config.mk` `ACC_ABS` at this directory.
Not included: `6_final.gds` (1.6 GB), needed only by the shell's final GDS (Graphic Design System II)
merge; the shell's placement, clock tree, route and timing do not need it. This macro's pins are the
scattered-per-bus ones (entry 42, lesson 1); the pin-grouped rebuild came in below 1 GHz and the
planned rebuild (chain/accsub_v3_chain.sh) adds patch 0016, acc_latency 6 and the netlist-derived pin
plan. Its partition is the 2026-10-06 one (patch 0015 era boundary names, see tools/rename_lib_pins.py
for moving the models to a renumbered boundary).
