---
type: kanban-task
kanban_id: t_251f6a11
status: done
assignee: qingmang
created: 2026-12-06 21:30 by qingmang
completed: 2026-12-06 22:32
tags: ['kanban', 'qingmang', 'done']
synced_at: 2026-12-06T23:00:46
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_251f6a11
parents: "t_68b88eb3"
---

# C3-b 条文级 diff 读端点（diffs 只写不读）

**任务 ID**: `t_251f6a11`  
**状态**: `done`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 21:30 by qingmang  
**完成时间**: 2026-12-06 22:32  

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


Latest summary:
C3-b 完成(commit 1d432a8,本地未 push):新增 GET /api/monitoring/diffs 暴露条文级变更,响应带 changes 明细(before/after 摘录)。读端口单独开在 application 层(ArticleDiffReader),写端口 ArticleSnapshotStore 未动,现有 fake 零改动;路由独立成文件未碰共享的 monitoring.routes.ts。提交树隔离实跑:typecheck 0 错误、架构门禁 19/19、全量 681/681;真 SQL 端到端 5 项全绿。生产 D1 未跑 migration → 端点上线即 503;未 push(push 即生产部署)。

Comments (1):
  [2026-12-06 22:32] qingmang: hotspot: `query/worker/src/interfaces/composition-root.ts` + `query/worker/src/interfaces/http/router.ts` — 两个文件同时承载 B5(calendar)/A3(limits) 接线;C3-b 只加了 9 行/22 行,后续再动这两个文件仍会撞。

## C3-b 完成(commit `1d432a8`,本地未 push)

**新增读路径**:`GET /api/monitoring/diffs`

| 层 | 文件 | 说明 |
|---|---|---|
| application | `article-diff.port.ts` | 新开窄读端口 `ArticleDiffReader` + `ArticleDiffNotSeededError`(写端口 `ArticleSnapshotStore` 一字未动 → 现有 fake 不用改) |
| application | `article-diff.query.usecase.ts`(新) | `ListArticleDiffsUseCase`:钳制 limit / 多取 1 条判 `hasMore` / 组装视图 |
| infrastructure | `article-diff.repository.impl.ts` | 同一个 D1 仓储类同时实现写端口与读端口,按 `detected_at DESC, diff_id DESC` |
| interfaces | `routes/article-diff.routes.ts`(新) | 独立文件,**没碰共享的 `monitoring.routes.ts`** |
| interfaces | `router.ts` / `composition-root.ts` | 各加最小接线(仓储实例写读共用) |

## 契约(按卡片定死的决策)

- 响应带 `changes` 明细(before/after 摘录)—— 只给计数等于没做定位
- 表不存在 → **503 `article_diff_not_seeded`**(不是 200 + 空数组);表存在但 0 条 → 200 + 空数组
- 非法 `limit`(0 / 负数 / 小数 / 非数字 / 超 200)→ **400**,且不查库
- 不新建表、不改 migration

## 实测数字(全部隔离树实跑,非工作区)

- **提交树隔离实跑**(`git archive HEAD | tar -x`):typecheck **0 错误**、架构门禁 **19/19**、全量 **681/681**
- **真 SQL 端到端**(node:sqlite + 真 migration SQL + 真写路径 + 真路由链路)5 项全绿:未迁移真库 503 / 真读写回 before-after 摘录 / 倒序 / releaseKey 过滤 / limit+hasMore / 非法 limit 400
- 新增测试 32 项(用例 8 + 仓储读 9 + 路由契约 15)

## ⚠️ 两个坑(已按规矩处理)

1. **HEAD 在我干活期间前移**(`66495a8` B5 + `ca9d043` A3 恰好改了 `router.ts`/`composition-root.ts`)。按旧 base 算出的 blob 提交会**静默回退别人的接线** —— 查 `git log <base>..HEAD -- <路径>` 发现后重建隔离树再提交。提交版已回读核对:B5/A3 接线完整保留。
2. 提交用**私有索引**(`GIT_INDEX_FILE`),提交后把共享索引对齐到 HEAD + `git checkout HEAD -- <paths>` 同步工作区,避免别人的 `git commit` 把本改动回退。

## 未做(需拍板)

- **生产 D1 未跑 `migrate_monitoring_article_diff.sql`** → 端点上线即 503,直到 migration 跑完(D1 写权限 token 仍缺)
- **未 push**(push 触发 deploy.yml = 生产部署,须人工拍板)

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
