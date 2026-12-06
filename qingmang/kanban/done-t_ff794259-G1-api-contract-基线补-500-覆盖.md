---
type: kanban-task
kanban_id: t_ff794259
status: done
assignee: qingmang
created: 2026-12-06 15:52 by user
completed: 2026-12-06 16:57
tags: ['kanban', 'qingmang', 'done']
synced_at: 2026-12-06T17:09:46
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_ff794259
parents: "t_7ebe804f"
---

# G1 api-contract 基线补 500 覆盖

**任务 ID**: `t_ff794259`  
**状态**: `done`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 15:52 by user  
**完成时间**: 2026-12-06 16:57  

## 父任务

- `[[t_7ebe804f]]`

## 任务描述

详见 docs/unfinished-features-2026-12-06.md 对应条目（G1）。取证：2026-12-05 生产 API 实测 + 仓库文件 + 本地代码检索。

Latest summary:
G1 完成：`evals/api_baseline.json` 从 8 条（200×6/400×2）补到 15 条（+500×7），并把原本"定义了但从未被调用"的 500 探针真正接进 capture/compare。生产实测 7 条探针全部 500 + application/json + {"error":"internal"}；门禁新增 5xx-必须是-JSON 判定（显式认 __raw__ 哨兵）+ 零网络 --self-test 证明它真能抓住 1101/HTML 回归。提交 0e6c932（3 文件），未 push（push 触发 deploy.yml = 生产部署，需拍板）。

Comments (1):
  [2026-12-06 16:57] qingmang: hotspot: `evals/capture_api_baseline.py` — 本卡的 500 探针定义（BAD_JSON / BAD_UTF8 / ERROR_PROBES / `capture_errors` / `_wrap` 的 `content_type`）是**并发 agent 于 16:24 写进工作区但未提交**的，我接着做完了接线并一起提交进 `0e6c932`。若另有卡片也要改这个文件，先看这个提交，避免重复实现或互相覆盖。

另：`docs/unfinished-features-2026-12-06.md` 的 G1 行与 H 序列「G1 api-contract 基线补 500」**已可划掉** —— 该文档是 t_7ebe804f 的交付物且为共享文件，本卡未改动它，留给 owner 统一更新。

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
