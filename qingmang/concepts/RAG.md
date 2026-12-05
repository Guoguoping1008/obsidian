---
type: concept
category: technology
created: 2026-08-28
company: qingmang
tags: [concept, rag, qingmang]
---

# RAG(检索增强生成)

详见全局 [[RAG]] 实体。本页是青芒视角的 RAG 方法论。

## 青芒的 RAG 心法

- 召回率不够先看 chunking,不要重写整个 pipeline
- rerank 是性价比最高的优化
- 必须有 eval set,盲飞等于没优化
- 评测指标:`retrieval recall`、`answer faithfulness`、`P95 latency`

## 关联

- 全局 [[RAG]] 实体
- [[向量数据库]]、[[Embedding 模型]]、[[Chunking 策略]]
- 案例:[[t_e9e081ac]]
