# Detokenize

**Stage 6 of the [inference loop](../README.md).** Turn the generated **token numbers** back into text and hand it to the user. It is the reverse of tokenize, and the last step of the loop.

Source: [`detokenize.d2`](detokenize.d2)

```mermaid
flowchart TB
    IDS["generated token numbers<br/>(Paris, period, end)"] --> STRIP["drop control tokens<br/>(remove the end token)"]
    STRIP --> DET["detokenize:<br/>look up each token's text piece and join<br/>(the reverse of tokenize)"]
    DET --> TXT["reply text: Paris."]
```

---

## Steps
1. **Collect** the generated token numbers (the answer; the prompt tokens are not part of the output).
2. **Drop control tokens.** The end-of-sequence token is an internal signal, not text, so it is stripped out.
3. **Detokenize.** Look up each token's text piece and stitch them together. This is simply the **reverse of the tokenize lookup**.
4. **Return** the text to the user.

## The bookend symmetry
The pipeline is symmetric at its two ends:
- **Start:** [tokenize](../tokenize/README.md) turns text into token numbers.
- **End:** detokenize turns generated token numbers back into text.

Everything in between (embed, prefill, decode) works in token numbers and vectors. Text exists only at the edges.

## Streaming
In real chat interfaces, detokenization usually happens **incrementally during decode**: each token is detokenized and shown the moment it is generated. That is why replies **appear word by word** rather than all at once. So "detokenize at the end" is the clean conceptual picture, but in practice it streams out as it goes.

## If the conversation continues
The reply is not the end of everything. If the user sends another message, the **entire conversation so far** (original prompt, the model's reply, the new message) becomes the **new prompt**, and the whole pipeline runs again from tokenize with a longer prompt.

## Where it runs
Like tokenize, detokenize is a light **host / control-core** step, off the accelerator. Systole's interface is "token numbers in, generated token numbers out"; tokenize and detokenize sit outside the chip.

## Worked example
```
[ Paris ] [ . ] [ end ]
   -> drop the end token -> [ Paris ] [ . ]
   -> detokenize -> "Paris."
   -> shown to the user
```

That closes the loop. The complete pipeline: tokenize, embed, prefill, predict, decode, detokenize, from "what's the capital of france" to "Paris." on screen.
