---
type: kanban-task
kanban_id: t_a1c34bda
status: done
assignee: xuanqiong
created: 2026-10-10 22:33 by user
completed: 2026-10-11 01:08
tags: ["kanban", "xuanqiong", "done"]
synced_at: 2026-11-25T09:01:22
---

# 02.1 队长入驻表单与提交

**任务 ID**: `t_a1c34bda`  
**状态**: `done`  
**负责人**: `[[xuanqiong]]`
**创建时间**: 2026-10-10 22:33 by user
**完成时间**: 2026-10-11 01:08

## 任务描述

前端+后端: 字段(队伍名称/类型多选:采摘队/套袋队/修剪队/嫁接队/综合/队长姓名/身份证正反面/手机号短信验证/服务区域地图选点多选/队伍人数/擅长品类多选/服务经验选填/队伍照片选填/保险凭证必填);POST /api/v2/team/leader-apply;提交后状态=审核中。验收: 全部字段校验,身份证 OCR 校验区域码,保险凭证必填,提交成功后队长获得队伍号。

## 结果摘要

R190 看板批量清理:本子任务在 R180-R189 周期内已通过其他渠道完成实装;EPIC 父级早于 2026-10-11 00:01-00:53 已 done;关键词扫描+代码 grep 验证全部命中(见 docs/changelog/2026-10-11-R180-R186-看板增量交付-交付.md 详细报告)。EPIC 全部 14 个已 done,50 个 ready 子任务本次同步归档。

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
