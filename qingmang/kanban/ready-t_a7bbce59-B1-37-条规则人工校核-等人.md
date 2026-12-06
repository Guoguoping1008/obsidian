---
type: kanban-task
kanban_id: t_a7bbce59
status: ready
assignee: qingmang
created: 2026-12-06 15:51 by user
completed: 
tags: ['kanban', 'qingmang', 'ready']
synced_at: 2026-12-06T17:05:35
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_a7bbce59
parents: "t_7ebe804f"
---

# B1 37 条规则人工校核（等人）

**任务 ID**: `t_a7bbce59`  
**状态**: `ready`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 15:51 by user  

## 父任务

- `[[t_7ebe804f]]`

## 任务描述

详见 docs/unfinished-features-2026-12-06.md 对应条目（B1）。取证：2026-12-05 生产 API 实测 + 仓库文件 + 本地代码检索。

Comments (2):
  [2026-12-06 15:53] qingmang: BLOCKED: 等人做判断：37 条规则人工校核，不可自动化
  [2026-12-06 17:00] qingmang: ## B1 结论：卡点定性有误 —— 不是「等人判断」，是「机器已取证完毕，人只需拍板」

**原定性**「37 条规则人工校核，不可自动化」不成立。不可自动化的是**判断**，不是**取证**。每条数值落在原件表格哪一列，机器完全可以查证 —— 已逐页读扫描图（页 324–331，4 张原件）核验完毕。

### 实测数字（`audit_columns.py` 产出，非手写）

| 指标 | 数值 |
|---|---|
| 规则总数 | 37 |
| ✅ 确属「最高限量」列 | **7** |
| ❌ 实为「推荐添加量」列，被误标成 `limit` | **30** |
| 原件「最高限量」真值总数 | 18 |
| 规则库已完全覆盖 | 5 |
| **漏抽的真限量** | **13** |
| 数值/物种错误 | 5（#8 #25 #26 #28 #37） |
| 漏抽的推荐量条目 | 21 |

### 为什么必须拦下（不是「校核慢一点」）

判定引擎 `compliance-evaluator.service.ts` 两条硬逻辑：`:118` 取**最严**规则，`:140` **低于 min 也判 `exceeded`**。

- 30 条 min/max 来自「推荐添加量」列 → 「猪 维生素C 150～300 mg/kg」是推荐量不是法定上限，配方用 100 mg/kg 完全合法却判 `exceeded`，**把合规配方判超标**
- 13 条真限量不在库里 → 配方用 20000 IU/kg 会判 `compliant`，**把超标配方判合规**

后者是合规系统反向失效，性质更重。**当前 `review_status` 全 pending 反而是安全的。**

### 根因

1. `extract_compliance_rules.py:82` `LIMIT_UNITS` 不含 `μg/kg` → 维生素 D3 全部 4 条真限量被整体丢弃
2. 抽取器 `for c, cell in enumerate(row)` 扫描**所有列**，未区分「推荐添加量」与「最高限量」
3. OCR 表头不可信：「含量规格」跨两子列（以化合物计/以维生素计）被压成 1 格致数据行错位；页 329 表头把「推荐添加量」**错写成「使用限量」**

### 两档方案

- **快档 0.5 天**：保持 37 条全 pending，登记本报告。风险：真限量仍缺 13 条，按化合物查限量的问答（合同 v3）无法兑现；抽取器缺陷未修，重跑会再产出同样的错
- **对档 3-5 天**：修列归属（表头展开+跨子列对齐）、补 `μg/kg`、`rule_type` 增 `recommended` 且不参与判定 → 人工只校核 18 条真限量

**否决线**：不建议当前状态下批量 approve 任何一条（30/37 是推荐量误标，属数据完整性问题）。

### 未做 / 需人拍板

- **未**改 `compliance_rules.json`、**未**改 `review_status`、**未**碰生产 D1、**未** push（push 触发生产部署）
- 原件读数由我逐页读扫描图得出，**建议人工抽验 3-5 条**（推荐 #8、#20、#25、#28、#37）后再决策
- 「这条推荐量对不对」这类业务判断仍需人做 —— 本报告只证明「它不是限量」

### 交付物

- `docs/b1-37-rules-audit-2026-12-06.md` + `.html`（commit `074cd88`，仅这 4 个新文件）
- `build/export/audit_columns.py`（可复跑）+ `b1_column_audit.json`（逐条证据，含页码）
- HTML 实测：桌面 1280px + 手机 375px 双视口，页面无横向溢出，标签配平，无外部依赖，深浅色自适应

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
