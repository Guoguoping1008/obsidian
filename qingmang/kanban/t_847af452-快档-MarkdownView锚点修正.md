---
type: kanban-task
kanban_id: t_847af452
status: done
assignee: qingmang
created: 2026-08-28 21:09 by user
completed: 2026-08-28 21:42
synced_at: 2026-08-28T21:42:10
tags: ['kanban', 'qingmang', 'done']
workspace: E:\workspace\siliao
parents: "t_847af451"
children: ""
---

# [快档] MarkdownView 锚点解析修正

**任务 ID**: `t_847af452`
**状态**: `done`
**负责人**: `[[qingmang]]`
**父任务**: `[[t_847af451]]`

## 任务描述

`web/src/components/MarkdownView.tsx` 当前用"按章节内出现顺序累加"生成锚点
(`ch01_art001` / `ch01_art002` ...),与 mockData 和 schema 里约定的
`art001/art002`(全局编号)不一致。点击搜索结果跳到章节页锚点会失效。

**目标**:解析时读 mock/真实产物里的 `<!-- article_id: art00X -->` 注释,
直接作为段落 id。没有注释的段落不设 id(避免误导)。

## 验收标准

- 解析逻辑支持从行首 `<!-- ... article_id: art001 ... -->` 提取 ID
- 没注释的段落继续不设 id(向后兼容无注释样本)
- 点击 SearchPage 跳到 `/doc/.../chapter/...#art00X`,能 scrollIntoView 到具体段落
- 不引入新依赖

## 关联文件

- `E:\workspace\siliao\web\src\components\MarkdownView.tsx`
- `E:\workspace\siliao\web\src\pages\ChapterPage.tsx`(已有 location.hash 处理)
- `E:\workspace\siliao\web\src\lib\mockData.ts`(注释格式参照)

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
- `[[t_847af453]]` — t_847af453-快档-前端死代码清理

---

> 此任务由 Hermes kanban 系统管理,backlinks 由 graph_enhance.py 自动添加。
