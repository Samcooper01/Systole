"""Array-size figure of merit (Tier 2). Combines:
  - Phase A weighted prefill cycles per layer (output-stationary)  [sweeps/scale-sim/phase-a]
  - PE_256 post-synthesis area and Fmax                            [runs/02-array-size/timing]
Area scales as DIM^2 x PE_area (the mesh dominates and is the only part that scales
with array size). Fmax is size-independent (systolic = local communication).
"""
PE_AREA_UM2 = 129.72     # PE_256, ASAP7 RVT, post-synth
FMAX_GHZ    = 3.03       # PE_256, post-synth pre-layout, typical corner, ideal clock
LAYERS      = 32

# array : (weighted total cycles per layer [OS], overall utilization %)
PHASE_A = {
    16:  (1906048939, 98.6),
    32:  (483696555,  97.1),
    64:  (124516299,  94.3),
    128: (32925155,   89.2),
}

print(f"PE area {PE_AREA_UM2} um^2, Fmax {FMAX_GHZ} GHz (post-synth, pre-layout)\n")
hdr = f"{'array':>5} {'mesh area':>11} {'util%':>6} {'peak TOPS':>10} {'sust TOPS':>10} {'prefill ms':>11} {'TOPS/mm2':>9}"
print(hdr); print("-"*len(hdr))
for dim,(cyc,util) in PHASE_A.items():
    pes        = dim*dim
    area_mm2   = pes*PE_AREA_UM2/1e6                      # mm^2
    peak_tops  = 2*pes*FMAX_GHZ/1000                      # 2 ops/MAC * PEs * GHz -> TOPS
    sust_tops  = peak_tops*util/100
    prefill_ms = (cyc*LAYERS)/(FMAX_GHZ*1e9)*1000         # whole-model prefill latency
    tops_mm2   = sust_tops/area_mm2                       # area efficiency
    print(f"{dim:>5} {area_mm2:>9.3f}mm2 {util:>6.1f} {peak_tops:>10.1f} {sust_tops:>10.1f} {prefill_ms:>11.2f} {tops_mm2:>9.1f}")

print("""
Reading it:
  - TOPS/mm2 (area efficiency) is ~flat across sizes: a systolic array gives you what
    you pay for in PEs, so the figure of merit does NOT penalize going big.
  - Absolute throughput (sust TOPS) and prefill latency strongly favor BIG: 128x128 is
    ~58x faster than 16x16 for the same area efficiency.
  - Utilization only falls to 89% at 128 (attention's 128-deep matmuls fit a 128 array
    exactly - no waste), so 128 is the largest size before diminishing returns bite.
  => Decision: 128x128, output-stationary.
""")
