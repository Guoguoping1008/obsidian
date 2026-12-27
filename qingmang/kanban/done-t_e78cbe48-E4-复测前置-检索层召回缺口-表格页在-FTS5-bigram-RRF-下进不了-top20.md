---
type: kanban-task
kanban_id: t_e78cbe48
status: done
assignee: assistant
created: 2026-12-06 21:38 by qingmang
completed: 2026-12-07 06:52
tags: ['kanban', 'assistant', 'done']
synced_at: 2026-12-28T04:20:16
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_e78cbe48
parents: "t_f301916a"
---

# E4 复测前置 · 检索层召回缺口：表格页在 FTS5 bigram RRF 下进不了 top20

**任务 ID**: `t_e78cbe48`  
**状态**: `done`  
**负责人**: `[[assistant]]`  
**创建时间**: 2026-12-06 21:38 by qingmang  
**完成时间**: 2026-12-07 06:52  

## 父任务

- `[[t_f301916a]]`

## 任务描述

## 为什么有这张卡

`t_f301916a` 已把语料层修好并提交（`f23baa3` + 索引重建 `07f94e0`，未 push）。但**本地按 Worker 同算法复测，E4 原问题仍然召不回目标条文** —— 阻塞点从语料层转移到了检索层。

## 实测证据（2026-12-06，脚本 `e4_local_retest.py`，可复跑）

复刻路径：`evals/eval_minimax.py`（FTS5 trigram + bigram RRF + LIKE 兜底，与 `query/worker/src/infrastructure/persistence/retrieval/hybrid-retriever.adapter.ts` 主路径一致），数据源 = 重建后的 `build/export/seed.sql`。bge 服务 `http://127.0.0.1:8080` 本地不可达 → 本次等价于生产「降级纯 FTS5」态。

| query | 命中数 | 目标条文 `…46_饲料添加剂安全使用规范__p001_s10`（书第331页，含硫酸铜） |
|---|---:|---|
| `硫酸铜` | 5 | **rank 1 ✅** |
| `硫酸铜 最高限量` | 8 | 未进 top20 ❌ |
| `铜 最高限量 仔猪` | 10 | 未进 top20 ❌ |
| **E4 原问题**「饲料添加剂安全使用规范对硫酸铜在猪育肥期的限量是多少？」 | 20 | **未进 top20 ❌** |

目标条文正文已含 `仔猪（≤25kg）125` / `其他动物 25` / `硫酸铜` —— **语料是对的**。

机理：bigram RRF 下，长自然语言问题里的通用词（饲料添加剂 / 安全使用 / 规范 / 猪 / 限量）占满 20 个候选位，低频实体 `硫酸铜` 被稀释。`inquiry.service.ts` 只取 `hits.slice(0, 8)` 做引用，容错空间更小。

## 业务语义前提（不要绕过）

规范表里**铜的最高限量没有「猪育肥期」这一档**：只有 `仔猪（≤25kg）125` 和 `其他动物 25`（锌那行才有 `猪：—仔猪110 —母猪100 —其他猪80`）。
所以 E4 的正确答案应是「规范未单列猪育肥期；铜最高限量仔猪（≤25kg）125 mg/kg，其他动物 25 mg/kg」。
**这张卡要解决的是「能不能把这条召回并引用」，不是「怎么把答案编圆」。**

## 要做什么

1. 先复现：确认本地复刻与生产 `hybrid-retriever.adapter.ts` 的差异（尤其 gram 候选集大小、`fuseRankedRows` 的 top20 截断、bge 是否在生产可用）
2. 出**两档方案**并标价（快档 / 对档），各自写清：改动面、风险、技术债、迁移路径
   - 方向候选（不限于此）：query 侧实体/化合物名抽取后加权、表格页按「行组」二次切分（当前 0331 整页是一条 2067 字 article）、bigram 候选集扩容 + rerank、对 `LIMIT 20` 的截断策略调整
3. 选一档实现，并用**同一套复测脚本**验证 E4 原问题目标条文进入 top20（最好进 `hits.slice(0,8)`）

## 硬约束

- **不得 push**（`deploy.yml` 为 push 触发）
- 不得为了召回而放宽 negative 门禁（`eval_minimax.py` 里有 negative 假阳性检查，改完必须重跑）
- 改动必须同时给出「不回归」证据：现有 `evals/minimax_retrieval_report.md` 的 recall/MRR 不能掉
- 索引产物 `data/index/minimax/*.json` 是并发热点（`t_9ec90aeb` 也在改语料），改动前先 `git status`，提交只 add 自己的路径

## 验收

- E4 原问题：目标条文进入 top20，且进入 `hits.slice(0, 8)` 的引用窗口
- `硫酸铜` / `铜 最高限量 仔猪` 等短 query 不回归
- negative 检查不劣化
- 交付：可复跑脚本 + 双档评估表 + 改动前后对比数字（全部脚本输出，不许手写）

## 附件

- `E4-retrieval-fix-report-2026-12-07.md` (23320 字节) — 由 `kanban_complete` 上传
- `e4_retrieval_retest.py` (33025 字节) — 由 `kanban_complete` 上传
- `legacy_retrieval.py` (8095 字节) — 由 `kanban_complete` 上传
- `verify_legacy_equiv.py` (8200 字节) — 由 `kanban_complete` 上传
- `e4_retest_final.txt` (6080 字节) — 由 `kanban_complete` 上传
- `minimax_retrieval_report.md` (4787 字节) — 由 `kanban_complete` 上传

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
