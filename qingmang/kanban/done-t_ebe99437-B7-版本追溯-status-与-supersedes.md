---
type: kanban-task
kanban_id: t_ebe99437
status: done
assignee: qingmang
created: 2026-12-06 15:52 by user
completed: 2026-12-06 17:17
tags: ['kanban', 'qingmang', 'done']
synced_at: 2026-12-06T21:38:33
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_ebe99437
parents: "t_7ebe804f"
---

# B7 版本追溯 status 与 supersedes

**任务 ID**: `t_ebe99437`  
**状态**: `done`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 15:52 by user  
**完成时间**: 2026-12-06 17:17  

## 父任务

- `[[t_7ebe804f]]`

## 任务描述

详见 docs/unfinished-features-2026-12-06.md 对应条目（B7）。取证：2026-12-05 生产 API 实测 + 仓库文件 + 本地代码检索。

Latest summary:
B7 复核完成，推翻「已被 A4 覆盖」的原判：B7 拆三项，只有 status 字段（B7-a）被 A4 阶段 0 覆盖；supersedes（B7-b）被 C1 入库实现硬编码 null（impl:329）且测试零断言；单部法规谱系查询入口（B7-c）代码里根本不存在（router.ts 实读 + grep 0 命中），生产 404 的根因不是未部署。全部断言本次实跑（含 31 tests、生产 6 端点、本地 D1 只读），并修正前次草稿 3 处过时数字、新增 6 项发现（effective_date 全空但 E2 表已全覆盖、article_versions.content_hash 写入路径硬编码 NULL、doc_number 文号冲突等）。债项已评论登记到 C1/E2/A4 三张归属卡，未建新卡以避免与并发卡争抢同一批文件。

Comments (2):
  [2026-12-06 15:53] qingmang: BLOCKED: 已被 A4 覆盖，不单独开工
  [2026-12-06 17:16] qingmang: **更正前次留言**：本卡 15:53 的「BLOCKED: 已被 A4 覆盖，不单独开工」**经实测不成立**，已撤销该判断。

**B7 独立复核结论（2026-12-06，全部断言本次实跑）**

12-06 清单 B7 写「生产 `/api/documents/:id/status` → 404，已被 A4 覆盖」—— B7 拆三项，只有一项被覆盖：

| 子项 | 原判 | 复核实测 | 归属 |
|---|---|---|---|
| B7-a `status` 字段 | 已被 A4 覆盖 | ✅ 成立（`doc_versions` 196 行全 `current`） | A4 阶段 0 |
| B7-b `supersedes` | 已被 A4 覆盖 | ❌ 不成立 —— C1 入库实现**硬编码 `null`**（`regulation-ingest.repository.impl.ts:329`） | A4 阶段 2 范围 + C1 已漏 → **D-B7-1** |
| B7-c 单部法规谱系查询入口 | 404（生产实测） | ❌ 性质误判 —— **代码里根本没有这个路由**（`router.ts` 219 行实读 + grep 0 命中），非部署问题 | **无卡片覆盖** → **D-B7-2** |

**实测要点**
- 生产：`/status` 404、`/versions` 404、`/api/versions` 404；对照组 `/chapters` 200；`/api/documents` 196 部 7 字段无 `version/status/supersedes_doc_id`；`/api/search` hit 9 字段无 `version_id`。
- 本地 D1（mtime 17:04）：`doc_versions` 196 全 `current` / `supersedes` **NULL 196** / `content_hash` NULL 196 / `issue_date`·`effective_date`·`source_url` **0/196**；`article_versions` 3162 `content_hash` 非空 **0**；`regulation_effective_dates` 196 行 **100% 覆盖**全部 doc_id。
- 代码：`article_versions.content_hash` **写入路径也硬编码 NULL**（impl:340）；测试对 `supersedes` **零断言** → 31 tests 全绿仍漏。
- 测试实跑：16 + 15 = **31 passed**。
- 生产 D1 取证：**做不了** —— `wrangler d1 execute --remote` 报缺 `CLOUDFLARE_API_TOKEN`（本次实跑复现）。

**编排动作已落地**：债项已评论登记到 **C1 t_15cd795b**（D-B7-1/D-B7-3）、**E2 t_7f0859a2**（D-B7-6/N4 文号冲突）、**A4 t_0ff6f5a6**（D-B7-2 + ADR-008 草案：作废 `functional-design.md:174-177` 的 `documents.status/supersedes_doc_id` 双轨方案）。未建新卡 —— 后续项均有归属卡且正在 running，新建执行卡会与并发卡争抢 `regulation-ingest.repository.impl.ts` / `router.ts`。

**推荐**：先做快档（修 `supersedes` 写入 + 补测试，0.5–1 天，零前置、可回退），暂缓谱系读接口 —— 「只有一版」时上线只会返回全 `current` 的空谱系，比 404 更危险。

交付物：`B7-版本追溯-复核-定稿-2026-12-06.md` + `.html`（双视口渲染已验证，无横向溢出）。

## 附件

- `B7-版本追溯-复核-定稿-2026-12-06.md` (22751 字节) — 由 `kanban_complete` 上传
- `B7-版本追溯-复核-定稿-2026-12-06.html` (32901 字节) — 由 `kanban_complete` 上传

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
