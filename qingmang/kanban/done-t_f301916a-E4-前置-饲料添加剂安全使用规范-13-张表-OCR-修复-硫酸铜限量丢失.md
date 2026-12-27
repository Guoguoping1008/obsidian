---
type: kanban-task
kanban_id: t_f301916a
status: done
assignee: qingmang
created: 2026-12-06 16:55 by qingmang
completed: 2026-12-06 21:39
tags: ['kanban', 'qingmang', 'done']
synced_at: 2026-12-28T04:20:18
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_f301916a
parents: "t_6d4bd873"
children: "t_1c53658d,t_e78cbe48"
---

# E4 前置 · 《饲料添加剂安全使用规范》13 张表 OCR 修复（硫酸铜限量丢失）

**任务 ID**: `t_f301916a`  
**状态**: `done`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 16:55 by qingmang  
**完成时间**: 2026-12-06 21:39  

## 子任务

- `[[t_1c53658d]]`
- `[[t_e78cbe48]]`

## 父任务

- `[[t_6d4bd873]]`

## 任务描述

## 为什么有这张卡（E4 的真实阻塞点）

E4 实测：「饲料添加剂安全使用规范对硫酸铜在猪育肥期的限量是多少？」→ 200，**citations 0**，答「未找到相关规定」。

已定位根因**不在检索链路，在语料**：硫酸铜限量在《饲料添加剂安全使用规范》（`minimax/02制度文件/04_（四）使用管理/46_饲料添加剂安全使用规范/`），而该目录源表 OCR 已损坏。

## 实测取证（2026-12-06，全部脚本输出）

| 项 | 实测 |
|---|---|
| 46_ 目录表格总数 | 27 |
| **列宽不一致的表** | **13**（0325 / 0329 / 0331 / 0332 / 0333 / 0334 / 0335 / 0336 / 0337 / 0338 / 0342 / 0344 / 0345） |
| `0331.md` 硫酸铜「最高限量」单元格 | `仔猪（牛：——开始反应之前的——其他牛30绵羊15山羊35甲壳类动物50其他动物25（单独或同时使用）` —— **仔猪数值丢失** + 乱码片段 |
| 同表 row7（碱式氯化铜） | 只有 5 列（应为 10 列），**续行结构断裂** |
| `0331.md.bak` | 表头 8 列 vs 现行 10 列 → **不是 OCR 修复前后，是两个不同版本的表**，不能当回退源 |
| `0325.md.bak` / `0344.md.bak` | 表头 0 列（结构完全不同），同样不可回退 |

## 本卡要做

1. 重 OCR 或人工补录 46_ 目录 13 张列宽不一致的表，恢复列结构与跨行续行
2. 优先修 `0331.md`（铁/铜系列，含硫酸铜）——这是 E4 的直接阻塞
3. 修完后产出**可结构化抽取**的表（列宽一致、rowspan/colspan 完整），供后续添加剂限量域抽取

## 硬约束

- **不得**用 `.bak` 当回退源（已实测是不同版本，非修复前后）
- **不得**凭推测补限量数值——限量值必须可溯源到条款原文；无法确认的单元格保持显式「未覆盖」标注
- OCR 修复会改动 `minimax/` 语料 → 与 `t_9ec90aeb`（B2-T1 重 OCR 0359.jpg）同类工作，注意避免同一文件并发冲突；如撞同一文件先在卡上留 `hotspot:` 注释
- **不得** push（`deploy.yml` 为 push 触发）

## 与 A3 的关系

A3 抽取器（`t_6d4bd873` 已复核 PASS）只覆盖 GB 13078 表1 的 24 项**卫生指标**，结构上不含添加剂。本卡是「添加剂限量域」的**前置**——不修完，A3 后续卡（`t_1babd3f1`）无法扩展添加剂域，E4 复测必然失败。

## 验收

- 13 张表列宽一致（脚本可验：每张表所有行展开列宽相同）
- 硫酸铜「最高限量」单元格可读出仔猪数值，且能溯源到源图
- 修完后 E4 原问题复测：citations > 0 且答案含正确限量值

## 附件

- `E4-ocr-fix-report-2026-12-06.md` (8186 字节) — 由 `kanban_complete` 上传
- `E4-ocr-fix-report-2026-12-06.html` (13160 字节) — 由 `kanban_complete` 上传
- `audit_tables.py` (6341 字节) — 由 `kanban_complete` 上传
- `e4_local_retest.py` (1968 字节) — 由 `kanban_complete` 上传
- `audit_before.txt` (2293 字节) — 由 `kanban_complete` 上传
- `audit_after.txt` (2428 字节) — 由 `kanban_complete` 上传
- `v_0331_cu_max_zoom.png` (1065951 字节) — 由 `kanban_complete` 上传
- `v_0331_p331_small.png` (1998192 字节) — 由 `kanban_complete` 上传

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
