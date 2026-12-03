# Embed

**Stage 2 of the [inference loop](../README.md).** Turns each token number into a **vector**, the form the transformer blocks actually compute on. This is where the model's learned "meaning" for each token enters.

Source: [`embed.d2`](embed.d2)

```mermaid
flowchart TB
    IDS["token numbers: 3923, 885, 262, ..."] --> LUT["embedding lookup:<br/>use each number as a row index<br/>into the embedding table"]
    LUT --> VEC["one vector per token<br/>(sequence length by model width)"]
    VEC --> POS["position: added here in older models,<br/>or applied later in attention (modern)"]
    POS --> OUT["token vectors, ready for the blocks"]
```

---

## 1. Token embedding lookup

The **embedding table** is a learned matrix with **one row per vocabulary entry**: vocabulary-size rows by model-width columns. Row *i* is the learned vector for token *i*.

The token number from tokenize is used **directly as the row index**. This is exactly why tokenize output integers: each number is the **address of a row** in this table.

Source: [`embedding-table.d2`](embedding-table.d2)

```mermaid
flowchart LR
    N["token number = 3923"] -->|row index| TBL["embedding table<br/>(vocabulary-size rows by model-width columns)"]
    TBL --> ROW["row 3923<br/>= the learned vector for that token"]
```

Two things to hold onto:
- It is a **lookup (a gather), not a matrix multiply.** You just read the rows named by the token numbers. No arithmetic.
- The **output** is a sequence of vectors, shape **sequence length by model width**: one vector per token.

## 2. What the vectors mean

Each row of the table is a **learned representation** of that token, learned during model training. Tokens with similar meaning or usage end up with similar vectors, so the table encodes a learned space where "closeness" reflects relatedness.

This vector is the token's **starting representation**, the **beginning of the residual stream**. The transformer blocks then refine it; nothing here is context-aware yet (the vector for a token is the same regardless of the surrounding text; context comes later, from attention).

## 3. Position

Attention is **order-blind**: on its own it treats the tokens as a set, so `"dog bites man"` and `"man bites dog"` would look the same. Position must be injected somewhere. Two schemes:

- **Older models (original transformer, GPT):** add an **absolute position vector** to each token embedding, either a fixed sinusoidal pattern or a learned position table indexed by position. Added elementwise, right here at embed.
- **Modern models (Llama, Systole's target):** **Rotary Position Embedding**, applied **inside attention** (it rotates the Query and Key by position). **Nothing is added at embed**, so for a modern model the embed stage is **just the token lookup**, and position is handled later.

Either way, by the time attention runs, the model knows token order.

## 4. Output

A matrix of shape **sequence length by model width**: one vector per token. This matrix is the **start of the residual stream** that flows through the N transformer blocks in prefill.

## Weight tying

The embedding table is often **reused (transposed) as the output head**. The same matrix that turns token numbers into vectors (embed) turns final vectors into token scores (the head, at prediction time). Sharing them saves a large number of parameters and ties the two ends of the model together.

## Worked example

```
token numbers:  [ 3923, 885, 262, 5347, 286, 8085 ]
   -> read rows 3923, 885, 262, 5347, 286, 8085 of the embedding table
   -> six vectors, each model-width long   (sequence length 6 by model width)
   -> (modern) position applied later in attention; (older) position added now
   -> token vectors, handed to the blocks
```

## Cost and hardware

- The embedding table is **large**: vocabulary-size by model-width. For a Llama-class model that is roughly 128,000 by 4,096 at 2 bytes each, about **1 Gigabyte (GB)**. It is a big memory resident.
- But the **lookup is cheap**: a memory **gather** of a few rows (one per token), negligible compute. Embed is **memory-side, not a matmul**.
- **On Systole:** embed is a **memory gather** from the embedding table, handled by the memory system feeding the blocks. Light compute, so it is not the matmul engine's job, it is a memory access.
- (Aside: enormous *sparse* embeddings in recommendation models get dedicated hardware, such as the Tensor Processing Unit (TPU) SparseCore, while language-model token embeddings are just a **dense gather**. See [**Sparse embeddings and SparseCore**](sparse-embeddings.md) to learn more.)

## Next stage

[**Prefill**](../prefill/README.md): run these token vectors through the N transformer blocks.
