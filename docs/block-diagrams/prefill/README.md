# Prefill

**Stage 3 of the [inference loop](../README.md).** Read the whole prompt in **one parallel pass** through the stack of N transformer blocks. The output is a context-rich vector for every token, the **Key/Value cache filled**, and the **last token's vector ready to predict** the first answer token.

Source: [`prefill.d2`](prefill.d2)

```mermaid
flowchart TB
    IN["token vectors from embed<br/>(all prompt tokens at once)"] --> B1["transformer block 1"]
    B1 --> MID["... N identical blocks ..."]
    MID --> BN["transformer block N"]
    BN --> OUT["a context-rich vector per token"]
    OUT --> LAST["last token's vector<br/>ready to predict the next token"]
    BN -.->|Keys and Values stored each block| CACHE[("Key/Value cache filled")]
```

---

## Parallel, but causal

Two facts that seem to conflict but do not:
- **The computation is parallel.** All prompt tokens go through the blocks **at once**, in a single pass. A 1,000-token prompt is one (big) pass, not 1,000 steps.
- **The dependency is causal.** Each token's result is only allowed to depend on **itself and earlier tokens**, never later ones.

Think of a **spreadsheet row** where each cell may reference cells to its left but not its right. You hit "calculate" and **all** cells compute at once, yet each still only uses cells to its left. Prefill is that: computed all at once, with left-to-right dependencies.

The left-to-right dependency is enforced by a **causal mask** inside attention (the only step where tokens interact). For a 6-token prompt, the allowed attention pattern is triangular (`ok` = allowed, `x` = blocked):
```
          attend to ->
          t1  t2  t3  t4  t5  t6
   t1  [  ok   x   x   x   x   x ]
   t2  [  ok  ok   x   x   x   x ]
   t3  [  ok  ok  ok   x   x   x ]
   t4  [  ok  ok  ok  ok   x   x ]
   t5  [  ok  ok  ok  ok  ok   x ]
   t6  [  ok  ok  ok  ok  ok  ok ]
```
Note the bottom row: the **last token attends to everything**, which is why its vector (the one used for prediction) has seen the whole prompt.

## Inside one block

Every block has **two sublayers**, each wrapped in the same frame: **normalize, the sublayer, then add back to the residual stream**.

Source: [`block.d2`](block.d2)

```mermaid
flowchart TB
    IN([residual stream in]) --> N1[normalize]
    N1 --> ATT[attention: mixes across tokens]
    ATT --> A1((+))
    IN -. residual skip .-> A1
    A1 --> N2[normalize]
    N2 --> FFN[feed-forward network: per token]
    FFN --> A2((+))
    A1 -. residual skip .-> A2
    A2 --> OUT([residual stream out])
```

The **residual stream** is the running representation flowing top to bottom. Each sublayer reads a normalized copy, computes, and **adds** its result back (never overwrites). Attention writes "what each token gathered from the others"; the feed-forward network writes "what each token computes on its own." Stack N blocks and the stream accumulates all of it.

## Attention, in detail

Attention is the **only step that mixes information across tokens**, and the only place the causal mask is needed.

Source: [`attention.d2`](attention.d2)

```mermaid
flowchart TB
    X["normalized token vectors"] --> Q["project to Query"]
    X --> K["project to Key"]
    X --> V["project to Value"]
    Q --> SPLIT["split into heads"]
    K --> SPLIT
    V --> SPLIT
    SPLIT --> SCORE["scores = Query times Key-transpose"]
    SCORE --> SCALE["scale by one over the square-root of the head size"]
    SCALE --> MASK["causal mask (block future positions)"]
    MASK --> SM["softmax (each row)"]
    SM --> WS["weighted sum of Values"]
    WS --> CAT["concatenate heads"]
    CAT --> OP["output projection"]
    K -.->|store| CACHE[("Key/Value cache")]
    V -.->|store| CACHE
```

Step by step:
1. **Project to Query, Key, Value.** Three matrix multiplies of the normalized vectors. This is also where the **Key/Value cache is filled**: the Keys and Values computed here are stored for decode to reuse.
2. **Split into heads.** Cut Query, Key, Value into several heads, each a smaller slice, so the model gets several parallel "views."
3. **Scores.** For each head, multiply Query by the transpose of Key. Entry (i, j) is how much token i attends to token j.
4. **Scale** by one over the square-root of the head size, to keep the numbers stable before softmax.
5. **Causal mask.** Set the future positions (upper triangle) to negative infinity.
6. **Softmax** along each row, turning scores into weights that sum to one, with masked positions now zero.
7. **Weighted sum of Values.** Each token's output is the weighted sum of the Value vectors it attended to.
8. **Concatenate heads** back to full width.
9. **Output projection.** One more matrix multiply to mix the heads together.
10. **Residual add.** Add the result back onto the stream.

## Feed-forward network, in detail

After attention mixes across tokens, the feed-forward network transforms **each token on its own** (no mixing, so no mask needed).

Source: [`feed-forward.d2`](feed-forward.d2)

```mermaid
flowchart LR
    IN["normalized vector<br/>(model width)"] --> UP["up-projection<br/>(to about four times the width)"]
    UP --> ACT["activation<br/>(nonlinearity)"]
    ACT --> DOWN["down-projection<br/>(back to model width)"]
    DOWN --> OUT["output (added back to the stream)"]
```

It is a **two-layer network with one hidden layer**: up-project to a wide hidden layer (about four times the model width), apply a nonlinearity (GELU (Gaussian Error Linear Unit), or the gated SwiGLU (Swish-Gated Linear Unit) in modern models), then down-project back. Depth in the model comes from **stacking N blocks**, not from deep feed-forward networks.

## What prefill produces

- A **context-rich vector for every prompt token** (after all N blocks).
- The **Key/Value cache filled** (from step 1 of each attention sublayer), so decode does not re-read the prompt.
- The **last token's vector**, ready for the predict stage.

## Mapping to hardware

Count the work in one block and it is almost all **matrix multiplication**:

| Operation | Hardware block |
| --- | --- |
| Query/Key/Value projections, scores, weighted sum, output projection, feed-forward up and down projections | **matmul engine** |
| scale, causal mask, softmax, normalization, activation | **vector / special-function unit** |
| the Key/Value cache | **memory** |

Because prefill runs these as **large, dense matmuls over all tokens at once**, it is **compute-bound** and keeps the matmul engine busy at high utilization. This is exactly the split Systole's matmul-engine-plus-vector-unit design is built around.

## Next stage

[**Predict**](../predict/README.md): take the last token's vector and turn it into the first generated token (head, softmax, sampling). After that, [**decode**](../decode/README.md) repeats the block machinery one token at a time, reusing the cache prefill just filled.
