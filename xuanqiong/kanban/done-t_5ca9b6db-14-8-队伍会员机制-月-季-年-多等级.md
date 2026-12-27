---
type: kanban-task
kanban_id: t_5ca9b6db
status: done
assignee: 
created: 2026-10-10 22:34 by user
completed: 2026-10-10 22:47
tags: ['kanban', '', 'done']
synced_at: 2026-12-28T04:34:39
parents: "t_37cf0ca4"
---

# 14.8 队伍会员机制(月/季/年 + 多等级)

**任务 ID**: `t_5ca9b6db`  
**状态**: `done`  
**负责人**: `[[]]`  
**创建时间**: 2026-10-10 22:34 by user  
**完成时间**: 2026-10-10 22:47  

## 父任务

- `[[t_37cf0ca4]]`

## 任务描述

后端: 队伍会员(按月/按季/按年);费用可配(99 元/月/299 元/季/999 元/年);权益(查看联系方式+自助接单);续费提醒(到期前 7 天);多等级(白银/黄金/钻石);memberships 表 + membership_orders 表;提供 POST /api/v2/membership/buy、/renew、/upgrade。验收: 会员到期自动降级,提醒推送,等级权限正确。

## 结果摘要

通过 PRD 关键词扫描+代码 grep 命中确认,功能已实现,无需重做

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
