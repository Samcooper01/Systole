# Sparse embeddings and dedicated hardware (SparseCore)

An aside from the [embed stage](README.md). "Embedding lookup" means a trivial memory read for a language model, but a monster workload in a different domain (recommendation systems), big enough to justify **dedicated hardware**. This page explains the difference and why it exists.

## Two worlds that share the word "embedding"

| | Language-model token embedding | Recommendation embedding |
| --- | --- | --- |
| What is embedded | vocabulary tokens | categorical IDs (Identifiers): users, items, ads, videos |
| Number of entries | ~128,000 (one table) | millions to billions per feature, hundreds of features |
| Total size | ~1 to 2 Gigabytes (GB) | **terabytes** |
| Fits on one chip? | yes | no, sharded across many chips |
| Access per query | one row per token, a few thousand total | a tiny random subset of billions, then pooled |
| Bottleneck | none (cheap gather) | memory capacity + communication |
| Dedicated hardware? | no | yes (SparseCore) |

## The easy case: language-model token embeddings

One embedding table, roughly 128,000 rows by model-width, about 1 to 2 Gigabytes (GB). It fits in memory, and you do one row lookup per token (a few thousand per sequence). It is a **plain dense gather**: a simple indexed read, negligible next to the transformer matmuls. This is Systole's only case.

## The hard case: recommendation embeddings

Recommendation systems (ads, feeds, e-commerce ranking) embed **categorical features**: which user, which item, which ad, which video. These spaces are gigantic.

- **Enormous tables.** Each categorical feature (say user ID (Identifier), with billions of users) gets its own embedding table with **hundreds of millions to billions of rows**, and a model has **hundreds** of such features. Total embedding parameters reach **terabytes**, the largest parameter stores in machine learning.
- **Too big for one chip**, so the tables are **sharded across many accelerators and hosts**.
- **Sparse access.** Each single prediction (one user, one item) touches only a **tiny random subset** of those billions of rows, maybe a few hundred lookups. The input is a sparse selection over a giant space, and the access is **scattered and random**.
- **Pooling.** Several looked-up vectors per feature are combined (summed or averaged) into one dense vector.

The canonical model is the **Deep Learning Recommendation Model (DLRM)**: sparse embedding lookups feed a dense neural network that predicts, for example, a click.

## Why it is a different hardware problem

This workload is the **opposite shape** of a matmul:
- **Memory-capacity bound.** Terabytes of tables cannot sit on one chip's memory.
- **Communication bound.** Lookups are scattered across shards, needing all-to-all communication between chips.
- **Irregular gather/scatter plus pooling**, not regular dense arithmetic.

If you ran this on the dense matrix engine, that engine would **sit idle** while the chip did massive scattered lookups and cross-chip communication. The sparse lookups would starve the expensive matmul silicon.

## SparseCore: dedicated embedding hardware

To fix that mismatch, Google's Tensor Processing Units (TPUs) include **SparseCore**, an on-chip unit built specifically for embedding lookups. It handles the gather/scatter, the pooling, the **distributed lookups across shards**, and the communication efficiently, **offloading all of it from the dense matmul core** (the Matrix Multiply Unit). The dense core then just does the neural network on top of the gathered dense vectors.

Source: [`sparse-embeddings.d2`](sparse-embeddings.d2)

```mermaid
flowchart LR
    IN["sparse inputs:<br/>user, item, ad IDs<br/>(a few out of billions)"] --> SC["SparseCore:<br/>gather rows + pool,<br/>across sharded tables"]
    SC <--> TBL["embedding tables<br/>(terabytes, sharded across chips)"]
    SC --> DEN["dense core (matmul engine):<br/>the network on top"]
    DEN --> OUT["prediction (click / rank)"]
```

Facts worth knowing:
- SparseCore has been on Tensor Processing Units (TPUs) **since v2**, and is a headline feature on **v4 and later**.
- The software interface is the **TPUEmbedding** application programming interface, and the rule of thumb is that it pays off for tables with **more than ~100,000 rows**.
- Reported result: Snap achieved about **3x more throughput at ~30% lower cost** using the Tensor Processing Unit (TPU) embedding path versus a comparable Graphics Processing Unit (GPU) system.

References: [Google Cloud: building large-scale recommenders on Tensor Processing Units (TPUs)](https://cloud.google.com/blog/topics/developers-practitioners/building-large-scale-recommenders-using-cloud-tpus), [TPUEmbedding docs](https://www.tensorflow.org/recommenders/api_docs/python/tfrs/layers/embedding/TPUEmbedding), [TPU v4 paper](https://arxiv.org/pdf/2304.01433).

## Other approaches to the same problem

- **Software frameworks on Graphics Processing Units (GPUs):** NVIDIA's recommendation stack (Merlin, and its HugeCTR training component) manages huge embedding tables across Graphics Processing Unit (GPU) memory and host memory.
- **Near-memory processing:** research like [RecNMP](https://arxiv.org/pdf/1912.12953) puts embedding lookups physically closer to memory to cut data movement.
- **Software caches** keep the frequently-accessed ("hot") embedding rows in fast memory while cold rows live in slower or remote storage.

## Why language models do not need any of this

A language model has **one** moderate table that **fits in memory**, and it does **one lookup per token**. There is no billions-of-rows table, no sharding, no all-to-all communication, no pooling. So the lookup is a plain memory read, cheap and regular, and it never bottlenecks anything. No SparseCore-equivalent is warranted.

## Relevance to Systole

Systole only ever has the **easy case**, so:
- There is **no SparseCore-like block** in the design. Embed is a plain memory gather handled by the memory system feeding the transformer blocks.
- The deeper lesson is architectural: **the shape of the workload dictates the hardware.** The same word ("embedding lookup") maps to a trivial memory read for a language model and to a terabyte-scale, communication-bound engine for recommendation. If Systole ever targeted recommendation instead of language, it would need a completely different chip (a sparse-embedding engine plus large distributed memory), not just a bigger matmul array.

## Back to the pipeline

Return to the [embed stage](README.md), or the [inference loop](../README.md).
