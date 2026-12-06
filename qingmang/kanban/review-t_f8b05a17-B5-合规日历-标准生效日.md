---
type: kanban-task
kanban_id: t_f8b05a17
status: review
assignee: qingmang
created: 2026-12-06 15:52 by user
completed: 
tags: ['kanban', 'qingmang', 'review']
synced_at: 2026-12-07T01:03:04
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_f8b05a17
parents: "t_7ebe804f"
---

# B5 合规日历（标准生效日）

**任务 ID**: `t_f8b05a17`  
**状态**: `review`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 15:52 by user  

## 父任务

- `[[t_7ebe804f]]`

## 任务描述

详见 docs/unfinished-features-2026-12-06.md 对应条目（B5）。取证：2026-12-05 生产 API 实测 + 仓库文件 + 本地代码检索。

Latest summary:
B5 合规日历已按「对档」实现并本地验证：独立表 regulation_effective_dates（只增不改，不碰 documents.effective_date）+ 领域层生效日质量分级（verified 59 / inferred 48 / suspect 42）+ 只读 GET /api/calendar（默认只出 verified、非 verified 强制 disclaimer、表不存在返 503）+ ADR-0010。commit f6963fe（本地 12 文件/2071 行，未 push）。生产未迁移，生产 /api/calendar 现返 503，须与 A4 阶段 2 重灌窗口同批拍板；calendar 在 composition-root/router 的接线因同文件含并发 agent 未完成改动而未随本 commit 提交。

Comments (4):
  [2026-12-06 15:53] qingmang: BLOCKED: 依赖 E2 生效日抽取（effective_date 196/196 全 NULL）
  [2026-12-06 16:22] qingmang: ## B5 开工前取证结论（2026-12-06 实测，纠正父任务 2 处过时数字）

### 1. 前置 E2 已就绪，但父任务数字过时
`build/export/doc_dates.json` 实测 **196 条**：
- `effective_date` **142/196**（父任务记 109 —— 抽取器在父任务完成后被并发 agent 继续跑过，**以 142 为准**）
- `publish_date` **122**（父任务记 94）、`doc_number` **174**（一致）
- 置信度：high **48** / medium **14** / low **80** / 无 **54**
- 格式全部 `YYYY-MM-DD`（0 条格式异常），范围 1998-10-15 ~ 2023-10-01
- `doc_id` 与本地 D1 `documents` **196/196 全对齐**，title 0 处不一致

### 2. 🔴 决定日历形态的硬事实：0 条未来生效日
`effective_date > 2026-12-06` 的记录 = **0 条**，最大生效日 2023-10-01。
→ 合同设想的「即将生效 / 到期提醒」在现有语料下**恒为空集**。日历只能是「已生效法规时间轴」，不是「预警」。
→ 与 F 类「换证/年检提醒不做」同源：语料是 2023 版汇编快照，无未来事件。

### 3. 🔴 4 类生效日数据缺陷（错误生效日比 404 更危险）
| 缺陷 | 数量 | 样例 |
|---|---|---|
| F1 生效日 **早于** 发布日 | **2** | 饲料原料目录 pub 2012-06-01 / eff 2012-01-01；兽药管理条例 pub 2005-08-31 / eff 2004-11-01 |
| F2 `hit_count=0`（原文无施行句，按「公布日惯例」**推断回填**） | **73**（low 70 + medium 3） | 60 条「仅见文末落款成文日期，按惯例回填」 |
| F3 evidence 跨文档串味（含 `# 下一篇文档标题`） | **36** | 兽药管理条例 evidence 末尾带 `# 新兽药研制管理办法 ## 农业部令第55号` |
| F4 标准号年份 < 生效年份（抽到**修改单**生效日） | **1** | GB 10648—2013 抽成 2021-01-01（那是 2020-12-24 批准的**修改单**实施日，非 2013 版标准生效日） |
| 另：多候选日期 `all_dates>1` | **4** | 兽药管理条例 [2004-11-01, 2005-11-01] |

F1/F4 是**确定的错值**；F2/F3 是**推断值**（不可当事实展示）。

### 4. 「标准生效日」名不副实
B5 标题是「标准生效日」，但 `04标准及标准目录` 仅 **5 部**，有生效日的 **1 部**（且是 F4 错值）。
生效日实际集中在 `02制度文件` **112/139**、`03相关法律法规文件` **28/32**、封面/目录 **0/19**（正确，is_toc 不该有生效日）。
→ 日历主体是**制度文件/法规**，不是标准。标准类生效日需另做（标准正文常无「自X起施行」句式）。

### 5. 基线
worker 测试 **325 passed / 21 files**（改动前）。本地 D1 可读写（`wrangler d1 execute --local` 实测 196 部）。

### 6. 不可逆边界
灌库（写 `documents.effective_date`）= 改生产 D1 = 父任务已登记「须与 A4 阶段 2 重灌窗口一起拍板」。**本卡不写生产、不 push**（push 触发 deploy.yml = 生产部署）。

→ 实施方案见下条评论。
  [2026-12-06 16:23] qingmang: ## B5 实施方案（双档，含快照口径）

**数据快照**：`doc_dates.json` md5 `8289ecc0b2fb00861148544629e0c6af`（16:23）。⚠️ 该文件正被并发 agent 重跑（16:22-16:23 我观测到 effective_date 142→149、doc_number 174→176）。**本卡所有数字以该 md5 快照为准**，不引用父任务数字。

### 快照实测（196 条）
| 项 | 值 |
|---|---|
| `effective_date` 有值 | **149/196** |
| `publish_date` 有值 | **146** · `doc_number` **176** |
| 置信度 | high 48 / medium 26 / low 75 / 无 47 |
| 格式 | 全部 `YYYY-MM-DD`，0 异常 |
| 范围 | 1998-10-15 ~ **2023-10-01** |
| **未来生效日（>2026-12-06）** | **0 条** |
| `is_toc` 封面/目录 | 19 部全部无生效日（**正确**，不该有） |
| 生效日分布 | 02制度文件 119 · 03相关法律法规 28 · 01法规 1 · **04标准 1** |

### 质量分级（本卡定义，纯规则可复算）
`verified` **59** / `inferred` **48** / `suspect` **42**
| flag | 数量 | 判为 |
|---|---|---|
| `no_effective_clause`（hit_count=0，原文无施行句，按惯例回填） | 72 | inferred（无其它 flag 时） |
| `evidence_spans_documents`（evidence 含 `# 下一篇文档标题`，串味） | 28 | suspect |
| `effective_before_publish`（生效日早于发布日） | **11** | suspect |
| `multiple_candidate_dates`（all_dates>1） | 4 | suspect |
| `standard_year_before_effective`（标准号年份 < 生效年份） | 1 | suspect |

⚠️ 上一版取证写「effective_before_publish = 2 条」是**在旧快照上算的**。快照更新后为 **11 条**，其中多数是税收文件「自2010年1月1日起执行」但 2010-02-20 才发文——**回溯适用是真实立法现象，不是抽取错误**。所以该 flag 只能标 suspect 待核，不能直接判错。

### 两档方案

**快档 · 只读日历（不灌库）**
- 形态：`GET /api/calendar` 直接读 `documents.effective_date`（当前本地/生产均 NULL）→ **恒返回空集**，无价值。
- 实际可交付：新增独立表 `regulation_effective_dates`（**只增不改**，不碰 `documents`），灌本地 D1，暴露只读日历 API + 质量分级 + evidence 溯源。
- 成本：约 1.5 天。风险：**推断/可疑值被当事实展示**（73 条 low + 42 suspect）。
- 迁移路径：表独立，后续 A4 阶段 2 重灌 `documents` 不受影响；生产灌库另拍板。

**对档 · 日历 + 质量闸门（推荐）**
- 同上，但 API 契约**强制**携带 `quality`（verified/inferred/suspect）+ `flags[]` + `evidence` + `article_id`，默认 `?quality=verified` 只出 59 条可溯源记录；`inferred`/`suspect` 需显式参数才返回，且响应带 `disclaimer`。
- 领域层做分级纯函数（可单测），不塞 SQL 层。
- 成本：约 2.5 天。风险：低。技术债：无（分级规则写在领域层，随数据修正自动重算）。

**否决线（CTO）**
1. 🔴 **不写生产 D1**：灌 `regulation_effective_dates` 到生产 = 改生产数据，须与 A4 阶段 2 重灌窗口一起拍板。本卡只在本地 D1 灌。
2. 🔴 **不 push**：push 触发 `deploy.yml` = 生产部署。
3. 🔴 **不把 inferred/suspect 当生效日展示**：合规日历给错生效日比 404 更危险（用户会据此判断「现在是否合规」）。
4. 🟡 **「标准生效日」名不副实**：`04标准及标准目录` 仅 5 部、唯一有生效日的 GB 10648—2013 还是 suspect（2021-01-01 是修改单实施日）。标准类生效日需另立项，不在本卡。

**本卡执行**：对档，本地实现 + 本地 D1 灌库 + 单测 + 本地 e2e 实测，**不写生产、不 push**。

**明确不做**：换证/年检提醒（F 类，语料无企业证件到期日）；未来生效预警（0 条未来日期，恒空）。
  [2026-12-06 17:17] qingmang: ## B5 实施完成（对档 · 本地已验证 · 未 push）

**commit `f6963fe`**（本地，12 文件 / 2071 行新增；pathspec 提交，未带走并发 agent 的 staged 内容）。

### 落地内容
| 层 | 文件 | 作用 |
|---|---|---|
| 领域 | `domain/regulation/effective-date.vo.ts` + test(25) | 分级纯函数：verified / inferred / suspect + 5 类 flag |
| 应用 | `application/calendar/{calendar.usecase.ts, calendar.repository.ts}` | 只读用例 + 质量闸门（默认只出 verified，非 verified 强制 disclaimer） |
| 基础设施 | `infrastructure/persistence/d1/calendar.repository.impl.ts` + test(7) | 只读仓储；表不存在 → `CalendarNotSeededError` |
| 接口 | `interfaces/http/routes/calendar.routes.ts` + test(19) | `GET /api/calendar`；非法参数 400；not_seeded 503 |
| 迁移/灌库 | `query/worker/migrate_calendar.sql`、`build/export/seed_calendar.py`、`calendar_effective_dates.sql` | 只增不改；灌库脚本**无 `--remote`** |
| 决策 | `docs/adr/0010-compliance-calendar-quality-gate.md` | 双档评估 / 否决线 / 数据源裁定 / 技术债台账 |

### 实测证据（全部本次实跑）
- **单测**：B5 三个测试文件 **51 passed**（25 + 7 + 19）。
- **本地 D1 灌库**：`regulation_effective_dates` **196 行**（有生效日 **149** / `is_toc` **19**）；回读核对 `documents` **196 行且 effective_date 仍 0/196 非空**、`articles` **3162 未动** → 「只增不改」成立。
- **端到端**（`wrangler dev --local` 8791）：
  - 默认 → `count=59`、`disclaimer=null`、`as_of=2026-12-06`、`future=0`
  - `quality=all` → 149 条 + 顶层 disclaimer；`inferred` 48 / `suspect` 42
  - `scope=02制度文件` → 100（= 默认 limit 100 截断，实际 119）/ `04标准及标准目录` → 1 / `01法规` → 1
  - `from/to`/`order=asc`/`limit=999`（封顶）均生效；`quality=bad`/`order=up`/`limit=0`/`from=2021-02-30` → **400**
  - **空库（未迁移）→ 503 `calendar_not_seeded`**（不是空日历）
  - 每条 entry 都带 `quality` / `flags` / `evidence` / `article_id` / `disclaimer`（契约字段缺失数 0）

### 关键裁定：`doc_dates.json`(v1) vs `doc_dates_v2.json`(v2)
双向 diff 196 条（`doc_id` 全交集）：`effective_date` **仅 4 处不同**，**v1 3 条更对、v2 1 条更对**。
- v1 对 / v2 回归：税收优惠农产品初加工（v1 `2008-01-01` 命中原文施行句，v2 改落款回填）、进口饲料登记材料（v1 `2014-07-01`，v2 `2014-06-05`）、进口兽药管理目录（v1 `2022-02-10`，v2 直接 `null`）。
- v1 错 / v2 对：《农业部办公厅关于贯彻落实饲料行业管理新规…》—— v1 取 `2012-05-01`，那是**引用《条例》的施行日**（串味误抽）；v2 取落款 `2012-11-27`。
- `doc_number` **40 处**、v2 更对（现行文号 vs 历史公布文号）；`publish_date` **11 处**、v2 多数更对。

→ **B5 灌库保持 v1**（消费 effective_date，v1 净正确率更高）；v2 的文号/发布日修正留给 E3 拍板。那 1 条 v1 错值已被分级兜住（同时命中 `evidence_spans_documents` → 落 `suspect`，默认不出日历）。

### 顺手修掉的缺陷
`seed_calendar.py` 引用的 `docs/adr/0008-compliance-calendar-quality-gate.md` **不存在**（0008 已被「监测通知通道」占用）→ 新建 **ADR-0010** 并改正引用。

### 未做 / 需拍板
1. 🔴 **生产未迁移**：生产 D1 无 `regulation_effective_dates` 表 → 生产 `/api/calendar` 现在会返 **503**。建表+灌库属写生产，须与 **A4 阶段 2 重灌窗口**同批拍板。
2. 🔴 **未 push**（push 触发 `deploy.yml` = 生产部署）。
3. ⚠️ **calendar 接线未随本 commit 提交**：`composition-root.ts` / `router.ts` 里 calendar 的接线在工作区生效（e2e 已验证），但这两个文件同时含并发 agent 的 **B6/C2/C1 未完成改动**，且 **C1 ingest 测试当前 7 红** → 等其完成一并提交，避免把红的半成品带进历史。

### 全量测试归属
`npx vitest run` → **570 passed / 7 failed**。7 个失败全在 `ingest.routes.test.ts`(C1, 6) 与 `c4-coverage.test.ts`(C4, 1) —— **属并发 agent 范围，非 B5**；B5 三个文件 51 项全绿。`tsc --noEmit` 报的错也全在 `ingest.routes.ts` / `article-diff.repository.impl.test.ts`（同样非 B5）。

**hotspot**：`query/worker/src/interfaces/http/router.ts` — 本卡 calendar 接线与并发 agent 的 B6/C2/C1 改动同文件，再有第 4 个 agent 动它必撞；`query/worker/src/interfaces/composition-root.ts` 同理（已有「上一次提交被并发暂存覆盖」的前科，见 b687b0d）。

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
