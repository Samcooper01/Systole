"""Phase A sweep: array dimension x dataflow over the Llama prefill matmuls,
using the SCALE-Sim-calibrated analytical model (model.py). Computes per-matmul
cycles + utilization, and the weighted total prefill cycles per config
(sum over matmuls of cycles x per-layer count). Writes detail + summary CSVs and
prints the dataflow decision and the array-dimension trend."""
import os, csv
import model

HERE = os.path.dirname(os.path.abspath(__file__))
ARRAYS = [16, 32, 64, 128]
DFS = ["ws", "os"]

# --- load workload (M, N, K per matmul) and per-layer counts ---
matmuls = []
for line in open(os.path.join(HERE, "workload.topo.csv")).read().splitlines()[1:]:
    p = [x.strip() for x in line.split(",") if x.strip()]
    if len(p) >= 4:
        matmuls.append((p[0], int(p[1]), int(p[2]), int(p[3])))  # name, M, N, K
counts = {}
for line in open(os.path.join(HERE, "counts.csv")).read().splitlines()[1:]:
    if line.strip():
        n, c = line.split(","); counts[n.strip()] = int(c)

coeffs = model.load_coeffs()

# --- sweep ---
detail, summary = [], []
for R in ARRAYS:
    for df in DFS:
        wtot, total_macs = 0, 0
        for (name, M, N, K) in matmuls:
            cyc = model.cycles(M, N, K, R, R, df, coeffs)
            util = model.utilization_pct(M, N, K, R, R, cyc)
            cnt = counts.get(name, 1)
            wtot += cyc * cnt
            total_macs += M * N * K * cnt
            detail.append([R, df, name, cnt, round(cyc), round(util, 1)])
        overall_util = 100.0 * total_macs / (R * R * wtot)
        summary.append([R, df, round(wtot), round(overall_util, 1)])

# --- write CSVs ---
with open(os.path.join(HERE, "results_detail.csv"), "w", newline="") as f:
    w = csv.writer(f); w.writerow(["array", "dataflow", "matmul", "count_per_layer", "cycles", "utilization_pct"]); w.writerows(detail)
with open(os.path.join(HERE, "results_summary.csv"), "w", newline="") as f:
    w = csv.writer(f); w.writerow(["array", "dataflow", "weighted_total_cycles_per_layer", "overall_utilization_pct"]); w.writerows(summary)

# --- report ---
print("=== Phase A summary (weighted total prefill cycles per transformer layer) ===")
print(f"{'array':>7} {'dataflow':>9} {'weighted_total_cycles':>22} {'overall_util%':>14}")
for R, df, wtot, ut in summary:
    print(f"{R:>4}x{R:<2} {df:>9} {wtot:>22,} {ut:>13.1f}%")

print("\n=== dataflow decision (at each array size: which dataflow is fewer cycles) ===")
for R in ARRAYS:
    ws = next(s for s in summary if s[0] == R and s[1] == "ws")
    os_ = next(s for s in summary if s[0] == R and s[1] == "os")
    winner = "ws" if ws[2] <= os_[2] else "os"
    ratio = 100.0 * (max(ws[2], os_[2]) - min(ws[2], os_[2])) / min(ws[2], os_[2])
    print(f"  {R}x{R}: ws={ws[2]:,}  os={os_[2]:,}  -> {winner} wins by {ratio:.1f}%")

print("\n=== array-dimension trend (best dataflow per array) ===")
for R in ARRAYS:
    best = min((s for s in summary if s[0] == R), key=lambda s: s[2])
    print(f"  {R}x{R} ({best[1]}): {best[2]:,} cycles/layer, {best[3]:.1f}% utilization")
