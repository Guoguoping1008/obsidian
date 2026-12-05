---
type: concept
category: technology
created: 2026-08-28
company: qingmang
tags: [concept, embedding, qingmang]
---

# Embedding 模型

把文本转成高维向量的模型。RAG 系统的"翻译官"。

## 主流选型

- **OpenAI text-embedding-3**:英文强、英文场景默认
- **BGE / M3E**:中文场景
- **多模态**:CLIP / BGE-VL

## 关键考量

- 维度(768 / 1024 / 1536 / 3072)
- 最大输入长度
- 多语言能力
- 成本

## 关联

- [[RAG]]、[[向量数据库]]
