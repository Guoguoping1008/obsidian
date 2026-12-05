---
type: kanban-task
kanban_id: t_847af458
status: done
assignee: qingmang
created: 2026-08-28 21:09 by user
completed: 2026-08-28 22:20
synced_at: 2026-08-28T22:20:10
tags: ['kanban', 'qingmang', 'done']
workspace: E:\workspace\siliao
parents: "t_847af451"
children: ""
---

# [对档] end-to-end ingest→graphrag→flatten→push + eval 用例

**任务 ID**: `t_847af458`
**状态**: `done`
**负责人**: `[[qingmang]]`
**父任务**: `[[t_847af451]]`

## 任务描述

跑完整数据链路并验证:

1. **修复 build/run_all.sh**(目前不存在,plan 里说要提供)
   把 `ingest.sh` + `graphrag/run.sh` + `export/flatten.py` +
   `embed_to_vectorize.py` + `push_to_r2.sh` 串起来
2. **修 build/graphrag/run.sh** bash 数组语法 bug:
   ```
   -shopt -s nullglob
   -if [ ${#input[@]} -eq 0 ]; then
   +files=(input/*.md)
   +if [ ${#files[@]} -eq 0 ]; then
   ```
3. **跑通一次完整索引**(本地):用样本 feed-law-2026.md,产出
   entities/relationships/text_units/community_reports
4. **eval 用例**:写 10 条 query → 期望命中条目的 jsonl,跑 retrieval
   recall@10 ≥ 0.7(否则调参或换 embedding)
5. **push 到 Cloudflare**(业务拍板用真实账号,否则用 wrangler dry-run
   在本地 miniflare 验证 schema + R2 写入)

## 验收标准

- `bash build/run_all.sh feed-law-2026` 退出码 0
- data/index/ 下 6 个 JSON 存在,行数 ≥ plan 阈值(entities > 5,
  relationships > 10)
- eval jsonl 跑完,recall@10 报告生成
- workers 配 `VITE_USE_MOCK=false npm run dev` 能真打到 wrangler dev

## 关联文件

- 新增 `E:\workspace\siliao\build\run_all.sh`
- `E:\workspace\siliao\build\graphrag\run.sh`(语法修)
- `E:\workspace\siliao\build\export\*.py`
- `E:\workspace\siliao\build\export\push_to_r2.sh`(jq→SQL 改成参数化)
- 新增 `E:\workspace\siliao\evals\retrieval.jsonl`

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
