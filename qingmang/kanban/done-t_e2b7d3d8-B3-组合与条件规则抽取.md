---
type: kanban-task
kanban_id: t_e2b7d3d8
status: done
assignee: qingmang
created: 2026-12-06 15:51 by user
completed: 2026-12-06 21:23
tags: ['kanban', 'qingmang', 'done']
synced_at: 2026-12-06T21:38:21
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_e2b7d3d8
parents: "t_7ebe804f"
---

# B3 组合与条件规则抽取

**任务 ID**: `t_e2b7d3d8`  
**状态**: `done`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 15:51 by user  
**完成时间**: 2026-12-06 21:23  

## 父任务

- `[[t_7ebe804f]]`

## 任务描述

详见 docs/unfinished-features-2026-12-06.md 对应条目（B3）。取证：2026-12-05 生产 API 实测 + 仓库文件 + 本地代码检索。

Latest summary:
B3 完成，结论与卡片原述不同：上一轮并发 agent 的 extract_b3_rules.py 本轮实跑直接崩溃（NameError），磁盘 b3_*.json 是 stale 产物。修复 2 个缺陷后重跑，并新增列语义闸门——实测 92 条 limit 候选中 36 条来自「推荐添加量」列、仅 18 条来自真正限量列，这正是 B1 已确认的缺陷（把推荐值当法定上限会给出错误合规结论），故非限量列一律拦截至审计日志。最终实跑产物 combination 4 / condition 19 / limit 18 / excluded 78 / 校核清单 41 行，全部 pending 且 combination/condition 对 ruleMatches 返回 false，零生产行为变化。提交 73b1e33（本地，未 push）。

Comments (2):
  [2026-12-06 15:53] qingmang: BLOCKED: 需先定 4 种写法的规则模型（多阶段/括号例外/多物质共用/使用条件）
  [2026-12-06 21:23] qingmang: ## B3 完成 —— 结论与卡片原述不同

**上一轮并发 agent 的产物是不可复现的**：`extract_b3_rules.py` 本轮实跑直接崩溃（`NameError: out_garbled`，:468），磁盘上的 `b3_*.json` 是 stale 产物。本轮先修缺陷再重跑。

### 修的 3 件事
1. `NameError` → 模块级收集器 `_GARBLED_BRACKETS`
2. 文档承诺「乱码括号写审计日志（不静默丢）」但收集器**从未被取走** → 新增 `pcell()` 包装器，3 个调用点全接入
3. **新增列语义闸门**（本轮最重要的判断）

### 列语义闸门：否决了原方案的 limit 召回补齐
92 条 limit 候选逐条溯源列表头：

| 来源列 | 条数 | 是限量吗 |
|---|---|---|
| 推荐添加量 | **36** | ❌ |
| 适用动物（OCR 把表头与数据粘连） | 23 | ❌ |
| 其他要求 | 14 | ❌ |
| 无法判定 | 1 | ❌ |
| **最高限量/使用限量** | **18** | ✅ |

这正是 B1 已确认的缺陷（37 条里 30 条实为推荐添加量）。把推荐值写成 `rule_type='limit'` + `max_value`，判定器会**把推荐值当法定上限比** → 给出错误合规结论。数据完整性属否决线，不给成本档位，故非限量列一律拦截至审计日志（`X_NOT_LIMIT_COLUMN`）。

### 产物（实跑，非手写）
combination **4** / condition **19** / limit **18** / excluded **78** / 校核清单 **41** 行。
articles 3159（工作区）与 3162（HEAD）结果一致；两次重跑 6 个产物 md5 逐字节一致。

> ⚠️ 上一轮 stale 产物声称 limit **97** / excluded **4**，与可复现的 **18 / 78** 不符。

### 写法 1/2：解析能力就绪，但本语料无 limit 产物
解析器能正确拆 `罗非鱼/鲶鱼—鱼苗300—鱼种200`（4 条 dash_stage_chain），但实测这些片段**只出现在非限量列**（species 4+5 / recommended 2+2），限量列里只有 2 条 enum_shared。**缺的是语料里「限量列 + 复杂写法」的组合，不是代码。**

### 零生产风险
- 全部 `review_status='pending'` → 领域层 `reviewed` getter 不放行
- `ruleMatches` 对 combination/condition **直接 return false**（已有单测）
- 元素计限量 6 条（铁），误挂化合物 **0** 条；溯源缺失 **0** 条；非饲料浓度单位 **0** 条

### 提交
`73b1e33`（本地，ahead 26，**未 push** —— push 即生产部署，须人工拍板）。只含我的 8 个文件，暂存区提交前已核对，并发 agent 的 `compliance_rules.json` / `substance_catalog.json` 改动完好未动。

### 待拍板（未做）
- 并入 `compliance_rules.json`：会把 B1 校核基线从 37 变成 55，**跨卡耦合**
- 灌 D1 / push
- 1 条单成员 combination（正文 OCR 把「一致」错成「—致」）：不自动修补（猜物质名=编造），根因已写进 flag
- `combination_members` 无 D1 列（技术债）

决策记录：`docs/adr/0011-b3-combination-condition-rules.md`

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
