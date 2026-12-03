"""Phase B, batched: with batching, weight reads amortize over the batch, so decode
moves from memory-bound toward compute-bound. Shows per-token bytes vs batch, the
tokens/sec curve (rising then saturating at the compute ceiling), the batch where
decode becomes compute-bound, and therefore the bandwidth actually needed."""
import os, csv
import model_mem as m

HERE = os.path.dirname(os.path.abspath(__file__))
PREC = 1                 # 8-bit (int8 / 8-bit floating point)
T = 2048                 # context length
REF_ARRAY = 128          # reference array for the compute ceiling
REF_FREQ_GHZ = 1.0
BW_GBs = 1024            # reference Dynamic Random-Access Memory bandwidth (1 TB/s)
BATCHES = [1, 4, 8, 16, 32, 64, 128, 256]

def gb(x): return x * 1e9

peak_macs = (REF_ARRAY * REF_ARRAY) * REF_FREQ_GHZ * 1e9   # 128x128 @ 1 GHz
macs_tok = m.decode_macs_per_token(T)
compute_s_per_token = macs_tok / peak_macs                  # constant, the ceiling
compute_ceiling_tps = 1.0 / compute_s_per_token

# --- precision comparison (single stream) ---
print("=== precision comparison (bytes read per token, single stream, 2048 ctx) ===")
for name, pb in [("brain-float-16", 2), ("8-bit (int8/FP8)", 1), ("4-bit", 0.5)]:
    print(f"  {name:>16}: {m.decode_bytes_per_token(T, pb, 1)/1e9:.2f} GB/token")

# --- batching sweep ---
print(f"\n=== batching sweep (array {REF_ARRAY}x{REF_ARRAY} @ {REF_FREQ_GHZ} GHz, {BW_GBs} GB/s, 8-bit) ===")
print(f"  compute ceiling (fully compute-bound): {compute_ceiling_tps:.0f} tokens/sec aggregate")
print(f"  {'batch':>6} {'GB/token':>9} {'mem us/tok':>11} {'cmp us/tok':>11} {'bound':>13} {'tokens/sec':>11}")
rows = []
crossover = None
for B in BATCHES:
    bpt = m.decode_bytes_per_token(T, PREC, B)
    mem_s = bpt / gb(BW_GBs)
    tok_time = max(mem_s, compute_s_per_token)
    bound = "memory" if mem_s > compute_s_per_token else "compute"
    if bound == "compute" and crossover is None:
        crossover = B
    tps = 1.0 / tok_time
    print(f"  {B:>6} {bpt/1e9:>9.3f} {mem_s*1e6:>11.1f} {compute_s_per_token*1e6:>11.1f} {bound:>13} {tps:>11.0f}")
    rows.append([B, round(bpt/1e9, 3), round(tps)])

print(f"\n  -> decode becomes COMPUTE-bound at batch ~{crossover} (at {BW_GBs} GB/s). "
      f"Beyond that, more bandwidth does NOT help; you need more array.")

# --- the bandwidth actually needed ---
print("\n=== the bandwidth actually needed (to reach the compute ceiling at a given batch) ===")
print("  size bandwidth so the memory time per token just meets the compute time; more is wasted.")
for B in [1, 8, 32, 64]:
    bpt = m.decode_bytes_per_token(T, PREC, B)
    bw_needed = bpt / compute_s_per_token          # bytes/token / (s/token) = bytes/s
    print(f"  batch {B:>3}: need {bw_needed/1e9:.0f} GB/s to be compute-bound "
          f"({m.decode_bytes_per_token(T,PREC,B)/1e9:.3f} GB/token)")

with open(os.path.join(HERE, "results_batch.csv"), "w", newline="") as f:
    w = csv.writer(f); w.writerow(["batch", "GB_per_token", "tokens_per_sec_at_1TBs"]); w.writerows(rows)
print("\nwrote results_batch.csv")
