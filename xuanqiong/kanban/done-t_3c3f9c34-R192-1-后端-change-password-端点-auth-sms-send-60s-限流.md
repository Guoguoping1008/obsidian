---
type: kanban-task
kanban_id: t_3c3f9c34
status: done
assignee: 
created: 2026-10-11 02:09 by user
completed: 2026-10-11 02:09
tags: ['kanban', '', 'done']
synced_at: 2026-12-28T04:32:24
parents: "t_0375d00e"
---

# R192.1 后端: change-password 端点 + /auth/sms/send 60s 限流

**任务 ID**: `t_3c3f9c34`  
**状态**: `done`  
**负责人**: `[[]]`  
**创建时间**: 2026-10-11 02:09 by user  
**完成时间**: 2026-10-11 02:09  

## 父任务

- `[[t_0375d00e]]`

## 任务描述

Commit 60e43cf: UserLoginController 加 POST /api/v1/user/change-password(@SaCheckLogin + ChangePasswordReq DTO + SHA256 校验)+ SmsController /auth/sms/send 加 RESEND_COOLDOWN_MS=60s + lastSent ConcurrentHashMap。部署 PID 2847,Started 119,验证全过(限流 429 + 旧密码错 400 + 新旧同 400)。

## 结果摘要

R192.1 后端 — commit 60e43cf,/change-password + /auth/sms/send 60s 限流已部署 PID 2847,Started 119,验证全过(限流 429 + 旧密码错 400 + 新旧同 400 + 未登录 401)

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
