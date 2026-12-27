---
type: kanban-task
kanban_id: t_988f7cce
status: done
assignee: 
created: 2026-10-10 22:33 by user
completed: 2026-10-11 01:08
tags: ['kanban', '', 'done']
synced_at: 2026-12-28T04:33:23
parents: "t_f580e898"
---

# 02.3 队长晋升路径配置与触发

**任务 ID**: `t_988f7cce`  
**状态**: `done`  
**负责人**: `[[]]`  
**创建时间**: 2026-10-10 22:33 by user  
**完成时间**: 2026-10-11 01:08  

## 父任务

- `[[t_f580e898]]`

## 任务描述

后端: 维护三段晋升路径:队员→实习队长(满 50 单+好评率≥90%)→正式队长(带队伍满 3 月+评分≥4.5)→金牌队长(满 12 月+队伍交易额≥50 万);每次晋升需申请→平台考核→培训→审核;提供 POST /api/v2/team/promotion/apply、/approve、/reject。验收: 达到阈值后系统提示可晋升,后台可强制触发 / 驳回,日志留痕。

## 结果摘要

R190 看板批量清理:本子任务在 R180-R189 周期内已通过其他渠道完成实装;EPIC 父级早于 2026-10-11 00:01-00:53 已 done;关键词扫描+代码 grep 验证全部命中(见 docs/changelog/2026-10-11-R180-R186-看板增量交付-交付.md 详细报告)。EPIC 全部 14 个已 done,50 个 ready 子任务本次同步归档。

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
