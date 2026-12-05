---
type: concept
category: methodology
created: 2026-08-28
company: qingmang
tags: [concept, chunking, qingmang]
---

# Chunking 策略

把长文档切成可检索的小块(chunk)的方法。RAG 召回率的第一决定因素。

## 主要策略

- 固定大小切(简单但不精准)
- 按段落 / 章节切(对结构化文档好)
- 父子 chunk(小块检索,大块送 LLM)
- 语义切(根据语义边界切)
- Agentic chunking(让 LLM 决定怎么切)

## 关联

- [[RAG]]
- [[Embedding 模型]]
- [[Reranking]]
