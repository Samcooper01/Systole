"""Phase C: vector-workload characterization + Saturn (RISC-V Vector) sizing.

(1) Per-op vector breakdown, (2) vector-vs-matmul work ratio swept over sequence length,
(3) the Saturn width needed so vector time <= matmul time (so Saturn does not bottleneck
the 128x128 array). If Gemmini and Saturn share a clock the required width is
frequency-independent: min_lanes = vector_effective_flops * DIM^2 * util / matmul_MACs.
"""
import model as m

DIM   = 128          # Gemmini array dimension
UTIL  = 0.892        # 128x128 prefill utilization (Phase A)
DIM2  = DIM * DIM     # MACs per cycle

def causal_C(S):     # average causal context per query
    return S / 2.0

# transcendental cost in flop-equivalents: dedicated HW unit ~1-4, software polynomial ~10-20
TRANS_COSTS = {"HW exp (1)": 1, "HW exp (4)": 4, "SW poly (12)": 12}

print("="*74)
print("PHASE C - vector workload for Llama-3-8B (per layer)")
print("="*74)

# --- (1) per-op breakdown at S=2048 ---
S0 = 2048; C0 = causal_C(S0)
ops, vflops, vtrans, velems = m.vector_totals(S0, C0)
mm = m.matmul_macs(S0, C0)
print(f"\n[1] Per-op vector breakdown at prefill S={S0} (causal):")
print(f"  {'op':>9} {'GFLOP':>9} {'Gtrans':>9} {'%vec-flop':>10}")
for name,(f,t,e) in sorted(ops.items(), key=lambda kv:-kv[1][0]):
    print(f"  {name:>9} {f/1e9:>9.3f} {t/1e9:>9.3f} {100*f/vflops:>9.1f}%")
print(f"  {'TOTAL':>9} {vflops/1e9:>9.3f} {vtrans/1e9:>9.3f}")
print(f"  matmul MACs this layer: {mm/1e9:.1f} G  ->  vector-flop / matmul-mac ratio = {vflops/mm*100:.2f}%")

# --- (2) ratio swept over sequence length ---
print("\n[2] Vector-vs-matmul swept over prefill sequence length (causal):")
print(f"  {'S':>6} {'vec GFLOP':>10} {'mm GMAC':>9} {'vflop/mmac':>11} {'softmax %ofvec':>15}")
for S in [512, 1024, 2048, 4096, 8192]:
    C = causal_C(S)
    ops_s, vf, vt, ve = m.vector_totals(S, C)
    mmac = m.matmul_macs(S, C)
    sm = ops_s["softmax"][0]
    print(f"  {S:>6} {vf/1e9:>10.2f} {mmac/1e9:>9.1f} {vf/mmac*100:>10.2f}% {100*sm/vf:>13.1f}%")

# --- (3) Saturn sizing: min lanes so vector time <= matmul time ---
print("\n[3] Saturn width needed (FP lanes) so vector time <= matmul time:")
print("    min_lanes = vector_effective_flops * DIM^2 * util / matmul_MACs   (freq-independent)")
for label, tc in TRANS_COSTS.items():
    print(f"\n  transcendental cost = {label}:")
    print(f"    {'S':>6} {'min lanes':>10} {'vec/mm time @128 lanes':>24}")
    for S in [512, 1024, 2048, 4096, 8192]:
        C = causal_C(S)
        ops_s, vf, vt, ve = m.vector_totals(S, C)
        mmac = m.matmul_macs(S, C)
        veff = vf + vt * tc                       # effective vector flops
        min_lanes = veff * DIM2 * UTIL / mmac
        # vector/matmul time ratio at a reference 128-lane Saturn
        vt_time = veff / 128.0
        mm_time = mmac / (DIM2 * UTIL)
        print(f"    {S:>6} {min_lanes:>10.0f} {vt_time/mm_time:>23.2f}x")

print("\n[note] Decode (memory-bound matmul) has more vector slack: the array waits on")
print("       weight streaming, so vector overlaps under memory time. Prefill is the")
print("       binding case for Saturn sizing, so it is what is swept above.")
