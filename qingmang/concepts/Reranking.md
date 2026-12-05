---
type: concept
category: methodology
created: 2026-08-28
company: qingmang
tags: [concept, reranking, qingmang]
---

# Reranking

对召回的 top-k 候选做二次精排,提升最终准确率。

## 为什么需要

向量检索的 top-20 候选里,真正相关的可能排在第 15。Rerank 用更精细的 cross-encoder 模型重新打分,把对的排到前面。

## 主流

- Cohere Rerank
- BGE Reranker
- 自训练 cross-encoder

## 关联

- [[RAG]]
- [[评测体系]]
