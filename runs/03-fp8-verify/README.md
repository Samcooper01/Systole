# Run 03: assemble the final config + verify the FP8 datapath

Step 5 of the path to physical design: assemble the final 128x128 FP8 config and
functionally verify the floating-point datapath.

## Config assembly (`chipyard/.../config/SystoleConfigs.scala`)
The FP8 Gemmini config is parameterized by mesh dimension so the verification and
flagship configs share the **identical** datapath (same processing element, so
correctness is mesh-size-independent):
- `SystoleFP8Config` - 16x16 mesh, for fast elaboration / simulation / verification.
- `SystoleFP8FlagshipConfig` - 128x128 mesh, the physical-design target.

Datapath (both): E4M3 in `Float(4,4)`, FP16 partials `Float(5,11)`, FP16 accumulate
`Float(5,11)`, output-stationary, `has_nonlinear_activations=false`.

### Finding: the 128x128 flagship must be hardened hierarchically, not flat
Elaborating the flat 128x128 config exceeds a hard tooling limit: the FIRRTL for
16384 processing elements is larger than Java's maximum single-array size (2^31 bytes,
`Required array length 2147483639`). The design **elaborates** (it reaches IOCell and
device-tree generation - post-elaboration); only the flat-netlist **emission** overflows.

This is expected for an array this size and matches real practice: a 16384-element
systolic array is hardened **hierarchically** - harden one Tile (processing element +
registers) as a hard macro, then array it 128x128 with abutted routing - never as one
flat netlist. So physical design targets the **Tile as the repeating unit** (available
from the 16x16 collateral; identical at any mesh size), and the mesh is tile replication.
This does not block anything: the figure of merit already used DIM^2 x PE-area scaling,
and physical design is tile-based by design.

## Functional verification (16x16, `verify.sh`)
The processing element is identical at 16x16 and 128x128, so a matmul on the 16x16
config fully exercises the FP8 datapath (same E4M3 multiply, FP16 accumulate, same
output-stationary control). Pipeline:
1. Re-elaborate `SystoleFP8Config` -> regenerates the DIM=16 E4M3/FP16 params header.
2. Build the Gemmini test ELFs against that header (`matmul_os`, output-stationary).
3. Build the 16x16 Verilator simulator.
4. Run `matmul_os` on the hardware; it self-checks against a CPU golden within
   floating-point tolerance (`is_equal`), exiting 0 on pass.

The C element type for E4M3 is `uint8_t` with `ELEM_T_IS_LOWPREC_FLOAT` (Gemmini's
supported low-precision-float path), so the standard test builds against the real
FP8 parameters.

### Result
_(pending - pipeline running; updated when `verify.sh` completes)_

## Reproduce
```
bash verify.sh    # elaborate 16x16 -> build tests -> build sim -> run matmul_os
```
