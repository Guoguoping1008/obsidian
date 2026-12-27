---
type: kanban-task
kanban_id: t_a1f5a9cf
status: done
assignee: 
created: 2026-10-10 22:33 by user
completed: 2026-10-10 23:27
tags: ['kanban', '', 'done']
synced_at: 2026-12-28T04:32:02
parents: "t_6a169899"
---

# 07.1 个人入驻(求职者/劳务人员)

**任务 ID**: `t_a1f5a9cf`  
**状态**: `done`  
**负责人**: `[[]]`  
**创建时间**: 2026-10-10 22:33 by user  
**完成时间**: 2026-10-10 23:27  

## 父任务

- `[[t_6a169899]]`

## 任务描述

前端+后端: 表单(姓名/身份证正反面/手机号/入驻类型:求职者|劳务人员/技能标签多选/期望工作区域地图选点/期望薪资选填/分配队伍:平台分配|指定队长邀请码);POST /api/v2/recruit/personal-apply;入驻后默认角色=求职者,被匹配到队长后转劳务人员。验收: 二选一校验,分配流程跑通。

## 结果摘要

R153 已交付:server PersonalApplyEntity/PersonalApplyReq/PersonalApplyDomainService + 3 端点 + uniapp personal-apply.vue/personal-mine.vue 全实装。

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
