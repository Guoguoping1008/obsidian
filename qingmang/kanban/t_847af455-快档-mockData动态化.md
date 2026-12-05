---
type: kanban-task
kanban_id: t_847af455
status: done
assignee: qingmang
created: 2026-08-28 21:09 by user
completed: 2026-08-28 21:48
synced_at: 2026-08-28T21:48:30
tags: ['kanban', 'qingmang', 'done']
workspace: E:\workspace\siliao
parents: "t_847af451,t_847af454"
children: ""
---

# [快档] mockData 改为动态加载切分器产物

**任务 ID**: `t_847af455`
**状态**: `done`
**负责人**: `[[qingmang]]`
**父任务**: `[[t_847af451]]`(依赖 t_847af454 先产出 markdown/)
**依赖**: 必须先完成 `[[t_847af454]]`

## 任务描述

当前 `web/src/lib/mockData.ts` 硬编码 16 条条文 + 6 章 + 3 实体,新增法规时
要手工同步两份(切分器 + mock),长期必漂。

**目标**:mockData 改为从 `data/markdown/<doc_id>/articles.json` /
`chapters.json` 动态加载(Vite import.meta.glob 或 fetch JSON)。

具体策略(取最简单):

- 在 `web/src/mocks/` 下放生成脚本 `gen_mock.py`,读 markdown 目录的
  `articles.json` + `chapters.json`,输出 `web/src/lib/mockData.generated.ts`
  (committed,前端 import 它)
- 在 `build/ingest.sh` 末尾追加一行触发 `gen_mock.py`,确保 ingest 后
  mock 也更新
- 或更激进:前端运行时 fetch `/mocks/<doc_id>.json`(放到 web/public/mocks/),
  Vite dev 直接服务,prod build 时复制

## 验收标准

- 跑 `chapter_splitter` 后,mockData 与真实产物字段一致(art_id / chapter_id)
- 删一条 chapter 后前端能立刻反映(无需改 mockData.ts)
- Vite build 通过

## 关联文件

- `E:\workspace\siliao\web\src\lib\mockData.ts`
- `E:\workspace\siliao\build\ingest.sh`
- 新增 `E:\workspace\siliao\build\export\gen_mock.py`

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
