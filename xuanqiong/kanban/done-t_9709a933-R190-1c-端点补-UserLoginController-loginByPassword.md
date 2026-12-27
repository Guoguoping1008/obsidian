---
type: kanban-task
kanban_id: t_9709a933
status: done
assignee: 
created: 2026-10-11 01:46 by user
completed: 2026-10-11 01:47
tags: ['kanban', '', 'done']
synced_at: 2026-12-28T04:32:18
parents: "t_a63bfab4"
---

# R190.1c 端点补: UserLoginController /loginByPassword

**任务 ID**: `t_9709a933`  
**状态**: `done`  
**负责人**: `[[]]`  
**创建时间**: 2026-10-11 01:46 by user  
**完成时间**: 2026-10-11 01:47  

## 父任务

- `[[t_a63bfab4]]`

## 任务描述

Commit f774a27: UserLoginController 加 @PostMapping /loginByPassword + PasswordLoginReq DTO。修复了 R190.1b commit 时端点改动没保存成功的 bug(实际文件无改动)。部署后 NoResourceFoundException 修好。

## 结果摘要

R190.1c 端点补 — commit f774a27,UserLoginController /loginByPassword 已部署,NoResourceFoundException 修复

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
