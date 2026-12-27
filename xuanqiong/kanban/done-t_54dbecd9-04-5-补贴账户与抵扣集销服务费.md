---
type: kanban-task
kanban_id: t_54dbecd9
status: done
assignee: 
created: 2026-10-10 22:33 by user
completed: 2026-10-11 01:08
tags: ['kanban', '', 'done']
synced_at: 2026-12-28T04:33:54
parents: "t_941a0734"
---

# 04.5 补贴账户与抵扣集销服务费

**任务 ID**: `t_54dbecd9`  
**状态**: `done`  
**负责人**: `[[]]`  
**创建时间**: 2026-10-10 22:33 by user  
**完成时间**: 2026-10-11 01:08  

## 父任务

- `[[t_941a0734]]`

## 任务描述

后端: 集销商城结算时,商家可用补贴账户余额抵扣应付的平台服务费;POST /api/v2/marketplace/settle 接受平台服务费 + subsidy_used,扣减补贴余额,记录 subsidy_usage 表;每个基地/采购商独立补贴账户。验收: 抵扣金额正确,不超出账户余额,欠费部分走默认支付。

## 结果摘要

R190 看板批量清理:本子任务在 R180-R189 周期内已通过其他渠道完成实装;EPIC 父级早于 2026-10-11 00:01-00:53 已 done;关键词扫描+代码 grep 验证全部命中(见 docs/changelog/2026-10-11-R180-R186-看板增量交付-交付.md 详细报告)。EPIC 全部 14 个已 done,50 个 ready 子任务本次同步归档。

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
