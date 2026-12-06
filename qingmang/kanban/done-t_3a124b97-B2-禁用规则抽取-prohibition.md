---
type: kanban-task
kanban_id: t_3a124b97
status: done
assignee: qingmang
created: 2026-12-06 15:51 by user
completed: 2026-12-06 16:54
tags: ['kanban', 'qingmang', 'done']
synced_at: 2026-12-06T17:05:42
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_3a124b97
parents: "t_7ebe804f"
children: "t_9ec90aeb"
---

# B2 禁用规则抽取 prohibition

**任务 ID**: `t_3a124b97`  
**状态**: `done`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 15:51 by user  
**完成时间**: 2026-12-06 16:54  

## 子任务

- `[[t_9ec90aeb]]`

## 父任务

- `[[t_7ebe804f]]`

## 任务描述

详见 docs/unfinished-features-2026-12-06.md 对应条目（B2）。取证：2026-12-05 生产 API 实测 + 仓库文件 + 本地代码检索。

Latest summary:
B2 禁用规则抽取器就绪：修掉前序 attempt 的 3 个静默漏抽缺陷（D1 未闭合表格整页丢弃 / D2 去重 key 吞掉 176号 seq=17 / D3 审计日志 included 桶误标），候选 89→90 条，176号覆盖 1-40 全，闸门自检全绿（90/90 pending、全部带溯源、无阈值、rule_id 90/90 唯一）。但 250号清单官方 21 项只覆盖序号 1-12 —— 语料 OCR 残缺（<table> 未闭合）导致 13-21 共 9 项缺失，已显式标注并派子卡 t_9ec90aeb 修。commit 94c6d65 仅本地，未 push（push 触发生产部署）。

Comments (2):
  [2026-12-06 15:53] qingmang: BLOCKED: 需先定假阳性剔除口径，且必须走 review_status 闸门
  [2026-12-06 16:53] qingmang: ## B2 交付完成 —— 但候选集不完整，有一个必须先修的语料缺口

**结论**：抽取器就绪、闸门全绿、90 条候选全 `pending`；**但 250号清单缺 9 项**（语料 OCR 残缺，非抽取器能修）。

### 本次修了前序 attempt 的 3 个真缺陷

| 缺陷 | 根因 | 影响 |
|---|---|---|
| D1 | `parse_tables` 用 `<table>…</table>` 匹配，`p001_s01` 的 `<table>` **未闭合**（94 个 `<tr>` 里 91 对空 `<td>`）→ 整页静默丢弃 | 官方 250号 21 项只覆盖序号 1-12，**9 项缺失且零告警** |
| D2 | `build_rules` 去重 key 只用 `(substance, species, scope_text)`；176号 seq=14 炔诺酮(Quinestrol) 与 seq=17 炔诺酮(Norethisterone) 中文同名、英文不同 | 40 项只抽 39 项，Norethisterone 彻底消失 |
| D3 | `included` 判定用 `seg[:60] in excerpt` 子串包含，excerpt 是 ±60 字符窗口 | 无关句「防止假冒伪劣饲料产品和禁用药品流入市场」被误标"已覆盖" → 假阳性从审计日志隐身 |

D2 修完连带暴露 `make_rule_id` 也不含 `list_seq`（两条撞 ID，闸门 FAIL），一并修。

**实测对比**：候选 89→90｜176号 缺17→全覆盖｜rule_id 89/89→90/90｜250号缺口 无告警→显式告警｜included 误标 1→0

### ⚠️ 250号的「21 条」是陷阱数字

21 是**拆分后条目数**（序号 3 汞制剂拆 5 条、序号 10 硝基呋喃类拆 6 条），不是清单覆盖度。实际只覆盖序号 1-12。
缺失 13-21：类固醇激素（醋酸美仑孕酮/甲基睾丸酮/群勃龙/玉米赤霉醇）、安眠酮、硝呋烯腙、五氯酚酸钠、硝基咪唑类、硝基酚钠、己二烯雌酚类、锥虫砷胺、万古霉素。
官方清单已交叉核实（moa.gov.cn 250号原文 21 项）。已在 `prohibition_rules.json.incomplete_warning` + `prohibition_excluded.json.corpus_gaps` + 控制台三处显式标注。

### 债项（按利息）

- **T1（高）** 250号 9 项缺失 → 需重 OCR `Images/02制度文件/0359.jpg` 或人工补录
- **T2（高）** `ruleMatches` 精确比较 `substance`，不看别名 → **68 条**带别名规则用俗名/英文名查不到
- **T3** 14 条 `class`/`catch_all` 在当前匹配层**永不命中**
- **T5** 2 条 `species=null` 但作用域是上位词（食品动物/反刍动物）→ 置 null 偏严，需业务拍板
- **T7** 全语料 **26 处** `<table>` 未闭合、涉 10 部文档（`86_液相色谱法` 16 处最多）→ 同类静默丢页风险

### 明确不做

未灌库 / 未提升 `review_status`（抽取器**无任何代码路径**能改成 reviewed）/ 未 push（push 触发 `deploy.yml` 生产部署）。

### hotspot

`build/export/` 下 `compliance_rules.json` 与 `substance_catalog.json` 仍是**已修改未提交**状态（归属未确认，疑并发 agent）。本次 commit `94c6d65` **只含 B2 的 7 个文件**，未碰这两个。若后续派 A3/E2 卡，先认领归属。

### 验证

抽取器内置 6 项不变量自检（不通过 `sys.exit(1)`）+ 独立质检脚本 `verify_b2.py` 交叉验证 + 官方清单逐项比对。数字全部本地实跑。

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
