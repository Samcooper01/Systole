"""Vector-workload model for Llama-3-8B (Phase C).

Quantifies the non-matmul (vector) operations a Large Language Model layer needs -
the work Saturn (RISC-V Vector) runs - so Saturn can be sized to not bottleneck the
128x128 matmul engine. Everything is per layer, for T tokens processed this step with
attention context C. Returns FLOPs, transcendental counts (exp/sigmoid/rsqrt), and
bytes moved, per op. Analytical, matching the Phase A/B methodology.
"""

# Llama-3-8B dimensions
D       = 4096      # model width
H       = 32        # query heads
KVH     = 8         # key/value heads (Grouped-Query Attention)
HDIM    = 128       # head dimension
DFFN    = 14336     # feed-forward inner width (SwiGLU)
LAYERS  = 32

# --- vector ops per layer: each returns (flops, transcendentals, bytes) ---
# bytes assume the working precision (set by caller); here we return ELEMENT counts and
# let the caller multiply by precision_bytes.

def rmsnorm(T):
    # 2 norms/layer. Per token: sum-of-squares (2D) + normalize+scale (2D) = 4D flops,
    # 1 rsqrt. Elements moved: read D activation + D weight, write D  (~3D) per norm.
    flops = 2 * T * 4 * D
    trans = 2 * T * 1
    elems = 2 * T * 3 * D
    return flops, trans, elems

def rope(T):
    # RoPE on Q (H*HDIM) and K (KVH*HDIM). ~3 flops/dim (rotation), cos/sin precomputed.
    dims = H * HDIM + KVH * HDIM
    flops = T * 3 * dims
    trans = 0
    elems = T * 2 * dims        # read + write
    return flops, trans, elems

def softmax(T, C):
    # Per (head, query) over C keys: 1 exp/key + ~4 flops/key (max, sub, sum, div).
    # Plus the 1/sqrt(HDIM) score scaling folded in.
    pairs = H * T * C
    flops = pairs * 4
    trans = pairs * 1           # exp per score
    elems = pairs * 2           # read score + write prob
    return flops, trans, elems

def swiglu(T):
    # SiLU(gate)*up over DFFN: SiLU = x*sigmoid(x) -> 1 sigmoid + 1 mult; then * up -> 1 mult.
    flops = T * DFFN * 2
    trans = T * DFFN * 1        # sigmoid per element
    elems = T * DFFN * 3        # read gate + up, write
    return flops, trans, elems

def residual(T):
    # 2 residual adds/layer, D each.
    flops = 2 * T * D
    trans = 0
    elems = 2 * T * 3 * D
    return flops, trans, elems

def vector_totals(T, C):
    ops = {
        "rmsnorm":  rmsnorm(T),
        "rope":     rope(T),
        "softmax":  softmax(T, C),
        "swiglu":   swiglu(T),
        "residual": residual(T),
    }
    flops = sum(v[0] for v in ops.values())
    trans = sum(v[1] for v in ops.values())
    elems = sum(v[2] for v in ops.values())
    return ops, flops, trans, elems

# --- matmul work per layer (for the ratio), in MACs (multiply-accumulates) ---
def matmul_macs(T, C):
    # projections Q,O (D*D) + K,V (D*KVH*HDIM); FFN gate,up,down (D*DFFN each)
    proj = T * (D*D + 2*D*(KVH*HDIM) + D*D)
    ffn  = T * (3 * D * DFFN)
    # attention QK^T and scores*V: H heads, T queries, C keys, HDIM deep, x2
    attn = 2 * H * T * C * HDIM
    return proj + ffn + attn
