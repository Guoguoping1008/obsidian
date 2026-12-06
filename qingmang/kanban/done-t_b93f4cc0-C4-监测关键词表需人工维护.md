---
type: kanban-task
kanban_id: t_b93f4cc0
status: done
assignee: qingmang
created: 2026-12-06 15:52 by user
completed: 2026-12-06 21:33
tags: ['kanban', 'qingmang', 'done']
synced_at: 2026-12-06T21:38:51
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_b93f4cc0
parents: "t_7ebe804f"
---

# C4 监测关键词表需人工维护

**任务 ID**: `t_b93f4cc0`  
**状态**: `done`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 15:52 by user  
**完成时间**: 2026-12-06 21:33  

## 父任务

- `[[t_7ebe804f]]`

## 任务描述

详见 docs/unfinished-features-2026-12-06.md 对应条目（C4）。取证：2026-12-05 生产 API 实测 + 仓库文件 + 本地代码检索。

Latest summary:
C4 完成，结论与卡片原述相反：不是「关键词表命中率偏低」，而是判定门挡住了强特征词。12 条生产公告里 10 条 unknownCount 是兽药/农药/渔业/兽医考试类领域外公告，判 unknown 属正确行为（领域内 2 条全命中，误报 0 漏报 0）。真机制是 determinable 要求 DOMAIN_CONTEXT_WORDS 共现，而强特征词本身是制度全名、字面不含任何领域上下文词 → 命中制度全名仍判 false，静默漏报。已修语义门 + 精准扩表 6 个制度全名，24 条不扩项填实 KNOWN_UNCOVERED 债项台账。本地提交 bdf59b1 + c334885，未 push（deploy.yml 为 push 触发，推送即生产部署）。

Comments (1):
  [2026-12-06 15:53] qingmang: BLOCKED: 需人工维护关键词表

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
