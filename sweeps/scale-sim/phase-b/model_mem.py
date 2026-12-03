"""Decode memory / roofline model for Llama-3-8B.

Decode is memory-bound: each weight is read from memory ONCE per token (no reuse,
since M=1), so decode time is set by bytes-moved / bandwidth, not by the array.
The scratchpad cannot reduce weight traffic (there is no weight reuse to capture);
it only needs to double-buffer the streamed tiles (and enable small Key/Value reuse
across a Grouped-Query-Attention group). So bandwidth is the lever, not scratchpad.

Per layer, per token (decode):
  weights read = all projection + feed-forward weights (each once)
  Key/Value cache read = K and V for all context tokens (Grouped-Query Attention: 8 heads)
"""

# Llama-3-8B per-layer weight element counts (each read once per token in decode)
WEIGHTS = {
    "Qproj":  4096 * 4096,
    "Kproj":  4096 * 1024,
    "Vproj":  4096 * 1024,
    "Oproj":  4096 * 4096,
    "FFNgate": 4096 * 14336,
    "FFNup":   4096 * 14336,
    "FFNdown": 14336 * 4096,
}
KV_HEADS = 8
HEAD_DIM = 128
QUERY_HEADS = 32
LAYERS = 32

def weight_elems_per_layer():
    return sum(WEIGHTS.values())            # ~218 M

def kv_read_elems_per_layer(context_T):
    return 2 * KV_HEADS * HEAD_DIM * context_T   # K and V for all cached tokens

def decode_bytes_per_layer(context_T, precision_bytes):
    return (weight_elems_per_layer() + kv_read_elems_per_layer(context_T)) * precision_bytes

def decode_bytes_per_token(context_T, precision_bytes, batch=1):
    """Per-token bytes with batching. Weights are shared across the batch (read once,
    reused for all B tokens) so they amortize by B; the Key/Value cache is per-request,
    so it does not amortize. batch=1 recovers the single-stream case."""
    W = weight_elems_per_layer() * LAYERS * precision_bytes
    KV = kv_read_elems_per_layer(context_T) * LAYERS * precision_bytes
    return W / batch + KV

def decode_macs_per_token(context_T):
    """Multiply-accumulates one token needs across all layers (constant per token)."""
    return decode_macs_per_layer(context_T) * LAYERS

def decode_macs_per_layer(context_T):
    # M=1: each weight does 1 multiply-accumulate; attention is per head
    w = weight_elems_per_layer()
    attn = QUERY_HEADS * 2 * HEAD_DIM * context_T   # score + context per head
    return w + attn

def arithmetic_intensity(context_T, precision_bytes):
    """multiply-accumulates per byte moved. Low -> memory-bound."""
    return decode_macs_per_layer(context_T) / decode_bytes_per_layer(context_T, precision_bytes)

def decode_tokens_per_sec(context_T, precision_bytes, bandwidth_bytes_per_sec):
    return bandwidth_bytes_per_sec / decode_bytes_per_token(context_T, precision_bytes)

def min_scratchpad_bytes(array_dim, context_T, precision_bytes):
    """Minimum on-chip buffer: double-buffer the streamed weight tile for the array,
    plus one Grouped-Query-Attention Key/Value tile to reuse across the 4 query heads
    in a group. Weights have no reuse, so nothing larger reduces decode traffic."""
    weight_tile = 2 * (array_dim * array_dim) * precision_bytes        # double-buffered
    kv_tile = 2 * HEAD_DIM * context_T * precision_bytes                # one head's K+V
    activations = 4096 * precision_bytes * 4                            # a few token vectors
    return weight_tile + kv_tile + activations
