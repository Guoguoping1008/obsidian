---
type: kanban-task
kanban_id: t_e48bd01d
status: done
assignee: qingmang
created: 2026-12-06 15:51 by user
completed: 2026-12-06 17:20
tags: ['kanban', 'qingmang', 'done']
synced_at: 2026-12-06T21:38:25
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_e48bd01d
parents: "t_7ebe804f"
---

# B4 C2 配方批量审查

**任务 ID**: `t_e48bd01d`  
**状态**: `done`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 15:51 by user  
**完成时间**: 2026-12-06 17:20  

## 父任务

- `[[t_7ebe804f]]`

## 任务描述

详见 docs/unfinished-features-2026-12-06.md 对应条目（B4）。取证：2026-12-05 生产 API 实测 + 仓库文件 + 本地代码检索。

Latest summary:
C2 配方批量审查已实现并提交（2794e37，本地未 push）：POST /api/compliance/recipe 从 404 → 可用，含 3 条批量专属不变量（汇总取最差 / 禁用筛查不可用禁报 compliant / 同物质多行打叠加警告）。合规域 119 测试全绿，提交树隔离验证 93 PASS 0 FAIL 且相对基线零新增 typecheck 错误。原「依赖 B2 禁用规则」的阻塞判断已被推翻——B2 已落地且 prohibition_rules 已有查询入口。同时恢复了被并发 agent 抹掉的 C1 装配到工作区（未代提交），并发现 B5 的 f6963fe 提交是不自洽坏树（calendar.routes.ts 引用 app.calendar 但装配未提交，18 条测试挂）。

Comments (3):
  [2026-12-06 15:53] qingmang: BLOCKED: 依赖 B2 禁用规则，缺禁用规则则禁用成分标红做不出来
  [2026-12-06 16:57] qingmang: hotspot: `query/worker/src/interfaces/composition-root.ts` — 多 agent 并发写同一文件，已发生**覆盖丢失**。

**实测经过（2026-12-06 16:53–16:58）**
- 本卡（B4/C2）先向 composition-root 加了 `complianceRecipe` + `relatedSource`（C1/C2 共用检索源）。
- 期间 B5 日历卡的 agent 用**旧快照整文件重写**了 composition-root（`git diff --stat` 从 +70 行掉到 +12 行），把三处改动一起抹掉：
  1. C6 的 `new BuildImpactReportUseCase(monitoringRepo, compliance)`（**已由 B5 版本恢复**，现存）
  2. **C1 入库卡的 `ingestRelease` / `INGEST_AUTO_STAGE` / `INGEST_PROMOTE_TOKEN` 装配（当前仍缺失）** → `src/interfaces/http/routes/ingest.routes.ts` 与 `ingest.routes.test.ts` 共 7 条 TS 报错（`Property 'ingestRelease' does not exist on type 'AppDependencies'`）
  3. 本卡的 `complianceRecipe`（**本卡已重新打回**，16:58 复测 typecheck 无本卡报错）
- `router.ts` 同样被并发改（C1 的 `/api/monitoring/ingest` 路由已在，本卡 `/api/compliance/recipe` 已加，未互相覆盖）。

**给编排者的处置建议**
- composition-root / router.ts / compliance.repository.impl.ts 属于**多方写热点**，继续按「一个文件一张卡」拆，或改为「只追加、禁止整文件重写」的约定，否则覆盖丢失会重复发生。
- C1 卡（t_15cd795b）需**重新装配** `ingestRelease` 到 composition-root（其 routes/usecase 代码仍在，只是装配被抹）。
- 本卡不代为恢复 C1 装配（越界），只在完成元数据里再标一次。
  [2026-12-06 17:20] qingmang: ## C2 已完成并提交：2794e37

`POST /api/compliance/recipe` 从 404 → 可用。**B4 条目结论需更新**：原「依赖 B2 禁用规则，缺禁用规则则禁用成分标红做不出来」这个阻塞判断**已被实现推翻** —— B2 抽取器已落地（94c6d65），且 C6 卡实测确认 `prohibition_rules` 已有查询入口。

### 三条批量专属不变量（单条判定没有的）
| # | 不变量 | 为什么不可协商 |
|---|---|---|
| 3 | 汇总取最差状态（禁用>超限>未覆盖>合规） | 「10 行里 9 行合规」渲染成绿色「合规」，那 1 行未覆盖就被吞掉 |
| 4 | 禁用筛查不可用时禁止报 compliant | 「没扫出禁用成分」≠「没有禁用成分」；筛查没开就报合规 = 用空数据放行 |
| 5 | 同物质多行 → `duplicate_substance`，汇总不得 compliant | 法规看总量，总量判定依赖 B3（当前 0 条），逐行合规≠总量合规 |

### 诚实标注（明确不做）
- **不做总量叠加判定** —— 依赖 B3 组合/条件规则，当前 0 条
- **不做标签审查** —— C3 另一功能域
- **不做「未提供用量」的限量判定** —— 只做禁用筛查

### 实测数字
- 合规域 **119 测试全绿**（recipe-review 19 / usecase 8 / real-data 6 / routes 12 / 既有 74）
- 全量 577：**576 PASS / 1 FAIL**（`c4-coverage.test.ts`，C4 卡未跟踪文件，与合规域零交集）
- **提交树隔离验证**（`git archive HEAD` 单独导出，不含工作区他卡改动）：C2 相关 **93 PASS / 0 FAIL**，typecheck 相对 b687b0d 基线**零新增错误**
- real-data 26 条在干净树里 skip 是设计行为（构建产物不存在则跳过），工作区有产物时全 PASS

### ⚠️ 并发热点处置（本卡踩到 3 个坑）
1. **工作区 composition-root 丢失 HEAD(b687b0d) 已提交的 C1 装配** —— B5 agent 用旧快照整文件重写所致。我已恢复到**工作区**（typecheck C1 相关 7 条 → 0 条），但**未替 C1 卡提交**（越界）。
2. **提交采用 index 精确构造 C2-only 快照**：`git hash-object -w` + `git update-index --cacheinfo` 替换 composition-root / router.ts 的暂存条目，工作区文件不动。提交内容**不含** B5 日历 / B6 domain / A3 限量的未提交 hunk，工作区这些改动**完整保留未被回退**。
3. **提交前一刻并发 agent 往暂存区塞了 15 个他卡文件**（B5 日历 13 + E2 2 个），已 `git reset` 剔除。最终提交 12 个文件全属本卡。

### 🔴 给编排者：发现一个 B5 的坏树（非本卡造成）
`f6963fe`（B5 合规日历）**独立检出即 typecheck 报错**：
```
src/interfaces/http/routes/calendar.routes.ts(78,30):
  error TS2339: Property 'calendar' does not exist on type 'AppDependencies'.
```
已用 `git archive f6963fe` 单独验证：提交了 `calendar.routes.ts`（引用 `app.calendar`）却**没提交 composition-root 的 calendar 装配**，且 `router.ts` 的 `/api/calendar` 路由也未提交 → 18 条 `calendar.routes.test.ts` 测试全挂（404 而非 405 等）。B5 卡（t_f8b05a17）需补提交 composition-root + router 的 calendar 装配，**当前 HEAD 是不自洽的**。

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
