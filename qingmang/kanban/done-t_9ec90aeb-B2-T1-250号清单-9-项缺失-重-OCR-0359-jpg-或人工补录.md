---
type: kanban-task
kanban_id: t_9ec90aeb
status: done
assignee: qingmang
created: 2026-12-06 16:53 by qingmang
completed: 2026-12-06 21:17
tags: ['kanban', 'qingmang', 'done']
synced_at: 2026-12-28T04:20:29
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

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
