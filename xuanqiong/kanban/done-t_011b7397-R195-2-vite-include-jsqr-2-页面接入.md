---
type: kanban-task
kanban_id: t_011b7397
status: done
assignee: 
created: 2026-10-11 10:21 by user
completed: 2026-10-11 10:23
tags: ['kanban', '', 'done']
synced_at: 2026-12-28T04:32:53
parents: "t_caa6db82"
---

# R195.2 vite include jsqr + 2 页面接入

**任务 ID**: `t_011b7397`  
**状态**: `done`  
**负责人**: `[[]]`  
**创建时间**: 2026-10-11 10:21 by user  
**完成时间**: 2026-10-11 10:23  

## 父任务

- `[[t_caa6db82]]`

## 任务描述

commit d22870e: vite.config.ts optimizeDeps.include=[jsqr](显式预打包,否则 dynamic import 会被 tree-shake)+ src/pages/cert/verify.vue + src/pages/referral/scan-bind.vue 改用 scanCodeSafely。H5 远端 chunk jsQR.PEpEXQbU.js 已部署

## 结果摘要

R195.2 — commit d22870e,vite.config.ts optimizeDeps.include=[jsqr] + 2 页面接入。H5 chunk jsQR.PEpEXQbU.js 已部署

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
