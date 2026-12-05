---
type: entity
category: technology
created: 2026-08-28
tags: [technology, ai, qingmang]
---

# RAG(Retrieval-Augmented Generation)

检索增强生成:让 LLM 在回答问题前先从外部知识库检索相关文档,基于检索内容生成答案。

## 核心技术栈

- Embedding 模型(OpenAI / BGE / M3E 等)
- 向量库(Qdrant / Milvus / Weaviate / pgvector)
- Chunking 策略
- Reranking
- Hybrid search(向量 + BM25)
- Query rewrite

## 在本文中

- [[青芒]] 公司主营业务
- [[玄穹独立站]] 计划用 RAG 做对话式问答
- [[SaaS]] 产品常嵌入 RAG 做智能客服

## 关联案例

- [[t_aaf76b60]] —— 玄穹委托青芒出 RAG 架构建议
- [[t_e9e081ac]] —— Phoenix Launch Plan 的一部分
