---
type: kanban-task
kanban_id: t_847af462
status: done
assignee: qingmang
created: 2026-08-28 22:36 by user
completed: 2026-08-28 23:10
synced_at: 2026-08-28T23:10:10
tags: ['kanban', 'qingmang', 'done']
workspace: E:\workspace\siliao
parents: "t_847af451"
children: ""
---

# [阶段二] RAG QA 质量调优

**任务 ID**: `t_847af462`
**状态**: `done`
**负责人**: `[[qingmang]]`
**父任务**: `[[t_847af451]]`

## 任务描述

`/api/qa` 当前是 stub,prompt 简单,无 streaming。优化项:

1. **Prompt 工程**:
   - 强制"证据引用"格式:`[1] 第一章 总则 · 第一条 ...`
   - 加 system prompt 兜底:"如果证据不含答案,说'未找到相关规定',不要编造"
   - few-shot 示例(从 eval 用例里抽 3 条)

2. **Streaming**: 用 Server-Sent Events 推答案,前端用 ReadableStream 接收
3. **Citation 校验**: LLM 输出含 `[1]` 这种引用时,Worker 二次校验每条引用
   在 articles 表里存在,缺失则提示
4. **速率限制**: 简单 IP-based 限流(避免 API key 被刷爆)

## 验收标准

- /api/qa 返回 streaming(前端能用 EventSource 接收)
- citation 校验逻辑跑通:缺失引用给 warning
- 加 3 条 eval 用例测 RAG 答案忠实度(`evals/qa_faithfulness.jsonl`)

## 优先级

P1(高)— 先做 prompt 优化 + streaming,这两条独立且立竿见影
P2(中)— citation 校验,需要先稳定答案再校验
P3(低)— 速率限制,业务上线后再加

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
