---
type: kanban-task
kanban_id: t_94774713
status: done
assignee: qingmang
created: 2026-12-06 15:52 by user
completed: 2026-12-06 21:31
tags: ['kanban', 'qingmang', 'done']
synced_at: 2026-12-06T21:38:29
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_94774713
parents: "t_7ebe804f"
---

# B6 领域标记 domain 字段

**任务 ID**: `t_94774713`  
**状态**: `done`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 15:52 by user  
**完成时间**: 2026-12-06 21:31  

## 父任务

- `[[t_7ebe804f]]`

## 任务描述

详见 docs/unfinished-features-2026-12-06.md 对应条目（B6）。取证：2026-12-05 生产 API 实测 + 仓库文件 + 本地代码检索。

Latest summary:
B6 领域标记已实现并提交（0f729aa，本地未 push）：推翻卡片「需与 A4 同批改 schema」的阻塞判断（迁移只加列、不动 articles/向量/article_id，可独立执行）。真实缺陷是「参数被静默忽略」而非「没有字段」——router.ts 压根没传 searchParams。实现含三条硬约束：未知值 400、列未建+带参数 503、未分类显式 NULL 绝不默认成 feed。实测：单测 42 项全绿、本地 D1 副本迁移演练 35 项全 PASS、回填 74 条（feed 55/vet 18/pet 1/general 0/NULL 122）、7 部标题否决文档全 NULL、注入值 0 行。提交树隔离验证：与基线 HEAD~1 失败数完全一致（18/488/506），B6 零新增失败。ADR 编号撞车已修（0010→0011）。生产迁移+回填未做（需 D1 写权限 token），103 部待人工复核。

Comments (3):
  [2026-12-06 15:53] qingmang: BLOCKED: 需改 schema，与 A4 同批处理
  [2026-12-06 21:30] qingmang: ## B6 完成 —— 代码已提交 `0f729aa`（本地，未 push）

**先纠正卡片前置判断**：卡片原评论「BLOCKED: 需改 schema，与 A4 同批处理」**不成立**。ADR-011 §2.5 取证：迁移只是 `ALTER TABLE documents ADD COLUMN`，不动 `articles` / 不动向量 / 不动 `article_id`，**可独立于 A4 阶段 2 执行**。已按此推进。

### 真实缺陷不是「没有 domain 字段」，而是「参数被静默忽略」
`router.ts` 调 `handleDocuments(app)` **压根没传 `url.searchParams`**，handler 也没有 params 形参 → 调用方拿到 200 + 全部 196 部，**没有任何信号能察觉过滤没生效**。危害高于 404。

### 三条硬约束（都实跑验证过）
| 约束 | 实现 | 实测 |
|---|---|---|
| 未知值不得静默忽略 | 400 `invalid_domain` | 单测 8 项 |
| 列未建 + 带参数不得返回全量 | 503 `domain_not_available` | 本地 D1 副本未迁移库实跑：报 `no such column: d.domain` → 回落判定命中 |
| 未分类不得默认成 feed | 列可空、无 DEFAULT | 迁移后 196 全 NULL；封面/目录页赋领域 **0** |

### 实测数字（本地 D1 副本，源库未动）
- 迁移后 196 部全 NULL（迁移零数据改动）；重复 ALTER 报 `duplicate column name: domain`（预期）；索引 `IF NOT EXISTS` 可重入
- 回填 **74 条**高置信度 → **feed 55 / veterinary 18 / pet_food 1 / general 0 / NULL 122**
- 标题否决规则拦下 **7 部**跨领域文档，全部保持 NULL（交集 ∅）
- 恶意值 `feed' OR '1'='1` 走绑定参数 → **0 行**
- 验证脚本 **35 项全 PASS**（`verify_b6.py`）；单测 **42 项全绿**（VO 11 / 仓储 9 / 路由 8 / 响应契约 14）

### 提交树隔离验证（关键）
`git worktree` 检出 `0f729aa` 与基线 `HEAD~1` 对比：
- **失败数完全一致：18 failed / 488 passed / 506** → B6 **零新增失败**
- 基线那 18 项是 B5 calendar 依赖未提交的 composition-root 接线（`AppDependencies.calendar` 不存在），与 B6 无关
- 提交树里 `architecture.test.ts` **19 项全绿**（工作区的失败来自 A3 未提交的 `limits.routes.ts`）

### 并发事故与处置
`git add` 时暂存区被并发 agent 污染，混进 C3 的 12 个文件（`article-diff.*` / `monitoring.usecase.ts` / `composition-root.ts`）。已按精确路径 `git restore --staged` 逐个剔除，最终提交 **17 个文件全是 B6**。
`router.ts` 是热点（混着 B5 calendar / A3 limits 的 hunk）→ 用 `git hash-object -w` + `git update-index --cacheinfo` 在 index 里放「HEAD + 仅 B6 改动」，**工作区文件一个字节未动**。

### ADR 编号撞车（本次新发现并修）
B5 已占用 `docs/adr/0010-compliance-calendar-quality-gate.md`（tracked），与 B6 的 ADR 同号 → B6 改名 `0011-b6-regulation-domain-tag.md`，`schema.sql` / `migrate_domain.sql` 引用同步改 ADR-011。

### 验证脚本的一个 bug（我方脚本，非产品缺陷）
首跑报「回填语句数 75 / 更新 73 行」。定位：`doc_domains_backfill.sql` 的行尾注释 `-- section_high` 在 `;` **之后**，按 `;` 切分会把注释粘到下一条语句头部，文件末尾还多一个纯注释块（`rowcount = -1`）。剥掉行首注释后实得 **74 条 / 74 行，0 条打空** —— 产品侧无缺陷。

### 未做 / 做不到（诚实标注）
- **生产 D1 未迁移、未回填** —— 需带 D1 Edit 权限的 token（现 `CLOUDFLARE_API_TOKEN` 最小权限只给 Workers/Pages，D1 写返 401/403）
- **未 push** —— push 触发 `deploy.yml` = 生产部署，须人工拍板
- **103 部待人工复核**（52.6%）—— 复核前 `?domain=feed` 返回的是已分类子集（37.8%），不是「全部饲料法规」
- **`?domain=general` 当前必然返回空数组** —— 20 部建议 general 的全为 low 置信度，按闸门不进回填
- **未做前端领域筛选 UI**（B6 范围是 API + 数据层）
- **行级契约扩展未进基线** —— 迁移+部署后必须 `gh workflow run api-contract.yml -f update-baseline=true`（预期红，不是回归）
- **技术债 D-B6-01**：`ingest_minimax.py` / `seed.sql` 不写 domain —— **A4 阶段 2 全量重灌前必须修**，否则重灌会把 74 条冲成 NULL
  [2026-12-06 21:30] qingmang: hotspot: `query/worker/src/interfaces/http/router.ts` — 该文件的 `/api/documents` 路由段同时被 B5(calendar)、A3(limits)、B6(domain) 三个 agent 改动；B6 已用 index 级精确暂存只提交自己那 2 行，后续任何 agent 再动这段都必须先 `git diff --cached --stat` 核对自己的路径。

hotspot: `query/worker/src/interfaces/composition-root.ts` — C3/B5/A3 三张卡都往 `AppDependencies` 加依赖，且该文件当前仍是未提交状态；`git add` 时会把别人的接线一并带入（本次实测发生一次，已剔除）。

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
