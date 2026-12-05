---
type: kanban-task
kanban_id: t_847af456
status: done
assignee: qingmang
created: 2026-08-28 21:09 by user
completed: 2026-08-28 21:48
synced_at: 2026-08-28T21:48:30
tags: ['kanban', 'qingmang', 'done']
workspace: E:\workspace\siliao
parents: "t_847af451,t_847af452,t_847af453,t_847af455"
children: ""
---

# [快档] 前端 npm install + build 验证

**任务 ID**: `t_847af456`
**状态**: `done`
**负责人**: `[[qingmang]]`
**父任务**: `[[t_847af451]]`
**依赖**: `[[t_847af452]]` `[[t_847af453]]` `[[t_847af455]]` 完成

## 任务描述

前面债项清理完后,装依赖并跑一次完整 build,验证:
- TypeScript 类型检查通过(`tsc` 阶段)
- Vite build 成功,产出 dist/
- dist 体积报告(瘦身效果)
- 启动 dev server,人工 smoke 1-2 条交互

## 验收标准

- `cd web && npm install` 退出码 0
- `npm run build` 退出码 0,无 TS 错误
- dist/ 存在且 < 500KB(目标 < 300KB 算优秀)
- `npm run dev` 起 vite,手动访问 / 能看到 mock 文档
- 不需要任何真实后端

## 关联文件

- `E:\workspace\siliao\web\package.json`
- `E:\workspace\siliao\web\tsconfig.json`

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。

## 相关链接
**相关实体**:[[青芒]] · [[青芒 CTO]] · [[CTO]] · [[Hermes Agent]] · [[Kanban 系统]] · [[RAG]] · [[multi-agent]]
**相关概念**:[[RAG]] · [[向量数据库]] · [[Embedding 模型]] · [[Chunking 策略]] · [[Reranking]] · [[评测体系]]
**本目录其他任务**:
- `[[t_847af454]]` — t_847af454-快档-跑章节切分器
- `[[t_aaf76b60]]` — done-t_aaf76b60-玄穹-青芒-为玄穹独立站设计-RAG-知识库架构-顾问任务
- `[[t_e9e081ac]]` — done-t_e9e081ac-RAG-智能客服架构
- `[[t_847af451]]` — t_847af451-siliao-按步骤生产
- `[[t_847af452]]` — t_847af452-快档-MarkdownView锚点修正

---

> 此任务由 Hermes kanban 系统管理,backlinks 由 graph_enhance.py 自动添加。
