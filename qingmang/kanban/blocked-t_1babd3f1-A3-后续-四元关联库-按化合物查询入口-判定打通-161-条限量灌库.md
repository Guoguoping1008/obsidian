---
type: kanban-task
kanban_id: t_1babd3f1
status: blocked
assignee: qingmang
created: 2026-12-06 16:55 by qingmang
completed: 
tags: ['kanban', 'qingmang', 'blocked']
synced_at: 2026-12-28T04:20:22
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_1babd3f1
parents: "t_6d4bd873"
---

# A3 后续 · 四元关联库 + 按化合物查询入口 + 判定打通（161 条限量灌库）

**任务 ID**: `t_1babd3f1`  
**状态**: `blocked`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 16:55 by qingmang  

## 父任务

- `[[t_6d4bd873]]`

## 任务描述

## 前置（本卡已完成，独立复核 PASS）

`build/export/extract_gb13078_limits.py` → `build/export/gb13078_limits.json`（未提交、未写生产）已通过独立复核：

- **161 条限量记录 / 24 项**（序号 1-24 连续）/ 5 个大类 / 2 条表注 / 2 个 unparsed_cells
- 口径：序号 1-21 = 21 项 / 154 格；序号 22-24 = 3 项 / 7 格
- 每条带 `source_article_id` + `source_row_index`，可溯源到源表行
- 比较符：`≤` 154 / `<` 6 / `不得检出` 1；可数值化 160/161（沙门氏菌为定性限）
- 试验方法 22 个唯一标准代号，0 条为空；序号 19/20 各有 2 种方法（油脂行 GB/T 5009.19）
- 复核方式：换数据源（`minimax/*.md`）+ 换解析器（正则+游标状态机），八元组双向 diff **0 差异**

**⚠️ 范围边界（务必先读）**：GB 13078 表1 的 24 项**全部是卫生指标**（无机污染物 / 真菌毒素 / 天然植物毒素 / 有机氯污染物 / 微生物污染物）。实测铜/锌/铁/锰/硒/碘/钴/维生素/抗生素/喹乙醇 **全部未覆盖**。本卡只做卫生指标域，**不要承诺添加剂限量**——添加剂源表 OCR 已损坏，见姊妹卡。

## 本卡要做

1. **四元关联库**：检测项目 ↔ 限量 ↔ 试验方法 ↔ 标准代号。161 条已带全部四元，缺的是持久化 schema + 索引。
2. **查询入口**：`GET /api/limits?compound=&product=`（现有 `/api/search` 是全文检索，无 limit 参数、固定返回 20 条，不满足按化合物查限量）。
3. **与 `/api/compliance/usage` 判定打通**：现有 37 条规则全 `pending`、判定一律 `not_covered`（设计意图的安全闸门）。本卡只做**限量数据供给**，不改判定闸门。
4. **161 条灌库**：属**写生产**，需拍板。

## 硬约束

- **不得**在 OCR 修复前把添加剂限量塞进关联库（脏数据会污染判定，且违反「对外结论必须可溯源到条款原文」）
- **不得**单独偷跑灌库：与 A4 阶段 2（`t_0ff6f5a6`，重灌 D1 不可逆）窗口一起拍板；`article_id` 无版本后缀，与 A4 冲突
- **不得** push（`deploy.yml` 为 push 触发，推送即生产部署）
- 改动落在 D1 schema / Workers 接口 → 先出双档方案（快档：只读查询表 + 灌 161 条，1-2 天；对档：完整四元关联 + 判定打通，5-8 天）

## 验收

- 按化合物查限量能返回可溯源结果（每条带源 article + 行号）
- 161 条灌库后回读条数一致
- 复测 E4 原问题「硫酸铜在猪育肥期的限量」→ **预期仍失败**（添加剂域不在本卡范围），须在交付里明确标注，不要报 PASS

## 附件

- `A3-delivery-2026-12-06.md` (9752 字节) — 由 `agent` 上传
- `A3-delivery-addendum-2026-12-06.md` (4049 字节) — 由 `agent` 上传
- `A3-addendum-v2-2026-12-06.md` (1214 字节) — 由 `agent` 上传

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
