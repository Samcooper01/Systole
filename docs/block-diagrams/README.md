# Block diagrams

Systole drawn as block diagrams, built up from the algorithm toward the chip. This page is the map: the full decoder-only Large Language Model inference loop, from a prompt to a reply. Each stage of the loop gets its own detailed diagram over time (see the stage table below), and later passes map the algorithm onto hardware.

The source of truth is [D2](https://d2lang.com) (`.d2` files); a GitHub-native Mermaid rendering is embedded so each diagram is viewable with no tooling.

## The inference loop

Read the prompt once (prefill), predict the first token, then generate the rest one token at a time (the decode loop), until an end token. This is the whole pipeline.

Source: [`inference-loop.d2`](inference-loop.d2)

```mermaid
flowchart TB
    P([prompt text]) --> TOK[tokenize]
    TOK --> EMB[embed]
    EMB --> PRE["prefill:<br/>run the whole prompt through the N blocks,<br/>fill the Key/Value cache"]
    PRE --> GEN["predict next token:<br/>last vector, then head, then softmax, then sample"]
    GEN --> Q{"end token or<br/>length limit?"}
    Q -- "no: append the token and run it through<br/>the N blocks using the cache" --> GEN
    Q -- yes --> DET[detokenize]
    DET --> OUT([reply text])
```

The arrow looping back into **predict next token** is the autoregressive decode step. Prefill runs once to produce the first token; then each pass feeds the newest token back through the N blocks, reusing the Key/Value cache, to produce the next one, until the model emits an end token.

## The stages (each gets its own diagram)

| Stage | What it does | Diagram |
| --- | --- | --- |
| tokenize | split the text into tokens and number them | [tokenize](tokenize/README.md) |
| embed | look up a vector for each token | [embed](embed/README.md) |
| prefill | run the whole prompt through the N blocks, fill the Key/Value cache | [prefill](prefill/README.md) |
| predict / sample | turn the last vector into a chosen token (head, softmax, temperature, top-k / top-p) | [predict](predict/README.md) |
| decode loop | generate one new token at a time, reusing the cache | [decode](decode/README.md) |
| detokenize | turn the generated tokens back into text | [detokenize](detokenize/README.md) |

## Inside the blocks: the transformer block

Prefill and decode both push tokens through a stack of N identical transformer blocks. This is what one block does: normalize, attention (which mixes information across tokens), add back to the residual stream, then normalize, feed-forward network (per token, no mixing), add back again.

Source: [`transformer-pipeline.d2`](transformer-pipeline.d2)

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

## Later: mapping to the chip

Once the algorithm diagrams are complete, later passes collapse the `x N` blocks into a single reused datapath and sort every operation onto four hardware blocks (matmul engine, vector / special-function unit, memory hierarchy, control core) to reach the logical chip diagram. That work is tracked as it begins.

## Rendering the D2 sources

```
d2 inference-loop.d2 inference-loop.svg
d2 transformer-pipeline.d2 transformer-pipeline.svg
```

(Install D2 from https://d2lang.com if needed.)
