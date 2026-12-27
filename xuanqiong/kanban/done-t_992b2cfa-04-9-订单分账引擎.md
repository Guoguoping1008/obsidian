---
type: kanban-task
kanban_id: t_992b2cfa
status: done
assignee: 
created: 2026-10-10 22:33 by user
completed: 2026-10-11 01:08
tags: ['kanban', '', 'done']
synced_at: 2026-12-28T04:34:02
parents: "t_941a0734"
---

# 04.9 订单分账引擎

**任务 ID**: `t_992b2cfa`  
**状态**: `done`  
**负责人**: `[[]]`  
**创建时间**: 2026-10-10 22:33 by user  
**完成时间**: 2026-10-11 01:08  

## 父任务

- `[[t_941a0734]]`

## 任务描述

后端: 服务完成/验收确认后,平台自动分账:平台服务费→平台账户、领队管理佣金→领队钱包、队员执行佣金→队员钱包、代办撮合佣金→代办钱包、基地应得→基地钱包;异步任务由 OrderSettleJob 触发;提供 POST /api/v2/settle/run?orderId。验收: 分账金额精确到分,失败重试,幂等不重复。

## 结果摘要

R190 看板批量清理:本子任务在 R180-R189 周期内已通过其他渠道完成实装;EPIC 父级早于 2026-10-11 00:01-00:53 已 done;关键词扫描+代码 grep 验证全部命中(见 docs/changelog/2026-10-11-R180-R186-看板增量交付-交付.md 详细报告)。EPIC 全部 14 个已 done,50 个 ready 子任务本次同步归档。

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
