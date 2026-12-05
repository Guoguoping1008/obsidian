---
type: kanban-task
kanban_id: t_99aedbb5
status: done
assignee: xuanqiong
created: 2026-10-11 10:21 by user
completed: 2026-10-11 10:23
tags: ["kanban", "xuanqiong", "done"]
synced_at: 2026-11-25T08:59:55
---

# R191.1 后端: forgot-password + reset-password + sms/verify

**任务 ID**: `t_99aedbb5`  
**状态**: `done`  
**负责人**: `[[xuanqiong]]`
**创建时间**: 2026-10-11 10:21 by user
**完成时间**: 2026-10-11 10:23

## 任务描述

commit 415d229: UserLoginController 加 POST /api/v1/user/forgot-password + /reset-password(内部 verify smsCode)+ SmsController /verify 公开扫码验证端点 + SaTokenConfig WHITE_LIST 3 路径。部署 PID 2847,Started 119,验证全过(注册→forgot→reset→loginByPassword happy path)

## 结果摘要

R191.1 — commit 415d229,UserLoginController 加 /forgot-password + /reset-password + SmsController /verify 公开扫码验证端点,部署 PID 2847,Started 119,验证全过

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
