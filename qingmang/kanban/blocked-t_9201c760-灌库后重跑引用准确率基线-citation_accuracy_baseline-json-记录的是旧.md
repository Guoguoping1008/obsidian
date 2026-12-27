---
type: kanban-task
kanban_id: t_9201c760
status: blocked
assignee: qingmang
created: 2026-12-06 23:12 by qingmang
completed: 
tags: ['kanban', 'qingmang', 'blocked']
synced_at: 2026-12-28T04:21:26
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_9201c760
parents: "t_029c2a47"
children: "t_f275849f"
---

# 灌库后重跑引用准确率基线 —— citation_accuracy_baseline.json 记录的是旧索引 article_id

**任务 ID**: `t_9201c760`  
**状态**: `blocked`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 23:12 by qingmang  

## 子任务

- `[[t_f275849f]]`

## 父任务

- `[[t_029c2a47]]`

## 任务描述

## 背景

t_029c2a47 全量重建了 `data/index/minimax/`（commit 4b5134f），15 个 article_id 消失、2 个新增。其中一条被 `evals/citation_accuracy_baseline.json` 引用：

```
02制度文件_01_（一）新产品审定_03_关于新饲料添加剂申报材料要求的公告__a019_s00
```

该 id 已不存在 —— 剥注释后文本变短，原 `__a019_s00` + `__a019_s01` 合并为单条 `__a019`。

## 现在不会坏（已核实）

`evals/citation_accuracy_baseline.json` 是**生产 API 缓存**（`eval_citation_accuracy.py` 从 `https://siliao-web.pages.dev/api` 抓的答案 + 引用），CI 用它离线复算，**不校验仓库索引**。生产 D1 仍是旧索引（灌库被 Cloudflare token 权限挡住，见 `CLOUDFLARE_D1_TOKEN`），所以基线与生产一致、当前有效。

## 触发器

**D1 用新索引重灌之后**（不是现在）。届时基线里的 article_id 与生产返回的会不一致，必须重跑：

```
python evals/eval_citation_accuracy.py --live --update-baseline
```

## 验收

1. 基线里所有 `article_id` 都能在 `data/index/minimax/articles.json` 里找到（用 `scan_dangling2.py` 复扫，期望 0 命中）
2. `citation_accuracy_report.md` 引用准确率 ≥ 95%（阈值在 `eval_citation_accuracy.py` 的 `THRESHOLD_CITATION_ACCURACY`）
3. 无引用用例占比 ≤ 20%

## 依赖

- 前置：D1 灌库（需要带 D1 Edit 权限的 API Token，存为 secret `CLOUDFLARE_D1_TOKEN`；现有 `CLOUDFLARE_API_TOKEN` 只给 Workers/Pages，D1 写返 401/403）
- 灌库 workflow：`seed-compliance.yml`；`build/export/seed.sql` 已在 t_029c2a47 重生成（gitignored，不入库）

## 边界

- 只动 `evals/citation_accuracy_baseline.json` 与它产出的 report / jsonl
- 不改 `data/index/minimax/`，不改抽取器

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
