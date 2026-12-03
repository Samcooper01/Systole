# Predict

**Stage 4 of the [inference loop](../README.md).** Turn the **last token's vector** (from prefill) into an actual **next token**. This is the bridge from a vector of numbers to a chosen word.

Source: [`predict.d2`](predict.d2)

```mermaid
flowchart TB
    VEC["last token's vector<br/>(model width)"] --> NORM["final normalize"]
    NORM --> HEAD["language-model head:<br/>project to vocabulary size"]
    HEAD --> LOG["logits<br/>(one number per vocabulary token)"]
    LOG --> SM["softmax<br/>(a probability per token)"]
    SM --> SAMP["sample<br/>(greedy / temperature / top-k / top-p)"]
    SAMP --> TOK["next token"]
```

---

## 1. Final normalize
One last normalization of the last token's vector, to put it on a stable scale before the projection.

## 2. The language-model head
A single matrix multiply that maps from **model width** to the **vocabulary size**, producing a **logit** (a raw score) for **every token in the vocabulary**. A 128,000-token vocabulary gives 128,000 scores; a high score means the model favors that token as the next one.

Two things to keep straight:
- This "head" is the **output layer of the whole model**. It is **unrelated** to the multi-head attention inside the blocks (whose heads were already combined). It is **one** matrix, applied **once**.
- It is often the **transposed embedding table** (weight tying): the same matrix that turned tokens into vectors (embed) turns the final vector back into token scores.

## 3. Softmax
Turn the logits into a **probability distribution** over the vocabulary: each token gets a probability between 0 and 1, and they sum to 1.

## 4. Sample
Pick **one** token from that distribution. You always output exactly one token; the method just decides how it is chosen.

Source: [`sampling.d2`](sampling.d2)

```mermaid
flowchart LR
    LOG["logits"] --> T["temperature<br/>(sharpen or flatten)"]
    T --> CUT["top-k / top-p<br/>(keep the best, drop the tail)"]
    CUT --> RN["renormalize"]
    RN --> DRAW["weighted random draw"]
    DRAW --> TOK["one token"]
```

- **Greedy:** take the single highest-probability token. Deterministic.
- **Temperature:** divide the logits by a number before softmax. Below 1 sharpens toward the top token; above 1 flattens toward more variety.
- **Top-k / top-p:** keep only the best k tokens, or the smallest set whose probabilities sum past p, then **weighted-random draw** among them (weighted by probability, not uniform). This avoids ever picking a token from the garbage tail while still allowing variety.

Rule of thumb: low temperature or greedy for factual answers, higher temperature with top-k or top-p for creative text.

## The one thing to notice
Only the **last** token's vector is used. Prefill computed a vector for every token, but predicting the next token only needs the last position, because it has attended to the whole prompt (causal attention). The other positions' vectors go unused here.

## Worked example
```
last vector (from "...france") -> final normalize -> head -> logits over the vocabulary
   -> softmax -> "Paris" is by far the most probable -> sample -> "Paris"
```

## Next stage
The token ("Paris") is the **first generated token**. It hands off to [**decode**](../decode/README.md), which repeats this predict step one token at a time.
