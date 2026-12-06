---
type: kanban-task
kanban_id: t_e48bd01d
status: ready
assignee: qingmang
created: 2026-12-06 15:51 by user
completed: 
tags: ['kanban', 'qingmang', 'ready']
synced_at: 2026-12-06T17:05:57
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_e48bd01d
parents: "t_7ebe804f"
---

# B4 C2 配方批量审查

**任务 ID**: `t_e48bd01d`  
**状态**: `ready`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 15:51 by user  

## 父任务

- `[[t_7ebe804f]]`

## 任务描述

详见 docs/unfinished-features-2026-12-06.md 对应条目（B4）。取证：2026-12-05 生产 API 实测 + 仓库文件 + 本地代码检索。

Comments (2):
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

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
