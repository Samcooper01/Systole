# Decode

**Stage 5 of the [inference loop](../README.md).** Generate the rest of the answer **one token at a time**, feeding each new token back through the N blocks and reusing the Key/Value cache, until an end token. This is the **autoregressive** loop.

Source: [`decode.d2`](decode.d2)

```mermaid
flowchart TB
    START["first token from predict"] --> APP["append the token to the sequence"]
    APP --> EMB["embed just the one new token"]
    EMB --> BLK["run it through the N blocks<br/>(attention reads the Key/Value cache,<br/>appends this token's Key and Value)"]
    BLK --> PRED["predict next token<br/>(head, softmax, sample)"]
    PRED --> Q{"end token or<br/>length limit?"}
    Q -- "no: the new token" --> APP
    Q -- yes --> DONE["stop, go to detokenize"]
```

---

## Each step of the loop
1. **Append** the token you just produced to the sequence.
2. **Embed** just that one new token.
3. **Run it through the N blocks.** Its attention reads the **cached** Keys and Values of all past tokens, and **appends** its own Key and Value to the cache. The feed-forward runs as usual.
4. **Final normalize, head, softmax, sample** produce the **next** token (the same predict step).
5. **Repeat** from step 1.

## Why only one token per step
The new token's attention needs the Keys and Values of all earlier tokens, and those are **already in the cache** (filled by prefill, extended each step). Because attention is **causal**, adding this token does not change any earlier token's representation, so nothing before it is recomputed. So a decode step processes exactly **one** token, reading the cache for the past.

## Prefill versus decode
| | Prefill (once) | Decode (repeat) |
| --- | --- | --- |
| Tokens through the blocks | all prompt tokens at once | one new token per step |
| Cache | fills it | reads and extends it |
| Produces | the first token | one more token each step |
| Nature | compute-bound (big matmuls) | memory-bound (skinny matmul + cache reads) |

The block machinery is **identical** in both; only the token count and cache use differ.

## Stop condition
The loop ends when the model emits an **end-of-sequence / end-of-turn** token, or a **length limit** is hit.

## Mapping to hardware
Each step is a **skinny matmul** (one token) plus a read of the **growing Key/Value cache**, so decode is **memory-bandwidth-bound**, the opposite of prefill's compute-bound. Keeping the cache fed is what determines decode speed, which is why the memory hierarchy matters as much as the matmul engine.

## Worked example
```
"Paris" -> (append, run through blocks using cache) -> "."
"."     -> (append, run through blocks using cache) -> end token -> stop
```

## Next stage
[**Detokenize**](../detokenize/README.md): turn the generated tokens back into text.
