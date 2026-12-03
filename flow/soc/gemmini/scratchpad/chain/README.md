# Scratchpad build chain (patch 0010 partition + patch 0011 macro)

Scripts that drive the two-level Scratchpad build. They lived in the session scratchpad until
2026-09-27, when that directory was wiped mid-campaign; they live here now. Nothing here is a flow
input: the flow reads config.mk / files.f / floorplan.mk / macro_place.tcl in the block folders.

- `accsub_build.sh`   : full ORFS run of the AccumulatorSubsystem macro; prints one result line.
- `shell_build.sh`    : the Scratchpad shell with the pin gates: floorplan, geometric check
                        (advisory), the router's own `pin_access` on the floorplan inside the ORFS
                        environment (`flow/common/pa_gate.tcl`; hard stop on DRT-0073 or a run that
                        does not print its OK line), then the rest of the flow. One result line.
- `accsub_0011_resume.sh`: macro build (resumes at the first missing stage) -> export_macro.sh ->
                        park the previous shell results -> regenerate the shell floorplan from the
                        new abstract -> shell_build.sh. Logs land next to the scripts.
- `run_when_memory.sh`: starts the resume chain only once MemAvailable >= NEED_MB (default 50000):
                        the macro's detailed route peaks at 46 GB on a 62 GB machine.
