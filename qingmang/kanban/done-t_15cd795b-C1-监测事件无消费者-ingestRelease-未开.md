---
type: kanban-task
kanban_id: t_15cd795b
status: done
assignee: qingmang
created: 2026-12-06 15:52 by user
completed: 2026-12-06 17:19
tags: ['kanban', 'qingmang', 'done']
synced_at: 2026-12-06T21:38:38
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_15cd795b
parents: "t_7ebe804f"
---

# C1 监测事件无消费者（ingestRelease 未开）

**任务 ID**: `t_15cd795b`  
**状态**: `done`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 15:52 by user  
**完成时间**: 2026-12-06 17:19  

## 父任务

- `[[t_7ebe804f]]`

## 任务描述

详见 docs/unfinished-features-2026-12-06.md 对应条目（C1）。取证：2026-12-05 生产 API 实测 + 仓库文件 + 本地代码检索。

Latest summary:
独立复核 C1：不采信并发 agent 的 commit 自述，实测推翻卡片原述「src 里 0 命中」——消费者已由 94a03d3/b687b0d 实现。复核中发现并修复一起并发覆盖事故（composition-root.ts 的 C1 接线被 B5/C2 未提交版本覆盖回退，diff 一度 +27/−70，tsc 报 7 个 C1 error），按精确合并补回 5 处接线并完整保留 C2/B5 改动。验证：tsc C1 error 0、57/57 C1 专项 + 76/76 含架构测试、全量 576/577（唯一失败属 C4 未跟踪文件）、本次新写 5 项独立探针全 PASS。生产实测 C1 三端点全 404（同期监测端点 200）→ 生产未部署。上线双档均写生产 D1 属否决线，未 push/未跑迁移。

Comments (3):
  [2026-12-06 15:53] qingmang: BLOCKED: 需开 ① 入库路径，涉及生产写入
  [2026-12-06 17:16] qingmang: **B7 复核（t_ebe99437）登记技术债 —— 请在 `promote` 首次上生产前处理**

来自 B7 版本追溯独立复核（2026-12-06 实测）。两条都在 C1 的入库实现里，**已写漏但测试全绿**：

**D-B7-1（高利息）· `supersedes` 硬编码 null**
- 位置：`query/worker/src/infrastructure/persistence/d1/regulation-ingest.repository.impl.ts`
  - 第 306-309 行：先把旧版 `UPDATE doc_versions SET status='superseded' WHERE doc_id=?1 AND status='current'` ✅
  - 第 319-331 行：随后 `INSERT OR REPLACE INTO doc_versions` 的 **bind 第 10 位（`supersedes`）硬编码 `null`**（第 329 行）❌
- 后果：监测入库每产生一个新版本，**都不指回旧版**，版本谱系永久断链；上线后补数据要回溯重算。
- 修法：写新版前先 `SELECT doc_version_id FROM doc_versions WHERE doc_id=? AND status='current'`，把结果绑进 `supersedes`（不再写 null）。
- 测试缺口：`regulation-ingest.repository.test.ts` 里 `supersedes` **只出现在建表 DDL（第 130 行），没有任何断言**；谱系用例（第 344-360 行）只断言 `current`/`superseded` 各 1 条 —— 正因如此硬编码 null 才能一路绿灯（本次实跑 15 passed）。
- 本地数据侧佐证：`doc_versions` 196 行 `supersedes` **NULL 196 / 空串 0 / 非空 0**。

**D-B7-3（中利息）· `article_versions.content_hash` 写入路径硬编码 NULL**
- 位置：同文件第 340 行 `VALUES (?1, ?2, ?3, ?4, ?5, NULL)` —— 不是「数据没填」，是**代码不写**。
- 后果：ADR-007 决策 4 的指纹去重形同虚设，「这版是否真的变了」无依据。本地 `article_versions` 3162 行 `content_hash` 非空 **0**。

**hotspot**：`regulation-ingest.repository.impl.ts` 同时被 C1 / A4 / 多张 running 卡触及 —— 写入前先认领，避免并发撞车。

完整报告：`B7-版本追溯-复核-定稿-2026-12-06.md`（B7 卡附件）。
  [2026-12-06 17:19] qingmang: hotspot: `query/worker/src/interfaces/composition-root.ts` —— 装配根是所有 agent 的必争文件，本卡复核期间已发生 **2 次**「并发覆盖导致 C1 接线丢失」（`b687b0d` 修过一次，本次又发生一次）。建议派卡时明确认领该文件的改动归属；提交前必跑 `git diff --cached --stat`，提交后必跑 `npx tsc --noEmit`（装配断裂是静默的）。

**复核结论：卡片原述已被推翻**

C1 条目称「`ingestRelease` / `RegulationReleaseDetected` 在 src 里 0 命中」——**不成立**。并发 agent 的 `94a03d3` + `b687b0d` 已实现完整消费者。本卡做独立复核（不采信 commit 自述），实测：

| 项 | 结果 |
|---|---|
| tsc `--noEmit` | C1 相关 error **0**（仅剩 1 个属并发 agent 未跟踪的 `article-diff.repository.impl.test.ts`，C3 范畴） |
| C1 专项单测 | **57/57 PASS**（切分 12 / 用例 10 / 消费者 7 / 仓储 15 / 路由 13） |
| 含架构测试 R1-R5 | **76/76 PASS** |
| 全量 vitest | **576/577 PASS**，唯一失败为未跟踪的 `c4-coverage.test.ts`（C4 卡，非本卡） |
| 本次新写 5 项独立探针 | **5/5 PASS**：默认关闭不写 / 只 stage 结构上无法 promote / 异常不抛 / 异名事件忽略 / 缺 releaseKey 不写 |

**复核中发现并修复的事故**：工作区 `composition-root.ts` 的 C1 接线被并发 agent（B5 日历 / C2 配方）的未提交版本覆盖回退，`git diff HEAD` 一度 **+27/−70**，`tsc` 报 7 个 C1 error（`ingestRelease` / `INGEST_PROMOTE_TOKEN` 不存在）。已按精确合并补回 5 处接线，**完整保留** C2/B5 改动，diff 收敛为 +24/−3。

**生产实测（2026-12-06，浏览器同源 fetch）**：C1 三端点全 **404 not_found**（`/api/monitoring/ingests`、`/api/monitoring/ingest` dryRun 与 promote），同期 `/api/monitoring/releases` 与 `/api/monitoring/runs` 均 **200** → 生产未部署 C1，非网络或鉴权问题。

**未执行生产动作**：上线双档（只开暂存 / 全链路+令牌）均写生产 D1，且 `deploy.yml` 为 push 触发 = 生产部署 → 属否决线，未 push、未跑迁移、未动生产 D1。交付物本地提交 `e73ef7b`（仅 3 个自己的文件，未卷入并发 agent 暂存区）。

**交付物**：`docs/c1-review-2026-12-06.md` + `.html`（手机 375px 实测 `scrollW=clientW=375` 无横向溢出，零外部依赖，深浅色自适应）。

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
