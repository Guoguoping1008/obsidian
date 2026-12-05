---
type: entity
category: standard
created: 2026-08-28
tags: [llm-wiki, knowledge-base, shared]
---

# LLM Wiki 规范

LLM Wiki 是 nashsu 提出的**知识库文件结构规范**,核心是让 AI 把原始文档抽取成"实体 + 概念 + 双向链接"的 Markdown 网络。

## 目录结构

```
knowledge_base/
├── raw/sources/         # 原始文档
├── wiki/entities/       # 实体页面(工具、人物、公司)
├── wiki/concepts/       # 概念页面(方法论、技术原理)
└── wiki/index.md        # 索引
```

## 在本文的应用

4 个公司 profile **共享**顶层 `D:\Program Files\obsidian\db\` 下的 LLM Wiki 目录结构(`wiki/`、`raw/`)作为知识库。但每个公司 profile 的**业务工作目录**是各自的 `obsidian/<公司>/`,那里才是业务主战场。

## 相关

- [[Hermes Agent]] 的 `llm-wiki` 内置 skill
- [[独立站]]、[[RAG]]、[[SaaS]] 等具体概念
