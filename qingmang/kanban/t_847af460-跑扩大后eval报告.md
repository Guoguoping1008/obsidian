---
type: kanban-task
kanban_id: t_847af460
status: done
assignee: qingmang
created: 2026-08-28 22:36 by user
completed: 2026-08-28 22:50
synced_at: 2026-08-28T22:50:10
tags: ['kanban', 'qingmang', 'done']
workspace: E:\workspace\siliao
parents: "t_847af459,t_847af451"
children: ""
---

# [阶段二] 跑扩大后 eval,出 recall@10/20/MRR 报告

**任务 ID**: `t_847af460`
**状态**: `done`
**负责人**: `[[qingmang]]`
**父任务**: `[[t_847af451]]`
**依赖**: `[[t_847af459]]` 完成后

## 任务描述

跑 `python evals/eval_retrieval.py`,输出:

- recall@10:前 10 条命中期望的比例
- recall@20:前 20 条命中期望的比例(top_k=20)
- MRR:第一条命中的平均倒数排名(业务最关键)
- 失败用例完整诊断 + 改进建议

## 验收标准

- 报告含 3 个指标,而不是只 recall@10
- 失败用例每个有根因分类(短 query / 专有名词 / 同义词 / 召回排错)
- 与 ADR-001 基线对比,看 recall 是升是降

## 关键决策点

- 如果 recall@10 仍 ≥ 80% 且 MRR ≥ 0.7 → FTS5 路径足够,推迟接 bge
- 如果 recall@10 < 70% → 必须接 bge,触发 t_847af461
- MRR < 0.5 → 排序逻辑要重写(rank 转 relevance 系数有问题)

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
