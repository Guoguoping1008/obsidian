---
type: kanban-task
kanban_id: t_e0b33d69
status: done
assignee: qingmang
created: 2026-12-06 21:17 by qingmang
completed: 2026-12-06 22:26
tags: ['kanban', 'qingmang', 'done']
synced_at: 2026-12-06T22:27:36
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_e0b33d69
parents: "t_9ec90aeb"
---

# B2-T2 匹配层扩别名/类目 + 整串物质名拆分 —— 灌库前置

**任务 ID**: `t_e0b33d69`  
**状态**: `done`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 21:17 by qingmang  
**完成时间**: 2026-12-06 22:26  

## 父任务

- `[[t_9ec90aeb]]`

## 任务描述

## 问题

`ruleMatches`（query/worker 领域层）用**精确字符串比较** `substance`，不看 `substance_alias` / `cn_aliases`，也不认 `entry_kind='class' | 'catch_all'`。

实测（`build/export/prohibition_rules.json`，105 条，2026-12-06）：

- **81 条**带别名（`substance_alias` 81 条 / `cn_aliases` 8 条；按 `entry_kind`：substance 78 + class 3）→ 用户用英文名/俗名查不到
- **16 条** `class`/`catch_all`（class 15 + catch_all 1）在当前匹配层**永不命中**
- **5 条**物质名是整串（250号 序号 2/5/7/19/21，均带「及其盐、酯」尾巴；序号 19 是三个物质拼成一条）→ 用纯物质名（如「己烯雌酚」「万古霉素」）查不到

## 建议决策（执行前如与业务口径冲突，在本卡评论里改）

1. 匹配顺序：`substance` 精确 → `substance_alias` / `cn_aliases` 精确（大小写不敏感、去首尾空白）→ `entry_kind='class'` 的类目名精确。**不做**模糊/包含匹配（合规判定里假阳性代价高于漏抽）
2. `catch_all` 永不参与匹配（保持现状），只做人工提示
3. 序号 19 这类「多物质拼一条」**在抽取器侧拆开**（改 `extract_prohibition_rules.py` 的清单拆分：单元格无「类：」前缀但含「、」且末尾带「及其盐、酯」时按「、」拆分），**不在匹配层用包含匹配兜底**
4. 领域层改动必须回归现有 limit 规则（`extract_compliance_rules.py` 产出的限量规则走同一个 `ruleMatches`）

## 验收标准

1. 单元测试覆盖：别名命中 / 类目命中 / catch_all 不命中 / 整串不误命中
2. 105 条禁用规则 + 现有 limit 规则全量回归，0 回归
3. `python build/export/verify_b2.py` 仍 0 FAIL（该脚本已存在，`build/export/verify_b2.py`）
4. 不灌库、不提升 `review_status`、不 push

## 边界

- 只改匹配层 + 抽取器清单拆分；不动语料、不灌库、不 push
- 参考：`docs/b2-prohibition-extraction-2026-12-06.md` §五 T2/T3

Latest summary:
匹配层已扩别名/类目（substance → substanceAlias → cnAliases → 类目名，全程精确、不做模糊；catch_all 永不命中），整串物质名改在抽取器侧拆分（尾巴进 salt_ester_tail，250号 序号19 拆成 3 条），规则 105→107 且旧口径 0 回归（对 git HEAD 旧 105 条逐条核到条目级）。全量 674 测试 PASS、tsc 干净、verify_b2 0 FAIL 0 WARN、抽取器重跑幂等。提交 ee185f5 仅本地，未灌库/未提 review_status/未 push。同时更正卡片两处前提：class 本来就能命中、真缺陷是 catch_all 会命中；卡片建议的拆分条件会把 4 条规则切碎，已改为「先摘尾巴 + 每段必须自带括号别名」。

Comments (1):
  [2026-12-06 22:26] qingmang: ## T2 完成（提交 `ee185f5`，本地未 push）

### 卡片前提的两处更正（已按实测改口径）

1. **「16 条 class/catch_all 在当前匹配层永不命中」不准确。** `ruleMatches` 只比 `substance`，不看 `entry_kind` —— class 条目**本来就能命中**（用户逐字输入「硝基呋喃类」即命中）。真正的缺陷是反过来的：**catch_all「其他国家管制的精神药品」会命中**，逐字输入即判 `prohibited`（假阳性）。本次把它改成永不参与匹配。
2. **卡片建议的拆分条件会把 4 条规则切碎。** 「无「类：」前缀但含「、」且末尾带「及其盐、酯」时按「、」拆分」——尾巴本身就含「、」，序号 2/5/7/21 会被拆成「卡巴氧及其盐」+「酯」。实际实现改为：**先摘尾巴**（进新字段 `salt_ester_tail`），再要求**每一段都自带括号别名**才拆。序号 19 拆成 3 条（各带 Dienoestrol / Diethylstilbestrol / Hexoestrol，原先只记了第一个英文名）。

### 改了什么

| 层 | 改动 |
|---|---|
| 领域层 | 新增 `matchRuleSubstance`：substance → substanceAlias → cnAliases → 类目名，**全程精确**（大小写不敏感 + `normalizeName` 形态归一），不做模糊/包含；`entryKind='catch_all'` 永不命中。`ComplianceRule` 新增**可选** `cnAliases`/`entryKind`，缺省按 substance → 存量限量规则与 fixture 零改动 |
| 抽取器 | 尾巴抽成 `salt_ester_tail`；多物质列举按「、」拆；旧口径整串原名 + 「X及其盐、酯」进 `cn_aliases`（0 回归）；flags 文案随匹配层能力更新（原来写的「领域层不看别名, 不会命中」已不成立） |
| 灌库前置 | `migrate_b2_aliases.sql`（只增不改，**未执行**）；D1 mapper 读两列，列不存在/脏值退化成 null 不抛 |
| 质检 | `verify_b2.py` 新增 C5 拆分不变量（整串原名仍可命中 / 序号19 拆 3 条 / catch_all 已标 kind） |

### 实测数字

- 规则 **105 → 107**（序号 19 一条拆三条）；`entry_kind`：substance 91 / class 15 / catch_all 1；`review_status` **仍全 pending**
- **0 回归（程序化核到条目级）**：拿 `git show HEAD:` 的旧 105 条逐条比对，旧 substance 失配 0、旧 alias 失配 0
- 别名跨物质碰撞：0（真实数据 144 条规则全量扫）
- `vitest run`：**50 文件 / 674 PASS**（新增领域 24 项 + 映射 4 项）；`tsc --noEmit` 干净
- `python build/export/verify_b2.py`：**0 FAIL / 0 WARN**（原 14 PASS + 1 WARN）
- 抽取器重跑幂等：rules/csv/excluded 三产物 sha256 逐字节一致

### 债项（按利息排序，详见 ADR 0012）

1. **禁用规则至今没有灌库路径** —— `seed_compliance.py` 只灌 `compliance_rules.json`（限量）。不补 seed 就灌，`entry_kind`/`cn_aliases` 全是 NULL，**catch_all 会退化成可命中的具体物质**（假阳性）。灌库卡必须先补这个。
2. **盐/酯形态仍未覆盖** —— 「盐酸万古霉素」查不到。现在靠 `salt_ester_tail` 字段 + flag 显式标注，不假装覆盖。
3. **报告数字过期** —— `docs/b2-prohibition-extraction-2026-12-06.md` 的「105 条 / T2 81 条 / T3 16 条」已不成立（107 条，T2/T3 已还），需报告 owner 刷新；本卡按边界未动该报告。

### 边界遵守

未灌库、未提升 `review_status`、未 push（分支 ahead 37，含其他 agent 提交）、未动语料。提交前 `git diff --cached --stat` 核对仅 13 个本卡文件，未夹带并发 agent 改动（工作区仍有 49 个他人未提交路径）。

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
