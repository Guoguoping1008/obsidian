---
type: kanban-task
kanban_id: t_847af457
status: done
assignee: qingmang
created: 2026-08-28 21:09 by user
completed: 2026-08-28 22:08
synced_at: 2026-08-28T22:08:10
tags: ['kanban', 'qingmang', 'done']
workspace: E:\workspace\siliao
parents: "t_847af451"
children: ""
---

# [对档] Workers searchArticles 接 Vectorize + bge query embedding

**任务 ID**: `t_847af457`
**状态**: `done`
**负责人**: `[[qingmang]]`
**父任务**: `[[t_847af451]]`

## 任务描述

当前 `query/worker/src/index.ts` 的 `searchArticles` 是 stub:

```ts
const rows = await env.DB.prepare(`SELECT ... WHERE a.title LIKE ?1 ...`).all()
```

完全不接 Vectorize,生产模式语义检索全废。

**目标**:重写为真混合检索:
1. query 进入后,用 `bge_server` 的 OpenAI 兼容端点(或 bge 直接跑在
   Workers AI 上,中文效果差,谨慎)生成 1024 维 embedding
2. `env.VECTOR.query(vector, topK=20, {doc_id, chapter_id})` 召回
3. 用返回的 vector_id 关联 D1 的 articles 表拿元数据
4. 拼接 excerpt(批量 R2 GET,避免 N+1)
5. 加 fallback:如果 bge 不可达,降级到 D1 LIKE(至少能返回关键词命中)

## 验收标准

- Workers dev(`wrangler dev`)起,curl `/api/search?q=饲料添加剂`
  返回 5-10 条命中,relevance > 0.5
- 命中条目的 vector_id 在 D1 里能查到
- 缺 embedding 服务时返回降级结果 + warning header
- 不破坏现有 `/api/chapter /api/article /api/entity /api/documents` 路由

## 风险

- bge_server 在 Cloudflare 边缘不可用:Worker 跑不了 Python,要么把 bge
  部署到 Cloudflare Container / 外部 GPU VM,要么用 Workers AI 的 bge-small
  (中文效果弱)。**这是 E 阶段最大悬而未决项**。
- 备选:Workers + Vectorize 走纯 SQL/BM25 + 元数据过滤,放弃语义检索
  (回到 D 计划里的 plan B)。

## 关联文件

- `E:\workspace\siliao\query\worker\src\index.ts`
- `E:\workspace\siliao\query\worker\wrangler.toml`
- `E:\workspace\siliao\build\proxy\bge_server.py`
- `E:\workspace\siliao\query\worker\schema.sql`

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。

## 相关链接
**相关实体**:[[青芒]] · [[青芒 CTO]] · [[CTO]] · [[Hermes Agent]] · [[Kanban 系统]] · [[RAG]] · [[multi-agent]]
**相关概念**:[[RAG]] · [[向量数据库]] · [[Embedding 模型]] · [[Chunking 策略]] · [[Reranking]] · [[评测体系]]
**本目录其他任务**:
- `[[t_847af454]]` — t_847af454-快档-跑章节切分器
- `[[t_aaf76b60]]` — done-t_aaf76b60-玄穹-青芒-为玄穹独立站设计-RAG-知识库架构-顾问任务
- `[[t_e9e081ac]]` — done-t_e9e081ac-RAG-智能客服架构
- `[[t_847af451]]` — t_847af451-siliao-按步骤生产
- `[[t_847af452]]` — t_847af452-快档-MarkdownView锚点修正

---

> 此任务由 Hermes kanban 系统管理,backlinks 由 graph_enhance.py 自动添加。
