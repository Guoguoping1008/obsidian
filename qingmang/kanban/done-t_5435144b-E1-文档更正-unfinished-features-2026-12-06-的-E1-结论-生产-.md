---
type: kanban-task
kanban_id: t_5435144b
status: done
assignee: assistant
created: 2026-12-06 16:51 by qingmang
completed: 2026-12-07 00:55
tags: ['kanban', 'assistant', 'done']
synced_at: 2026-12-28T04:20:26
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_5435144b
parents: "t_c24d9f25"
---

# E1 文档更正：unfinished-features-2026-12-06 的 E1 结论（生产 s01 仍为 2018）

**任务 ID**: `t_5435144b`  
**状态**: `done`  
**负责人**: `[[assistant]]`  
**创建时间**: 2026-12-06 16:51 by qingmang  
**完成时间**: 2026-12-07 00:55  

## 父任务

- `[[t_c24d9f25]]`

## 任务描述

## 背景

`docs/unfinished-features-2026-12-06.md`（及同名 .html，commit `cc33311`）中 E1 的结论**已被 2026-12-06 复核推翻一半**，需更正。

现文档写法（第 184-187 行 / html 第 275-277 行）：
- 「生产 D1 实测已是 2017」→ **只对 `__p001_s00` 成立**
- 「结论：不是生产数据缺陷。剩下的是「提交这 1 行修正」+「确认改动归属」」→ **不完整**

实测更正（本次 E1 卡 t_c24d9f25 复核，经 Pages 代理 HTTP 200）：

| article | 生产 body | 判定 |
|---|---|---|
| `…__p001_s00` | `# GB 13078—2017` + 前言 | ✅ |
| `…__p001_s01` | 前言续 + `GB 13078—2018` + `## 1 范围` | ❌ 生产确有 1 处 2018 |

同时更正另一处数字：文档写「全仓 `13078—2018` **0 命中**」→ 复核时（修正前）实为 **18 处 / 14 文件**；修正后语料侧 0 命中，剩余 8 文件为描述性文字/临时脚本/eval 缓存。

## 已完成（E1 卡，commit `6ad7f9c`，未 push）

- 0953.md 2018 → 2017（错误由 `43568c2` 2026-10-25 重生成首页引入）
- `data/index/minimax/{articles,chapters,search-corpus}.json` s01 副本同步
- 未跟踪产物同步：`articles/…__p001_s01__3299eef7.md`、`chapters/…__section__98b4ac55.md`、`build/export/seed.sql`
- 改动归属已确认：0953.md mtime `2026-12-06 15:55:38` = E1 卡自身派发的子代理（deleg_61bf0c8c），**不是并发 agent**；其余 9 处未提交改动属并发 agent，E1 卡未触碰

## 待办

更新 md + html 两份的 E1 条目（表格第 14 行、E 章第 184-187 行、零风险清单、语料统计第 324 行、html 对应位置），要点：
1. E1 结论改为：**本地语料已清零并提交（6ad7f9c）；生产 `__p001_s01` 仍为 2018，需 UPDATE（已派卡，blocked 等拍板 + D1 token）**
2. 「全仓 13078—2018 0 命中」改为「修正前 18 处/14 文件 → 修正后语料侧 0 命中，剩余 8 文件为描述性文字/脚本/eval 缓存」
3. 保留原「生产 s00 已 2017」的事实（它仍正确）
4. 数字全部用本卡实测值，不要手写新数字

## 约束

- 只改这两个文件，不改其它任何文件（工作区有并发 agent 的 9 处未提交改动，不得触碰、不得 `git add -A`）
- 不 push（deploy.yml 为 push 触发）
- 改完本地 commit，message 说明「E1 结论更正：生产 s01 仍为 2018」

## 验收

- md 与 html 的 E1 条目口径一致
- `git status --porcelain --untracked-files=no` 除这两个文件外无新增改动
- 本地 commit 完成，无 push

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
