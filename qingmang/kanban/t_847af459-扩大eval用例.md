---
type: kanban-task
kanban_id: t_847af459
status: done
assignee: qingmang
created: 2026-08-28 22:36 by user
completed: 2026-08-28 22:50
synced_at: 2026-08-28T22:50:10
tags: ['kanban', 'qingmang', 'done']
workspace: E:\workspace\siliao
parents: "t_847af451"
children: ""
---

# [阶段二] 扩大 eval 用例到 25+

**任务 ID**: `t_847af459`
**状态**: `done`
**负责人**: `[[qingmang]]`
**父任务**: `[[t_847af451]]`

## 任务描述

当前 evals/retrieval.jsonl 只有 10 用例,且偏简单。需要扩到 25+ 用例,
覆盖以下场景:

1. **多义词/同义召回**:`农业农村部`/`主管部门`/`监督管理机关` 等
   (这些是字面不匹配的,FTS5 召回天然弱,用作 baseline)
2. **边角 query**:空字符串、纯空格、超长字符串、英文/数字混合
3. **业务高频**:实际业务会查什么?列 10+ 高频 query 样本
4. **章节级召回**:查"总则"应该召回 ch01 的所有条文
5. **反向 negative**:查"刑法"应**不**召回(本语料不含刑法)

## 验收标准

- retrieval.jsonl 行数 ≥ 25
- 包含至少 3 类 negative(期望 0 命中但 query 在语料外)
- 跑 eval 出 recall@10/recall@20/MRR 三种指标
- 报告 evals/retrieval_report.md 包含完整失败用例诊断

## 关联文件

- `E:\workspace\siliao\evals\retrieval.jsonl`
- `E:\workspace\siliao\evals\eval_retrieval.py`(需扩展输出 MRR)
- `E:\workspace\siliao\evals\retrieval_report.md`(本地生成)

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
