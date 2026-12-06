---
type: kanban-task
kanban_id: t_9ec90aeb
status: done
assignee: qingmang
created: 2026-12-06 16:53 by qingmang
completed: 2026-12-06 21:17
tags: ['kanban', 'qingmang', 'done']
synced_at: 2026-12-06T21:37:27
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_9ec90aeb
parents: "t_3a124b97"
children: "t_aa56960d,t_e0b33d69"
---

# B2-T1 250号清单 9 项缺失 —— 重 OCR 0359.jpg 或人工补录

**任务 ID**: `t_9ec90aeb`  
**状态**: `done`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 16:53 by qingmang  
**完成时间**: 2026-12-06 21:17  

## 子任务

- `[[t_aa56960d]]`
- `[[t_e0b33d69]]`

## 父任务

- `[[t_3a124b97]]`

## 任务描述

## 问题

农业农村部公告第250号《食品动物中禁止使用的药品及其他化合物清单》官方 **21 项**，本地语料只 OCR 出**序号 1-12**，13-21 共 **9 项缺失**。

这是 **B2 禁用规则抽取的已知召回缺口**（详见 `docs/b2-prohibition-extraction-2026-12-06.md` §T1）。

## 根因（已取证）

`minimax/02制度文件/04_（四）使用管理/53_食品动物中禁止使用的约品和其他化合物清单/0359.md`：

- `<table>` **未闭合**（`</table>` 缺失，末尾被 OCR 成 `</药`）
- 828 行里只有 **1 行有内容**，其余 91 对 `<td></td>` 全空
- 唯一残留非空单元格：`Melengestrol Acetate`（属官方序号 13）
- 同目录 `0358.md` 完整覆盖序号 1-12（表格闭合正常）

抽取器 `parse_tables()` 用 `<table>…</table>` 匹配 → 该页整页被丢弃。已加 `detect_unclosed_tables()` 显式告警，但**抽取器无法自愈** —— 语料本身缺内容。

## 缺失的 9 项（官方原文，已核实）

| 序号 | 内容 |
|---|---|
| 13 | 类固醇激素：醋酸美仑孕酮（Melengestrol Acetate）、甲基睾丸酮（Methyltestosterone）、群勃龙（去甲雄三烯醇酮）（Trenbolone）、玉米赤霉醇（Zeranol） |
| 14 | 安眠酮（Methaqualone） |
| 15 | 硝呋烯腙（Nitrovin） |
| 16 | 五氯酚酸钠（Pentachlorophenol sodium） |
| 17 | 硝基咪唑类：洛硝达唑（Ronidazole）、替硝唑（Tinidazole） |
| 18 | 硝基酚钠（Sodium nitrophenolate） |
| 19 | 己二烯雌酚（Dienoestrol）、己烯雌酚（Diethylstilbestrol）、己烷雌酚（Hexoestrol）及其盐、酯 |
| 20 | 锥虫砷胺（Tryparsamile） |
| 21 | 万古霉素（Vancomycin）及其盐、酯 |

官方来源：`https://www.moa.gov.cn/gk/tzgg_1/gg/202001/t20200106_6334375.htm`

## 两条路（选一）

**快档 · 人工补录**（约 1-2 小时）
- 直接把上表 9 项写进 `0359.md`（或新建补录 md），保持 `<table>` 结构闭合
- 风险：手抄可能引入物质名/英文名错字；无 OCR 证据链
- 成本：低，但需人核对原文

**对档 · 重 OCR**（约 0.5-1 天）
- 源图在：`Images/02制度文件/0359.jpg`（6.3 MB，2026-10-25 入库）
- 重跑 OCR → 修表格闭合 → 重跑 `extract_prohibition_rules.py`
- 风险：同页 OCR 可能再次失败（该页版式可能有装订沟/折痕/跨页）
- 成本：中等，但有证据链

**建议**：先重 OCR 一次（成本可控），失败再走人工补录。

## 验收标准

1. `0359.md`（或补录文件）的 `<table>` **闭合**，13-21 项内容完整
2. 重跑 `python build/export/extract_prohibition_rules.py`：
   - `corpus_unclosed_table` 统计为 **0**
   - `prohibition_rules.json` 的 `incomplete_warning` 为 **null**
   - 250号 覆盖序号 **1-21 全覆盖**（注意：条目数会 > 21，因为类目会拆分）
   - 闸门自检全绿
3. 候选数从 90 增加（预期 +9 项展开后约 +13 条）

## 边界

- **不改** `extract_prohibition_rules.py` 的逻辑（已修好，只需语料补齐）
- **不灌库**、**不提升** `review_status`、**不 push**（push 触发生产部署）
- 只动 250号 这一个文档的语料

## 关联

- 报告：`docs/b2-prohibition-extraction-2026-12-06.md`（§T1）
- 抽取器：`build/export/extract_prohibition_rules.py`（已含 `detect_unclosed_tables()` 探测）
- 同类风险 T7：全语料 **26 处** `<table>` 未闭合、涉 10 部文档 —— 本卡**只修 250号**，其余另派


Latest summary:
250号清单 9 项缺失已还清：0359.md 重写为闭合 <table> 的续表（序号 13-21），经源图 3 处裁图逐字读图 + 官方页面 21 项逐项比对确认（序号 13 依源图与官方发布件作 Zeranal，卡片正文的 Zeranol 是卡片自身转写误差）；重跑抽取器 exit 0，候选 90→105、250号 36 条覆盖序号 1-21、incomplete_warning=null、corpus_gaps 空、闸门全绿。同时改正前序 attempt 留在报告里的 7 处不实/过期数字（含「序号 19 拆 3 物质」实为 1 条、T2 68→81、T3 14→16、T5 2→38），实写了报告声称存在但实际不存在的 verify_b2.py（14 PASS + 1 WARN），并重渲染了停在旧版的 HTML。提交 5a16a4a 仅本地未 push；T2/T7 已派子卡 t_e0b33d69 / t_aa56960d。

Comments (1):
  [2026-12-06 21:17] qingmang: ## 复核结论：卡片所述缺口已还清，但前序 attempt 留了 4 处不实/过期数字 —— 本次已按实跑改正

**独立复核（不采信前序自述）**

1. **语料证据链**：对 `Images/02制度文件/0359.jpg`（4545×3297 跨页扫描）做了 3 处裁图逐字读图 —— 右页续表 13-17、17-21、左页 1-12；并重新抓取官方页面 `moa.gov.cn/…/t20200106_6334375.htm` 全文比对。**21 项逐项一致**。
2. **关键发现：`Zeranal` 不是 OCR 错**。源图与官方发布件**都**写作 `Zeranal`（化学通用名才是 zeranol）。卡片正文表里写的 `Zeranol` 是**卡片自身的转写误差**。语料保真优先，未做静默"纠正"，留给人工校核拍板。
3. `0358.md` 的 2 处修正（`Camahchlor`→`Camahechlor`、`furazolidone`→`Furazolidone`）经左页裁图确认是**原 OCR 就有的错**，改对了。
4. **索引改动范围已核到条目级**：`articles.json` 相对 HEAD 只新增 1 / 删除 4（250号 的 4 个 `page-split` 段合并为 1 个 `page` 条目），**其余 3158 条 text 零变化**（仅 2208 条 `_ord` 顺延 −3）；`_ord` 与数组下标 3159/3159 一致，`documents.json`/`chapters.json`/`articles.light.json`/`search-corpus.json` 均已同步且自洽。

**前序 attempt 留的不实/过期数字（本次已改）**

| 位置 | 原值 | 实测 |
|---|---|---|
| 报告 §二 | 「序号 19 拆 3 物质」 | 序号 19 只产出 **1 条**（物质名是三物质拼接整串） |
| 报告 §三 闸门表 | 90/90 ×3 行 | 105/105 |
| T2 | 68 条带别名（65 substance） | **81 条**（substance 78 + class 3；`cn_aliases` 8 条） |
| T3 | 14 条 class/catch_all | **16 条**（class 15 + catch_all 1） |
| T5 | 2 条 species=null 上位词 | **全部 105 条 species=null**，其中 **38 条** scope_text 是上位词 |
| 报告 §附 | 声称有独立质检脚本 `verify_b2.py` | **文件根本不存在** → 本次实写 `build/export/verify_b2.py`（不 import 抽取器，14 断言 + 1 WARN） |
| 报告 §六 | 「仅 1 条 article text 刷新，总数不变」 | 3162→3159（删 4 增 1）+ 2208 条 `_ord` 顺延 |
| 报告 HTML | 仍是 90 条 / 9 项缺失的旧版 | 已用 md 重渲染（23281 B，标签配平 9/9，0 外部依赖，深浅色 + viewport 自检 OK） |

**新增 WARN（未修，按边界只登记）**：250号 序号 2/5/7/19/21 共 **5 条**物质名是整串（带「及其盐、酯」尾巴），当前精确匹配层下用纯物质名查不到 —— 与 T2 同源，已派 `t_e0b33d69`。

**验收逐项（全部实跑）**

- `0359.md` `<table>` 闭合 ✅（`</table>` 1 个，13-21 共 9 行齐全）
- 重跑 `python build/export/extract_prohibition_rules.py` → **exit 0**；候选 **90→105**；250号 **36 条覆盖序号 1-21**；`incomplete_warning=null`；`corpus_gaps.by_basis={}`；闸门自检全绿（105/105 pending、rule_id 105/105 唯一、无阈值）
- 重跑产物与前序工作区版本**逐字节一致**（sha256 `4d1248e98241bde3` / csv `24e630d68f87adbe`）→ 抽取可复现
- `python build/export/verify_b2.py` → **14 PASS + 1 WARN，exit 0**（提交后复跑一次，仍 0 FAIL）
- 独立扫全语料：未闭合 `<table>` **25 处 / 9 部文档**，250号 已不在其中（与报告 T7 一致）

**提交**：`5a16a4a`（本地，branch `deploy/c-b-hybrid`，ahead 23，**未 push** —— push 即生产部署）。14 个文件，提交前 `git diff --cached --stat` 核对过只有本卡路径，未夹带并发 agent 的 `compliance_rules.json` / `substance_catalog.json` / `46_饲料添加剂安全使用规范`。

**派出的子卡**：`t_e0b33d69`（T2 匹配层，灌库前置）、`t_aa56960d`（T7 其余 25 处重 OCR）。

**仍未做（需人拍板）**：灌库、提升 `review_status`、push、人工校核 105 条 `decision` 列（优先看序号 13 的 `Zeranal`）。

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
