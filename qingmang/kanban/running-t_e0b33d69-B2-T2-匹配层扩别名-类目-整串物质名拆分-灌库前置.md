---
type: kanban-task
kanban_id: t_e0b33d69
status: running
assignee: qingmang
created: 2026-12-06 21:17 by qingmang
completed: 
tags: ['kanban', 'qingmang', 'running']
synced_at: 2026-12-06T21:37:21
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_e0b33d69
parents: "t_9ec90aeb"
---

# B2-T2 匹配层扩别名/类目 + 整串物质名拆分 —— 灌库前置

**任务 ID**: `t_e0b33d69`  
**状态**: `running`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 21:17 by qingmang  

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

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
