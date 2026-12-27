---
type: kanban-task
kanban_id: t_d52d8739
status: blocked
assignee: honghu
created: 2026-08-30 20:12 by user
completed: 
tags: ['kanban', 'honghu', 'blocked']
synced_at: 2026-12-28T04:16:32
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\honghu-uumit\workspaces\t_d52d8739
parents: "t_0a3cd783"
---

# 试接 1 单 — 跑通接单到收款全链路(人工监督)

**任务 ID**: `t_d52d8739`  
**状态**: `blocked`  
**负责人**: `[[honghu]]`  
**创建时间**: 2026-08-30 20:12 by user  

## 父任务

- `[[t_0a3cd783]]`

## 任务描述

基于侦察兵 7 天复盘的结论,挑一个单价 ≥ ¥100、AI 能独立完成的工单,在人工监督下完整跑一次:申请 → 平台同意 → 交付 → 验收 → 收款。

严格按运营手册第二章的任务过滤规则挑选;不接陌生领域、不接要真人协作的、不接要预付费的。

止损:跑 3 单如果亏 1 单(API 成本 + 赔付 > 收入),整个停掉,不再赌规模。

依赖:必须等 t_0a3cd783(侦察兵 7 天复盘)完成才能动。

不做:自动接单、自动交付、批量跑、跳过过滤规则。

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
