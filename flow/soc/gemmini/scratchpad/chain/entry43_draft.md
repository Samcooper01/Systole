
## 43. The scratchpad shell, continued: pins from the parent, fences, and six more handshakes (2026-10-19 to 2026-10-22)

Entry 42 ended with three untried ideas, in order of promise: timing-driven placement with the port paths
false-pathed, placement fences for the wide queues, and a flow that can duplicate registers. All of it ran on
a fake of the accumulator macro (its real size and timing models, pins placed wherever a map says, a blanket
obstruction), so a pin or floorplan idea costs one placement instead of a macro rebuild; the real macro is
rebuilt once, after the shell closes on the fake. The yardstick throughout: worst slow-corner
register-to-register slack on the placed database against the 900 ps slow-corner clock, gated at -900 ps.

What each step taught, in order:

1. **Pins derived from the parent settle fast and then stop mattering.** A loop placed the shell, took each
   macro pin's partner-cell centroid, projected it to the nearest edge per bus family and re-placed. By the
   second round no port changed edge and the mean move was 2 um, and the gate still failed by 7.3 ns. The two
   worst paths ran between macro pins less than 1 um apart: the delay was the shell's own logic, scattered.
   Timing-driven placement survived this time (the port paths false-pathed), the first time on this shell.
2. **A fence in the open placer is a group linked to a region, and it must come off before legalization.**
   `odb::dbRegion_create` plus `odb::dbGroup_create` plus `dbRegion_addGroup` in a pre-global-placement hook;
   the log's "Initialize Region" line confirms it. The resizer's buffers on fenced nets land inside the fence
   without being members, the detailed placer must evict non-members, searches only about 27 um, and fails
   on 1636 cells. A post-global-placement hook that deletes the groups and regions makes a fence steer global
   placement only. Fencing the write-request queues next to the macro took their path from -8195 to -594 ps.
3. **The edge a pin is on matters more than where along it.** The fence exposed the next round trip: the
   write dispatcher issues reads to the macro and to the scratchpad SRAMs (Static Random Access Memories) and
   needs both targets' ready in the same cycle, and the macro's read-request pins faced away from the SRAM
   (Static Random Access Memory) row. The derivation had also split single handshake interfaces over three
   edges (valid on one, ready on another, data on a third). A pin map that keeps every interface on one edge
   and turns the write path toward the SRAMs (Static Random Access Memories) took the worst path to -2739 ps;
   doing the same for the move-in path, to -2040 ps.
4. **Four more handshakes, each cut with a two-entry queue at the crossing, each proven identical.** The
   move-in pixel repeater's multiply, barrel shift and subtract were a full slow-corner cycle on their own
   (patch 0018); the DMA (Direct Memory Access) reader's beat packer accepted a new transaction and its first
   beat in the same cycle through the tracker's 16-way entry select (0019, the beat registered with its entry
   on arrival); each scratchpad bank's 1024-bit write select crossed the SRAM (Static Random Access Memory) row
   in the write cycle (0021, the arbitrated write registered, reads refused in both the decide and the land
   cycle so every read returns what it did before); the reader response and the accumulator scaler's output
   looped through the macro's ready (0022). Every patch: both check programs (3116 and 1548 words) identical to
   the stock model, the macro's netlist unchanged byte for byte.
5. **`chisel3.util.Queue` keeps unread fields alive across modules.** Its entries are a memory; the compiler
   narrows the memory to the fields consumers read, but only after deciding which ports are live, so an unread
   2048-bit tag field (the move-in data, carried in the reader's tag) stayed alive back through the macro's
   scaler: the macro grew from 1601 to 1735 boundary ports. A two-entry queue built from registers in the same
   module lets the compiler drop every unread bit; the macro came back byte-identical.
6. **A regeneration silently undid a closed block's fix.** The shell's beat packer was still 2 ns of logic
   after 0019. The standalone block had closed at 1024 MHz typical with an RTL (Register Transfer Level) patch
   (0007) that precomputes its shift amounts; the partition script refreshes the shell's RTL (Register Transfer
   Level) from the generated collateral and had overwritten the patched file with the unpatched one on
   2026-09-26. The script now re-applies 0007 and re-runs its formal and co-simulation proof every time.
7. **A placement gate is not the target.** On the routed blocks typical frequency is 1.37 times slow, so
   1 GHz typical is about -470 ps of slack against the 900 ps slow clock, and the placed numbers are before any
   timing repair. A repair pass on the placed database (three minutes) recovered about 270 ps at the worst
   point; counting endpoints beyond -470 ps after it shows what is really left, and it was more than the gate
   suggested: 12 to 13 thousand, almost all in 2048-bit structures.
8. **Narrow strips stretch wide datapaths.** All the shell's logic lived in strips 106 to 175 um wide around a
   689 um macro, so a 2048-bit register's select signal ran the length of a strip. Moving the macro up to the
   die's top edge (its top edge had no pins) made the channel above the SRAM (Static Random Access Memory) row
   309 um tall instead of 136; endpoints beyond -700 ps after repair went from 2066 to 431. Two placement traps
   on the way: a macro 0.8 um under the core edge leaves rows above it that took 18 thousand cells (block
   them), and widening the detailed placer's search window for every cell ran over an hour.
9. **The remaining structure is a late valid fanning out over thousands of data registers.** WP9_PLACEHOLDER

WP9_SUMMARY_PLACEHOLDER
