# The OpenROAD flow checkout and its two local edits

`VERSION.txt`: the OpenROAD-flow-scripts commit, the OpenROAD and Yosys builds every number in this
repository was produced with. `orfs-local.diff`: the only edits to that checkout:

- `flow/platforms/asap7/setRC.tcl`: Metal 8 and Metal 9 resistance/capacitance added (derived; the
  foundry deck is encrypted, see `docs/pd-sticking-points.md`). Without it every block that uses
  Metal 8/9 straps or routes times with zero parasitics on those layers.
- `flow/scripts/synth_preamble.tcl`: a synthesis preamble change the hierarchical macro builds need.

Clone the same commit, build it (`build_openroad.sh`), `git apply orfs-local.diff`, and point
`/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts` (or run `tools/handoff/relocate.sh`) at it.
