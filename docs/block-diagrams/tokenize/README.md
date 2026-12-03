# Tokenize

**Stage 1 of the [inference loop](../README.md).** Turns the raw text prompt into a list of **token numbers** (integers), the only form the rest of the model works with. The model never sees characters.

Source: [`tokenize.d2`](tokenize.d2)

```mermaid
flowchart TB
    T["raw text: what's the capital of france"] --> PRE["pre-tokenize:<br/>split the text into word-level chunks"]
    PRE --> BPE["byte-pair encoding:<br/>merge characters into subword tokens<br/>using the learned merge table"]
    BPE --> LUT["vocabulary lookup:<br/>each subword token maps to its integer number"]
    LUT --> SPC["add special tokens<br/>(such as a start-of-sequence marker)"]
    SPC --> OUT["token numbers: 3923, 885, 262, 5347, 286, 8085"]
```

---

## 1. Pre-tokenize

Split the text into coarse, roughly word-level chunks first. For our example:
```
"what's the capital of france"
   ->  [ "what", "'s", " the", " capital", " of", " france" ]
```
Two conventions to note:
- **Contractions split.** `"what's"` becomes `what` + `'s`.
- **The leading space stays with the word.** Spaces are not separate tokens; they ride along, so you get `" the"`, `" capital"`, `" of"`, `" france"` (each with its space).

**Why pre-tokenize at all?** Three reasons, in order of importance:
1. **Prevent merges across word boundaries.** Byte-pair encoding merges whatever is frequent. Run on raw text, it would learn cross-word tokens like `" of the"` or fragments joining the end of one word to the start of the next. Pre-tokenizing into chunks means byte-pair encoding runs **within a chunk only**, so every token stays a piece of a single word.
2. **Enforce boundary rules you always want**, regardless of frequency: split punctuation, split contractions, keep leading spaces with words, handle numbers consistently.
3. **Efficiency.** Running the merge algorithm on many small independent chunks is faster and simpler, both when training the tokenizer and when encoding.

## 2. Byte-pair encoding

Within each chunk, start from individual characters and **repeatedly merge the most frequent adjacent pair** according to a learned **merge table**, until no more merges apply.

**The merge mechanism** (illustrative merges on `capital`; a real merge table is learned from data):
```
start (characters):     c  a  p  i  t  a  l
merge "c","a"  -> "ca":  ca  p  i  t  a  l
merge "ca","p" -> "cap": cap  i  t  a  l
merge "i","t"  -> "it":  cap  it  a  l
merge "it","al"-> "ital":cap  ital
merge "cap","ital" -> "capital":  capital        (one token)
```
A common word merges all the way to a single token; a rare word runs out of merges early and stays as several subword pieces.

**It runs independently inside each pre-tokenized chunk**, and each chunk yields one or more tokens, which are then concatenated in order:

Source: [`tokenize-perchunk.d2`](tokenize-perchunk.d2)

```mermaid
flowchart LR
    C1[" capital"] --> B1[byte-pair encoding] --> T1[" capital<br/>(1 token)"]
    C2[" france"] --> B2[byte-pair encoding] --> T2[" fr, ance<br/>(2 tokens if rare)"]
    T1 --> CAT[concatenate in order]
    T2 --> CAT
    CAT --> SEQ[full token sequence]
```

**Two properties:**
- **Lossless.** Concatenating the output tokens back together reconstructs the original text exactly, spaces included.
- **Output is subword tokens, which are vocabulary entries, and they are not always words.** A token can be a whole word (`"what"`), a fragment (`"'s"`), a word plus its space (`" the"`), a piece of a word (`" fr"`, `"ance"`), or punctuation.

## 3. Vocabulary lookup

Each subword token maps to a fixed **integer number**, its index in the vocabulary:
```
[ "what", "'s", " the", " capital", " of", " france" ]
   ->  [ 3923, 885, 262, 5347, 286, 8085 ]     (numbers illustrative)
```
- The integer is the token's **position (index)** in the vocabulary (from 0 up to the vocabulary size minus one).
- It is a **label, not a magnitude**: token 8085 is not "more" than token 262. The number just names the token.
- It is also the **address into the embedding table**: the embed stage uses `3923` to fetch row 3923 and get that token's vector. That is the whole reason lookup outputs integers.
- Because byte-pair encoding guarantees every token is a vocabulary entry, the lookup **never fails** (no unknown-token case).

In real code, byte-pair encoding and this lookup are usually **fused**, so the tokenizer emits integers directly. Conceptually: byte-pair encoding does the **splitting**, lookup does the **naming**.

## 4. Add special tokens

Special tokens are **reserved vocabulary entries that carry structure and control, not literal text** (turn markers, a stop marker, padding). They have integer numbers and flow through the model like any token, but the model learned to treat them as structure.

**Common ones:**
- **Beginning-of-sequence:** marks the start.
- **End-of-sequence / end-of-turn:** the token the model **emits to say "I am done."** This is exactly the stop condition of the decode loop.
- **Padding:** filler to make batched sequences equal length (masked out).
- **Chat / role markers:** delimit conversation structure so the model can tell a system instruction from a user message from its own reply.

**When** they are added: as the **final step of tokenization**, at prompt-assembly time, after the content is already tokenized and **before** the tokens reach the model.

**What** adds them: the **tokenizer** (its post-processing step), driven by the model's bundled **chat template**. Not the neural network. It runs before the model. The template must match what the model was trained on.

**How** they are added: pure list construction from three ingredients:
1. **Reserved integer numbers** (each special token has a fixed vocabulary slot),
2. **a template** specifying positions, and
3. **concatenation** of the special-token numbers with the content-token numbers in template order.

**Concrete assembly** (chat model, Llama-style, illustrative):
```
content tokens:  what  's  the  capital  of  france

final list:
   [ begin_of_text ]
   [ start_header ] user [ end_header ]
     3923, 885, 262, 5347, 286, 8085
   [ end_of_turn ]
   [ start_header ] assistant [ end_header ]     <- model starts generating here
```
Each bracketed item is a reserved special-token number. This flat list is what goes to embed.

**A nice bookend:** the tokenizer **inserts** the assistant-turn marker to cue generation; later the model **emits** the end-of-turn special token, which the decode loop watches for to stop. The tokenizer writes the opening structure; the model produces the closing one.

**Reserved and safe:** a user typing the literal text of a marker normally will **not** encode to the special token; the tokenizer keeps control tokens separate from ordinary text, which is what stops a user faking a system marker (a prompt-injection concern).

---

## Worked example, end to end
```
"what's the capital of france"

pre-tokenize:   [ "what", "'s", " the", " capital", " of", " france" ]
byte-pair:      each common chunk is one token; a rarer word would split
vocabulary:     [ 3923, 885, 262, 5347, 286, 8085 ]     (numbers illustrative)
special tokens: wrapped with begin-of-text and chat role markers
   ->  final list of token numbers, handed to embed
```

## Why subword tokens (not whole words or single characters)
- **Whole words:** enormous vocabulary, and still fails on any word never seen (an unknown-word problem).
- **Single characters:** tiny vocabulary but very long sequences (attention cost grows with length).
- **Subwords:** the balance. Frequent words are one token, rare words split into pieces, and because pieces bottom out at bytes, **any** text can be represented, with no unknown-word problem.

## Next stage
[**Embed**](../embed/README.md) turns each of these token numbers into a vector, using the number as the row index into the embedding table.
