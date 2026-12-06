---
type: kanban-task
kanban_id: t_c8994dd1
status: blocked
assignee: qingmang
created: 2026-12-06 15:52 by user
completed: 
tags: ['kanban', 'qingmang', 'blocked']
synced_at: 2026-12-06T16:22:23
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_c8994dd1
parents: "t_7ebe804f"
---

# D1 推送 8 个未 push commit 到生产

**任务 ID**: `t_c8994dd1`  
**状态**: `blocked`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 15:52 by user  

## 父任务

- `[[t_7ebe804f]]`

## 任务描述

详见 docs/unfinished-features-2026-12-06.md 对应条目（D1）。取证：2026-12-05 生产 API 实测 + 仓库文件 + 本地代码检索。

Latest summary:
发现父任务未抓到的生产级阻塞：现在 push 会让生产 /api/search 与 /api/qa 全站 500。实测证据：(1) 生产 /api/versions 404、生产 /api/search hits 无任何 version 字段 → 生产 D1 未跑 migrate_versioning.sql；(2) 该 migration 不在任何 CI workflow 中（deploy.yml 只做 npm ci/tsc/wrangler deploy，seed-compliance.yml 只跑 migrate_c1/c15），本地 D1 已跑而生产未跑；(3) 新代码 hydrate 无条件 LEFT JOIN article_versions/doc_versions（不在 versionIds 分支内），search() 无 try/catch，用迁移前快照库跑原样 SQL 实测抛 "no such table: article_versions" → 500。推送前门禁已全绿（tsc 0 错、325/325 单测），未 push commit 实为 9 个（非 8）。需拍板：① 快档（先跑生产 migration 再 push）还是对档（拆 push，版本代码留本地）；② D1 写权限凭据由谁提供（wrangler login OAuth 或带 D1 Edit 的 API Token）；③ 生产 D1 备份（3162 条条文）由谁做。详见卡上两条评论。

Comments (3):
  [2026-12-06 15:53] qingmang: BLOCKED: 推生产需人工拍板：8 个 commit 未 push
  [2026-12-06 16:21] qingmang: ## 🔴 推送前发现生产级阻塞：版本代码上线会打挂全站检索

**结论：现在 push 会让生产 `/api/search` 与 `/api/qa` 全站 500。** 需先跑生产 D1 migration 或改代码，请拍板（两档方案见下）。

### 证据链（全部实测，非文档复述）

| # | 事实 | 证据 |
|---|---|---|
| 1 | 生产 Worker 是旧代码 | 生产 `GET /api/versions` → **404** `{"error":"not_found"}`（浏览器同源 fetch，2026-12-06 16:19） |
| 2 | 生产 `articles_fts` **无 `version_id` 列** | 生产 `/api/search?q=饲料添加剂` → 200，20 hits，字段为 `article_id,chapter_id,doc_id,chapter_title,chapter_number,article_number,title,excerpt,relevance` —— **无任何 version 字段** |
| 3 | migration **不在任何 CI workflow 里** | `deploy.yml` 只跑 `npm ci` / `tsc --noEmit` / `wrangler deploy` / Pages；`seed-compliance.yml` 只跑 `migrate_c1.sql` + `migrate_c15.sql`。**无 `migrate_versioning.sql` 调用**（grep 全 workflows 确认） |
| 4 | migration **只在本地 D1 跑过** | 本地 `.wrangler/state/.../60eecc35.sqlite` 有 `corpus_versions` / `doc_versions` / `article_versions` / `articles_fts_old`，`articles_fts` 列含 `version_id`；另一份 `61335ebc.sqlite`（迁移前快照）四表全无 |
| 5 | **hydrate 无条件 JOIN 版本表** | `hybrid-retriever.adapter.ts:435-448`：`LEFT JOIN article_versions av` + `LEFT JOIN doc_versions dv` —— **不在 `if (versionIds)` 分支内**，任何 `/api/search` 请求都会执行 |
| 6 | 表不存在 → 查询直接抛错 | SQLite 实测：同样的 SQL 在无 `article_versions` 的库上 → `OperationalError: no such table: article_versions` |
| 7 | `hydrate` 无 try/catch，异常直接冒到路由 | `search()` 第 227 行 `return { ...(await this.hydrate(...)) }`，无兜底 |
| 8 | 无法从本机取证生产 D1 | `wrangler whoami` → not authenticated；terminal 直连与 `127.0.0.1:7897` 代理均 `000`；Cloudflare Dashboard 需登录 |

**为什么父任务没抓到**：父任务（t_7ebe804f）只实测了生产 API 现状（404 / 无 version 字段），把它记为「待 push」，但没比对「push 后新代码会执行哪条 SQL」与「生产 D1 有没有那张表」。

### 推送前门禁（已跑，全绿）
- `npx tsc --noEmit` → **0 错**
- `npm test` → **325/325 passed**（21 files）
- 未 push commit 实为 **9 个**（不是 8）：父任务新增的 `cc33311` 文档 commit 使 ahead 从 8 变 9

### 两档方案

**快档 · 先跑 migration 再 push（推荐）**
1. 拿 D1 写权限凭据（`c1-status.md` §4.8 记录：本地 `wrangler login` 走 OAuth 带 `d1:write`；或新建带 D1 Edit 的 API Token，TTL 留空）
2. `npx wrangler d1 execute siliao-db --remote --file ./migrate_versioning.sql`（**只增不改**：仅 CREATE TABLE/INDEX + ALTER RENAME + INSERT 新表，不 UPDATE/DELETE 现有行；`articles_fts_old` 留作回滚保险）
3. 核对自检计数（migration 末尾注释已备好 SELECT）：`corpus_versions=1` / `doc_versions=196` / `article_versions=3162` / `articles_fts=2976` / `docver_current=196`
4. 再 push 9 个 commit → 部署 → 生产实测 `/api/versions` 200 + `/api/search` 带 version 字段
- 成本：约 30 分钟（含凭据）
- 风险：migration 本身「只增不改」，但**必须先备份**（生产 3162 条）；FTS 表换名若中途失败需重跑（文件已做幂等）
- 不可逆性：**低但非零** —— FTS5 表 RENAME 属结构变更，失败重跑会 `DROP articles_fts_old`

**对档 · 拆 push：先推 docs，版本代码留本地**
1. 把 9 个 commit 里的 **5 个 docs/语料 commit** 先推（`cc33311` / `c3a9b75` / `3cc831d` / `1a08184` / `0a3714e`）—— 但 `deploy.yml` 无 `paths-ignore`，**纯 docs push 仍会全量部署 Worker + Pages**，所以这条不能规避部署，只能规避「带版本代码上线」
2. 版本 4 个 commit（`e2496f1` / `0230d4f` / `96b291a` / `374173c`）留在本地，等生产 migration 跑完再推
3. 代价：需要 `git reset` / 重建分支或 cherry-pick 到新分支，**改动 3 个已跟踪语料文件**（`data/index/minimax/*.json` 与 11 个 `minimax/**/*.md` 混在同一批 commit 里，拆分要小心）
- 成本：1-2 小时，且有历史重写风险
- 收益：生产零暴露窗口

**⚠️ 无论哪档，都不要「先 push 再补 migration」** —— 部署与 migration 之间存在窗口期，窗口内全站检索 500。

### 需要你拍板
1. 走快档还是对档？
2. D1 写权限凭据由你提供（`wrangler login` OAuth 或带 D1 Edit 的 API Token），还是我按 `c1-status.md` §4.6 的序列自己尝试？
3. 生产 D1 备份由谁做（3162 条条文，migration 前必须有备份）？
  [2026-12-06 16:21] qingmang: ## ✅ 阻塞已从「推断」升级为「实测事实」（补证据）

### 实测复现：无版本表 + 新代码 = 500

用**迁移前快照库**（`61335ebc.sqlite`，与生产 D1 同构）跑新代码 hydrate 的**原样 SQL**（`hybrid-retriever.adapter.ts:435-448`）：

```
样本 article_id: ['000封面_000封面_封面01_L__p001', ...]
RESULT: 抛错 -> Error: no such table: article_versions
=> 新代码 hydrate 在无版本表的库上会抛错, search() 无 try/catch -> /api/search 500
```

### 生产同构性核验（排除「生产其实已跑过 migration」）

| 项 | 快照库（未迁移） | 生产 D1（API 实测） | 一致 |
|---|---|---|---|
| `articles_fts` 列 | `article_id,chapter_id,doc_id,number,title,text`（6 列，**无 version_id**） | `/api/search` hits 字段 `article_id,chapter_id,doc_id,chapter_title,chapter_number,article_number,title,excerpt,relevance`（**无 version_id / doc_version_id / version_status**） | ✅ |
| 版本四表 | `corpus_versions` / `doc_versions` / `article_versions` / `articles_fts_old` **全不存在** | `/api/versions` → 404（旧代码无此路由，间接印证未上线） | ✅ |
| 表数 | 13 | — | — |
| documents | 196 | 生产 `/api/documents` 196（父任务实测） | ✅ |

⚠️ 唯一无法直接取证的是「生产 D1 是否已跑 migration」本身 —— `wrangler whoami` 未认证、terminal 直连/代理均 `000`、Dashboard 需登录。**但上表三路交叉印证已足以判定：生产未跑。**

### 推送前门禁（已跑，全绿，不构成阻塞）
- `npx tsc --noEmit` → 0 错
- `npm test` → **325/325 passed**（21 files）
- 未 push commit 实为 **9 个**（父任务 `cc33311` 文档 commit 使 ahead 8→9），卡片标题写的 8 个已过时

### 结论
**不 push。** 等拍板（快档：先跑生产 migration 再 push；对档：拆 push 只推 docs，版本代码留本地）。详见上一条评论的两档方案与三项待拍板事项。

补一句给下一棒：**`deploy.yml` 没有 `paths-ignore`**，所以「只推 docs 规避部署」这条对档并不能避免部署本身，只能避免带版本代码上线 —— 若要真正零暴露，得先把 `paths-ignore` 加进 `deploy.yml`（那是另一个改动，会改部署语义）。

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
