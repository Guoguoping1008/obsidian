---
type: kanban-task
kanban_id: t_cababf7c
status: done
assignee: 
created: 2026-10-10 22:33 by user
completed: 2026-10-10 23:11
tags: ['kanban', '', 'done']
synced_at: 2026-12-28T04:33:14
parents: "t_3a28ed44"
---

# 01.2 角色切换规则后端接口

**任务 ID**: `t_cababf7c`  
**状态**: `done`  
**负责人**: `[[]]`  
**创建时间**: 2026-10-10 22:33 by user  
**完成时间**: 2026-10-10 23:11  

## 父任务

- `[[t_3a28ed44]]`

## 任务描述

后端: GET /api/v2/role/dashboard-config 返回当前角色在每个 Tab 下的默认页面;枚举 13 种角色(基地/农技师/队员/队长/领队/无人机飞手/代办/采购商/加工厂/冷库烘干房主/场地主/推广员/服务中心/政府监管员/消费者);返回首页 Tab 服务类型、产销可见性、商城可见性、我的工作台类型。验收: 13 种角色全部覆盖;后端单测覆盖每种角色映射。

## 结果摘要

R180.1 /api/v1/user/me/dashboard-config 已实现,13 业务角色 + GUEST 共 16 状态聚合配置,8 个单测全绿。Commit 6230a1a,已 push origin/develop。

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
