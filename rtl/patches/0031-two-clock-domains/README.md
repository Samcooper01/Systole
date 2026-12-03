# Patch 0031: two synchronous clock domains (option A), a Verilog-level transform

Sam, 2026-11-15 evening: the processor cluster runs on a slower clock; Gemmini, the accelerator and the uncore stay at
1 GHz. Design note: rtl/fullchip/SystoleFP8SaturnMesh1L0TwoClockConfig/DESIGN.md. Applied by
tools/build_fullchip_rtl.sh step 6 (`tools/fullchip_two_clock.py`, on by default for `*TwoClock*` configurations)
to the build tree's copies of three glue modules: DigitalTop, TilePRCIDomain, RocketTile. No hardened block changes
(canonical comparison, see VERIFY.md).

- Divider: `rtl/fullchip/src/SystoleClockDiv2.sv`, instance `system.tile_clock_div`: a toggle flop driving one clock
  gate (`EICG_wrapper`). Slow clock = every second 1 GHz pulse (500 MHz, rising edges aligned). `ph_last` = the toggle
  flop, high in the fast cycle that ends on a slow edge.
- Slow: `system.tile_prci_domain` and everything in it except `...rockettile.gemmini`.
- Fast: `...rockettile.gemmini` (now clocked by the new `systole_clock_fast` port, threaded down through
  TilePRCIDomain and RocketTile), and everything outside the tile domain.
- Crossings (phase-aligned): only the handshake signal that enters the fast side is ANDed with `ph_last`: tile to
  system bus TileLink a_valid, b_ready, c_valid, d_ready, e_valid; Gemmini's cmd valid, resp ready, page-table-walker
  request ready and response valid, DMA (Direct Memory Access) a_ready and d_valid. The tool refuses to run if a
  handshake port appears that is not in its list.

Simulation check of the divider itself (Verilator 5.022, 2026-11-15): a slow-domain register sampling a fast counter
captures exactly the value the fast side holds in its `ph_last` cycle on every slow edge (no simulation race).
