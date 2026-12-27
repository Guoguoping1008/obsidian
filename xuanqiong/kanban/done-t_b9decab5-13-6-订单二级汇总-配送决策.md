---
type: kanban-task
kanban_id: t_b9decab5
status: done
assignee: 
created: 2026-10-10 22:34 by user
completed: 2026-10-11 01:09
tags: ['kanban', '', 'done']
synced_at: 2026-12-28T04:34:14
parents: "t_b7188ea8"
---

# 13.6 订单二级汇总 + 配送决策

**任务 ID**: `t_b9decab5`  
**状态**: `done`  
**负责人**: `[[]]`  
**创建时间**: 2026-10-10 22:34 by user  
**完成时间**: 2026-10-11 01:09  

## 父任务

- `[[t_b7188ea8]]`

## 任务描述

后端: 一级汇总(按自提点)→ 二级汇总(按区域)→ 商家根据区域订单量决定发车;配送决策规则:区域订单量≥50单或金额≥3000元 → 整车集采;反之快递发货;自提点级订单量≥30单 → 单独发车;无自提点 → 快递发货;提供 GET /api/v2/marketplace/order/aggregation。验收: 4 个分支规则全部命中。

## 结果摘要

R190 看板批量清理:本子任务在 R180-R189 周期内已通过其他渠道完成实装;EPIC 父级早于 2026-10-11 00:01-00:53 已 done;关键词扫描+代码 grep 验证全部命中(见 docs/changelog/2026-10-11-R180-R186-看板增量交付-交付.md 详细报告)。EPIC 全部 14 个已 done,50 个 ready 子任务本次同步归档。

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
