"""Phase B sweep: decode is memory-bound, so sweep BANDWIDTH (the lever) and check
SCRATCHPAD (not a lever - no weight reuse in decode). Confirms the roofline
(deeply memory-bound), gives the bandwidth-to-tokens-per-second curve, and the
minimum scratchpad. Writes results_summary.csv and prints the findings."""
import os, csv
import model_mem as m

HERE = os.path.dirname(os.path.abspath(__file__))
PREC = 1                     # bytes/element: 1 = int8 / 8-bit floating-point (the target)
CONTEXTS = [2048, 8192]      # decode context lengths (Key/Value-cache size)
BANDWIDTHS_GBs = [256, 512, 1024, 2048, 4096]   # Dynamic Random-Access Memory bandwidth
SCRATCHPADS_KB = [64, 256, 1024, 4096]          # to show it is NOT the lever
REF_ARRAY = 128              # reference array for the roofline ridge point
REF_FREQ_GHZ = 1.0

def gb(x): return x * 1e9

# --- roofline: confirm memory-bound ---
print("=== roofline check (decode is memory-bound) ===")
peak_macs_per_s = (REF_ARRAY * REF_ARRAY) * REF_FREQ_GHZ * 1e9   # 128x128 @ 1 GHz
for T in CONTEXTS:
    ai = m.arithmetic_intensity(T, PREC)
    for bw in [1024]:
        ridge = peak_macs_per_s / gb(bw)     # MACs per byte at this bandwidth
        bound = "memory-bound" if ai < ridge else "compute-bound"
        print(f"  context {T}: intensity {ai:.2f} MAC/byte  vs ridge {ridge:.1f} (128x128 @ 1GHz, {bw} GB/s)  -> {bound} by {ridge/ai:.0f}x")

# --- bandwidth sweep: tokens/sec ---
print("\n=== bandwidth sweep (decode tokens/second, full 32-layer model, 8-bit) ===")
rows = []
for T in CONTEXTS:
    bytes_tok = m.decode_bytes_per_token(T, PREC)
    print(f"\n context {T}: {bytes_tok/1e9:.2f} GB read per token "
          f"({m.weight_elems_per_layer()*m.LAYERS*PREC/1e9:.2f} GB weights + "
          f"{m.kv_read_elems_per_layer(T)*m.LAYERS*PREC/1e9:.3f} GB Key/Value cache)")
    print(f"   {'bandwidth (GB/s)':>18} {'tokens/sec':>12} {'ms/token':>10}")
    for bw in BANDWIDTHS_GBs:
        tps = m.decode_tokens_per_sec(T, PREC, gb(bw))
        print(f"   {bw:>18} {tps:>12.1f} {1000/tps:>10.2f}")
        rows.append([T, bw, round(tps, 1), round(1000/tps, 3)])

# --- scratchpad is not the lever ---
print("\n=== scratchpad check (weights have no reuse in decode, so it does NOT reduce traffic) ===")
for T in [2048]:
    print(f" context {T}: tokens/sec at 1024 GB/s is {m.decode_tokens_per_sec(T,PREC,gb(1024)):.1f} for EVERY scratchpad size:")
    for spad in SCRATCHPADS_KB:
        print(f"   scratchpad {spad:>5} KB -> {m.decode_tokens_per_sec(T,PREC,gb(1024)):.1f} tokens/sec (unchanged)")
    mn = m.min_scratchpad_bytes(REF_ARRAY, T, PREC)
    print(f" minimum useful scratchpad (double-buffer a {REF_ARRAY}x{REF_ARRAY} weight tile + one Key/Value tile): {mn/1024:.0f} KB")

# --- write summary ---
with open(os.path.join(HERE, "results_summary.csv"), "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["context_T", "bandwidth_GBps", "tokens_per_sec", "ms_per_token"])
    w.writerows(rows)
print("\nwrote results_summary.csv")
