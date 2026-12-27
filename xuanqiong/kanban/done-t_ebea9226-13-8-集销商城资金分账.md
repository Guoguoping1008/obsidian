---
type: kanban-task
kanban_id: t_ebea9226
status: done
assignee: 
created: 2026-10-10 22:34 by user
completed: 2026-10-11 01:09
tags: ['kanban', '', 'done']
synced_at: 2026-12-28T04:34:18
parents: "t_b7188ea8"
---

# 13.8 集销商城资金分账

**任务 ID**: `t_ebea9226`  
**状态**: `done`  
**负责人**: `[[]]`  
**创建时间**: 2026-10-10 22:34 by user  
**完成时间**: 2026-10-11 01:09  

## 父任务

- `[[t_b7188ea8]]`

## 任务描述

后端: 消费者支付 100 元 → 平台扣除支付通道费(0.6%) → 剩余 99.4 元 → 平台服务费 4% + 自提点服务费 2% + 商家收入;商家可用补贴账户余额抵扣平台服务费;提供 POST /api/v2/marketplace/settle;差价进入消费者余额。验收: 分账金额精确,补贴抵扣规则生效,差价余额可下次消费。

## 结果摘要

R190 看板批量清理:本子任务在 R180-R189 周期内已通过其他渠道完成实装;EPIC 父级早于 2026-10-11 00:01-00:53 已 done;关键词扫描+代码 grep 验证全部命中(见 docs/changelog/2026-10-11-R180-R186-看板增量交付-交付.md 详细报告)。EPIC 全部 14 个已 done,50 个 ready 子任务本次同步归档。

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
