"""Analytical systolic-array GEMM cycle + utilization model.

Structure matches SCALE-Sim's tiling model (verified in the SCALE-Sim source:
per tile = weight-load(rows) + stream + drain(cols-1), tiled by the folds).
The per-tile overhead constants are FIT against SCALE-Sim on small cases where
SCALE-Sim runs (see calibrate.py -> calibration.json). This lets us cover the
large Llama matmuls that make SCALE-Sim run out of memory (57 GB), using the
same math in closed form.

GEMM: C[M x N] = A[M x K] . B[K x N] on an R(rows) x C(cols) array.
  weight-stationary (ws): rows<-K, cols<-N, stream M
  output-stationary (os): rows<-M, cols<-N, stream K
"""
import math, json, os

# per_tile = stream + rc*(R+C)/2 + c   (rc, c fit per dataflow; see calibrate.py)
_DEFAULT = {"ws": {"rc": 2.0, "c": 0.0}, "os": {"rc": 2.0, "c": 0.0}}

def load_coeffs():
    p = os.path.join(os.path.dirname(__file__), "calibration.json")
    return json.load(open(p)) if os.path.exists(p) else _DEFAULT

def folds(M, N, K, R, C, df):
    if df == "ws":   # rows<-K, cols<-N, stream M
        return math.ceil(K / R), math.ceil(N / C), M
    if df == "os":   # rows<-M, cols<-N, stream K
        return math.ceil(M / R), math.ceil(N / C), K
    raise ValueError("unknown dataflow " + df)

def cycles(M, N, K, R, C, df, coeffs=None):
    coeffs = coeffs or load_coeffs()
    rf, cf, stream = folds(M, N, K, R, C, df)
    co = coeffs[df]
    per_tile = stream + co["rc"] * (R + C) / 2.0 + co["c"]
    return rf * cf * per_tile

def utilization_pct(M, N, K, R, C, total_cycles):
    peak = R * C * total_cycles
    return 100.0 * (M * N * K) / peak if peak else 0.0
