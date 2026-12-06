---
type: kanban-task
kanban_id: t_0ff6f5a6
status: ready
assignee: qingmang
created: 2026-12-06 15:51 by user
completed: 
tags: ['kanban', 'qingmang', 'ready']
synced_at: 2026-12-06T17:05:29
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_0ff6f5a6
parents: "t_7ebe804f"
---

# A4 版本底座 ADR-007 阶段 2（重灌 D1 · 不可逆）

**任务 ID**: `t_0ff6f5a6`  
**状态**: `ready`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 15:51 by user  

## 父任务

- `[[t_7ebe804f]]`

## 任务描述

详见 docs/unfinished-features-2026-12-06.md 对应条目（A4）。取证：2026-12-05 生产 API 实测 + 仓库文件 + 本地代码检索。

Comments (2):
  [2026-12-06 15:53] qingmang: BLOCKED: 不可逆：需重灌 D1 + 重跑 bge（article_id 变更），须人工拍板
  [2026-12-06 17:02] qingmang: 治理提醒：本卡为不可逆数据迁移（重灌 D1 + 重跑 bge，article_id 加 @版本 后缀导致向量键变化），按硬边界必须人工拍板后才能执行。当前状态为 running，请确认是否已获拍板；若未拍板应转 blocked。

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
