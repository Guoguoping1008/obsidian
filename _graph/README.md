---
type: graph-meta
created: 2026-08-28
tags: [meta, graph]
---

# Obsidian 双向链接网络 · 全局图谱

> 这是 2 个公司 profile 共享的全局知识图谱入口。

## 当前结构

```
db/obsidian/
├── _graph/                ← 全局共享(本目录)
│   ├── README.md          ← 你正在看的
│   ├── cross-links.md     ← 跨公司显式链接
│   ├── entities/          ← 全局共享实体页面
│   └── audit-report.md    ← 图谱体检报告
├── xuanqiong/             ← 玄穹公司
└── qingmang/              ← 青芒公司
```

## 共享实体

跨公司都涉及的概念,放在 `_graph/entities/`:
- [[Hermes Agent]]
- [[Kanban 系统]]
- [[LLM Wiki 规范]]
- [[独立站]]
- [[RAG]]
- [[SaaS]]
- [[小程序]]
- [[multi-agent]]

## 如何贡献

- **新概念**:先看是否已存在 `_graph/entities/` 或某公司 `entities/`/`concepts/`
- **跨公司引用**:在 `_graph/cross-links.md` 显式登记
- **孤立节点**:跑 `python scripts/graph_audit.py` 看报告,链接到相关实体

## 维护人

- 各公司 CEO/CTO orchestrator 在处理业务时自动维护
- 每周 cron 触发 graph audit,问题在 weekly report 里高亮

## LLM Wiki 演示节点(2026-08-28)

2026-08-28 用 Hermes llm-wiki skill 从一篇关于"Claude Code + Hermes Agent 双 Agent 协作模式"的技术文章中抽取的 11 个节点,展示 LLM Wiki 规范的工作流。详见 [[LLM-Wiki 演示节点索引]]。

节点位置:`db/wiki/entities/` 和 `db/wiki/concepts/`,vault 启动时会自动出现在 Graph View 中。
