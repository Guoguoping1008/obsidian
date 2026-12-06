---
type: kanban-task
kanban_id: t_251f6a11
status: running
assignee: qingmang
created: 2026-12-06 21:30 by qingmang
completed: 
tags: ['kanban', 'qingmang', 'running']
synced_at: 2026-12-06T21:39:29
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_251f6a11
parents: "t_68b88eb3"
---

# C3-b 条文级 diff 读端点（diffs 只写不读）

**任务 ID**: `t_251f6a11`  
**状态**: `running`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 21:30 by qingmang  

## 父任务

- `[[t_68b88eb3]]`

## 任务描述

## 背景

C3 条文级 diff 的**写入链路已完成**（commit `52c6d4f`，本地未 push）：领域层切分+三趟对齐、窄端口、D1 仓储、migration、composition-root 可选接线。

但 `regulation_release_diffs` **只写不读** —— 没有任何 API 暴露它。人拿到 `revised` 之后仍然要读全文，**「把读全文降成读一条」的业务价值没有兑现**。

## 要做什么

新增只读端点，把已落库的条文级变更暴露出来：

- `GET /api/monitoring/diffs` —— 列出条文级变更（按 detected_at 倒序，支持 `?releaseKey=` / `?limit=`）
- 响应必须带 `changes` 明细（before/after 摘录），不能只给计数 —— 只给计数等于没做定位

## 已定死的决策（不要重新发明）

1. **表不存在 → 503 `article_diff_not_seeded`**，不是 200 + 空数组。空数组会被读成「没有条文变更」，那是错的。范式照抄 `calendar.routes.ts` 的 `calendar_not_seeded`。
2. **不新建表、不改 migration**。`regulation_release_diffs` 已有全部列（`changes_json` 存完整明细），只加读路径。
3. **端口放 application 层**（`article-diff.port.ts` 追加只读方法，或新开窄读端口）—— 不要让 `ArticleSnapshotStore` 的写语义变胖导致现有 fake 全量改。
4. **架构红线**：路由层不得 import infrastructure 实现（`architecture.test.ts` 已有门禁，A3 的 `limits.routes.ts` 当前正因违反它而红）。仓储实现只能由 composition-root 注入。

## 现状取证（本次实测）

- `query/worker/src/interfaces/http/routes/monitoring.routes.ts` 实读：**0 处** diff 相关 handler
- `router.ts` 无 `/api/monitoring/diffs` 路由
- 生产 D1 未跑 `migrate_monitoring_article_diff.sql` → 端点上线即 503，直到 migration 跑完

## 验收

- 端点 200 返回明细；表不存在 503；非法 `limit` 400
- 架构门禁 19/19 不新增红
- 提交树隔离实跑（`git archive HEAD | tar -x` 到临时目录跑，不要在工作区跑——工作区混着并发 agent 的在途改动）

## ⚠️ 共享文件 hotspot

`composition-root.ts` / `router.ts` / `monitoring.routes.ts` 当前同时承载并发 agent 的 B5/A3/C5 在途改动。**禁止 `git stash`**（C6 卡已因此把别人的 C1/C2 改动带走、typecheck 报 7 错）。选择性提交用 `git hash-object -w` + `git update-index --cacheinfo` 外科式暂存，或 `git commit --only` 后核对 `git show HEAD -- <file>`。

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
