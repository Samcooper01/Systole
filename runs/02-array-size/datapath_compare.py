"""Datapath comparison at the chosen 128x128 output-stationary array.
Single-PE post-synthesis (ASAP7 RVT typical, pre-layout), scaled by DIM^2.
  int8       : SInt8 in, SInt32 accumulate                 (Dataflow.BOTH, PE_256)
  FP8/FP32acc: E4M3 in, FP16 partial, FP32 accumulate       (OS, PE_16)  <- most accurate, slow/big
  FP8/FP16acc: E4M3 in, FP16 partial, FP16 accumulate       (OS, PE_16)  <- clears 1 GHz, small
"""
DIM = 128
UTIL = 0.892          # 128x128 output-stationary prefill utilization (Phase A)

DATAPATHS = {
    "int8":          dict(pe_area_um2=129.72, fmax_ghz=3.03),
    "FP8 (FP32 acc)":dict(pe_area_um2=454.74, fmax_ghz=0.639),
    "FP8 (FP16 acc)":dict(pe_area_um2=197.84, fmax_ghz=2.704),
}

print(f"128x128 output-stationary, {UTIL*100:.1f}% utilization (post-synth, pre-layout)\n")
h = f"{'datapath':>15} {'PE area':>9} {'mesh area':>11} {'Fmax':>8} {'peak TOPS':>10} {'sust TOPS':>10}"
print(h); print("-"*len(h))
for name,d in DATAPATHS.items():
    pes = DIM*DIM
    mesh_mm2 = pes*d["pe_area_um2"]/1e6
    peak = 2*pes*d["fmax_ghz"]/1000
    sust = peak*UTIL
    print(f"{name:>15} {d['pe_area_um2']:>7.1f}u {mesh_mm2:>9.2f}mm2 {d['fmax_ghz']:>6.2f}G {peak:>10.1f} {sust:>10.1f}")

i, f = DATAPATHS["int8"], DATAPATHS["FP8 (FP16 acc)"]
print(f"""
FP8 with FP16 accumulate vs int8:  area x{f['pe_area_um2']/i['pe_area_um2']:.1f}   frequency x{i['fmax_ghz']/f['fmax_ghz']:.2f}   throughput x{(f['fmax_ghz']/i['fmax_ghz']):.2f}
  -> The "FP8 tax" collapses to ~1.5x area and near-parity frequency/throughput once the
     accumulator is FP16 instead of FP32. FP8 is affordable; the FP32 accumulate was the cost.
  -> Clears 1 GHz with large margin (2.70 GHz post-synth; ~1.4-1.6 GHz expected post-route).
Trade-off: FP16 accumulate risks precision loss on the deepest reductions (K up to 14336,
     small terms swamped). FP32 accumulate is safest but costs 4x frequency and 2.3x area.
""")
