---
type: kanban-task
kanban_id: t_a66b6544
status: done
assignee: 
created: 2026-10-11 10:21 by user
completed: 2026-10-11 10:23
tags: ['kanban', '', 'done']
synced_at: 2026-12-28T04:32:48
parents: "t_7b724e76"
---

# R194.1 后端: /api/v1/referral/scan-bind

**任务 ID**: `t_a66b6544`  
**状态**: `done`  
**负责人**: `[[]]`  
**创建时间**: 2026-10-11 10:21 by user  
**完成时间**: 2026-10-11 10:23  

## 父任务

- `[[t_7b724e76]]`

## 任务描述

commit 0d759f6: ReferralController 加 POST /scan-bind 端点(等同 /bind,语义区分"扫码加用户")+ ScanBindReq DTO(@Data)。部署 PID 23850,Started 123,验证全过(happy path 200 + 防自荐 422)

## 结果摘要

R194.1 — commit 0d759f6,ReferralController 加 POST /scan-bind + ScanBindReq DTO,部署 PID 23850,Started 123,验证全过(happy path 200 + 防自荐 422)

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
