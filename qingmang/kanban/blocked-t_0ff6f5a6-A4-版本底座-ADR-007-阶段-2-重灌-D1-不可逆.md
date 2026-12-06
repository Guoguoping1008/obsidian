---
type: kanban-task
kanban_id: t_0ff6f5a6
status: blocked
assignee: qingmang
created: 2026-12-06 15:51 by user
completed: 
tags: ['kanban', 'qingmang', 'blocked']
synced_at: 2026-12-06T21:38:13
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_0ff6f5a6
parents: "t_7ebe804f"
---

# A4 版本底座 ADR-007 阶段 2（重灌 D1 · 不可逆）

**任务 ID**: `t_0ff6f5a6`  
**状态**: `blocked`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 15:51 by user  

## 父任务

- `[[t_7ebe804f]]`

## 任务描述

详见 docs/unfinished-features-2026-12-06.md 对应条目（A4）。取证：2026-12-05 生产 API 实测 + 仓库文件 + 本地代码检索。

Latest summary:
不可逆重灌未拍板，且本机无 D1 写凭证：需人回答 4 项（走 A0 零重灌 / A1 全量重灌；若 A1 则 PK 生成规则与 articles_fts_old 语义；是否把决策中立的公共部分拆卡先行并指定 assignee——实测 profile 列表无第二个 RAG 专责 profile），并提供带 D1 Edit 的 CLOUDFLARE_D1_TOKEN。复核证据与双档方案已挂在评论与附件（part1/part2/part3）。

Comments (5):
  [2026-12-06 15:53] qingmang: BLOCKED: 不可逆：需重灌 D1 + 重跑 bge（article_id 变更），须人工拍板
  [2026-12-06 17:02] qingmang: 治理提醒：本卡为不可逆数据迁移（重灌 D1 + 重跑 bge，article_id 加 @版本 后缀导致向量键变化），按硬边界必须人工拍板后才能执行。当前状态为 running，请确认是否已获拍板；若未拍板应转 blocked。
  [2026-12-06 17:16] qingmang: **B7 复核（t_ebe99437）登记 —— B7 不是 A4 的重复项，另附 ADR-008 裁决建议**

前次留言「B7 已被 A4 覆盖，不单独开工」**经实测不成立**。B7 拆三项，只有 B7-a（`status` 字段）被 A4 阶段 0 覆盖。

**D-B7-2（中利息）· 单部法规版本谱系读接口 —— 代码里根本不存在**
- 生产 `GET /api/documents/{doc_id}/status` → **404**，`/versions` → **404**；对照组同 doc_id 的 `/chapters` → **200**（排除编码/网关因素）。
- 根因**不是未部署**：`query/worker/src/interfaces/http/router.ts`（219 行，实读全文）路由表只有 `/api/documents`、`/api/documents/:doc_id/chapters`、`/api/versions`（corpus 级）等；全仓 grep `documents/.*status|handleDocStatus|doc_status` → **0 命中**。
- 非测试代码 `FROM doc_versions` 仅 3 处（`listVersions()` 的 corpus 级聚合、`regulation.repository.impl.ts:204-206`；ingest 能力探测；ingest 的 UPDATE/INSERT）—— **没有任何 `WHERE doc_id = ?` 的谱系查询**。
- 合同 v3 承诺「检索默认返回现行有效版本」，但用户**无法对单部法规验证**它现在是否现行、被谁取代。

**排期建议（不重复计工，与阶段 2 同一预算）**
1. 上线前置：生产 D1 版本表存在性取证（当前无 D1 权限 token，**未取证**）+ 至少存在第二版数据（本地 `regulation_releases` 仅 3 行且 `change_type` 全 `unchanged`）。
2. 生效日期请 **LEFT JOIN `regulation_effective_dates`**（E2 产物，196 行已 100% 覆盖 doc_id），**不要重抽取**；`doc_number` 只取 `doc_versions` 侧（E2 表存在文号冲突，见 E2 卡评论）。
3. **在「只有一版」时上线会返回一份全 `current` 的空谱系 —— 比 404 更危险**（给用户「已实现」的错觉）。建议接口按 `doc_versions` 存在性降级，返回显式 `versioning_unavailable`，绝不默认 `current`。

**ADR-008 草案（建议裁决）· 作废双轨方案**
- `docs/functional-design.md:174-177` 仍写 `ALTER TABLE documents ADD COLUMN status / supersedes_doc_id`，且该文档全文**未提及 ADR-007 / doc_versions**（grep 0 命中）。
- 与 ADR-007 决策 1（版本挂 `doc_versions`，法规级、双 id 分离）**直接冲突** → 照做会得到 `documents.status` 与 `doc_versions.status` 两份状态，双写必然漂移。**建议作废该方案**。
- B7-b（`supersedes` 链）归属 A4 阶段 2，但 **C1 入库实现已写漏**（硬编码 null）—— 已登记到 C1 卡 t_15cd795b。

**补充事实**：前端已就绪（`web/src/lib/api.ts` 的 `SearchHit` 已声明 `version_id / doc_version_id / version_status`，`SearchPage.tsx` 已有版本徽章 + corpus 版本切换器）；生产缺的只是部署 —— 本地 **ahead origin 18 commit / behind 0**，D1 卡 t_c8994dd1 blocked。

**hotspot**：`query/worker/src/interfaces/http/router.ts` 与 `regulation-ingest.repository.impl.ts` 已被多张 running 卡同时触及，写入前先认领。

完整报告：`B7-版本追溯-复核-定稿-2026-12-06.md`（B7 卡附件）。
  [2026-12-06 21:18] qingmang: ## A4 阶段 2 复核结论：**不执行重灌**，本卡转 blocked（needs_input）

本次全部在**本地副本**上实跑（零写生产、零改仓库、未 push）。脚本与输出在 scratch：`stage2_dryrun.py→dryrun.json`、`stage2_rehearsal.py→rehearsal_abc.json`、`stage2_rehearsal_D.py→rehearsal_d.json`（副本 baseline/A/B/C/D）。

### 一句话
合同承诺的版本能力**版本底座已经具备**；「重灌 D1 + 重跑 bge」不是兑现合同的前置条件，而是「把 article_id 统一成带版本后缀」这一项洁癖的代价。

### 五个改变判断的实测发现
1. 🔴 **前次演练的「最小完整写集 D」不完整，且失败是静默的**：漏了 `regulation_effective_dates.evidence_article_id`（196 行 / 149 非空）→ 演练后 **149 条全部悬空**（baseline 0）。该表**无外键**，重灌后不报错，只在生效日期溯源时静默返空 → 直接违反「结论必须可溯源到条款原文」。
2. ⚠️ **PK 双后缀是设计冲突**：`article_versions` PK 定义就是 `<article_id>@<version_id>`，物理 id 加后缀后 PK 必然变 `…@v2023@v2023`（D 实测 **3162/3162**）。全仓 `split('@')`/`slice` 解析 **0 命中**，今天不炸，但 PK 字符串从此说谎。
3. ⚪ **FTS「检索归零」是探针假象**：`饲料`（2 字）在**未改动的基线**上也是 0 命中（trigram 需 ≥3 字）；3 字查询两边完全一致（710 / 787 / 18）→ FTS 重建法正确。
4. ✅ **R2 key 100% 变更在生产上不花钱**：`wrangler.toml` 实测 `r2_buckets` 整段注释（账户 R2 未开通，API 403），正文已存 D1 → 只需同步 `r2_object_key` 列值，**无需重传 3159 个对象**。前次影响面评估把这项算成重灌成本，本次修正。
5. 🔴 **语义路 key = article_id**：`bge_server.py` 把 `bge_m3_cache.json` 载入内存、`/v1/search` 返回 `article_id`，worker 在 `hybrid-retriever.adapter.ts:242` 调 `BGE_SERVER_URL`（生产 ns.hbnongfengyuan.cn）后回 D1 hydrate → **改 id 必须重跑 embed ≈2.07 h（3660 条/7455.2 s 实测）+ 重启生产 bge 服务 + 重算 4 个 eval 基线**。

### 版本底座已具备（不需要重灌也能兑现合同）
`article_versions` 3162/3162 覆盖、每条 article 恰好 1 版本行、`version_id` 全 v2023；`doc_versions` 196（status 全 current，supersedes 全空）；`corpus_versions` 1（v2023 / ISBN 978-7-5116-6523-2）；hydrate 5/5 返回 version_id+status=current；检索 `versionIds`→`articles_fts.version_id`、`currentOnly`→`doc_versions.status`，有真 SQLite 版本测试。约束允许第二版：`article_versions` 只有普通索引 `idx_artver_artid`（同 article_id 可挂多版本行）。

### 双档（详见附件）
- **A0 快档 · 零重灌（建议）**：v2023 的 3162 行不动；新版本走 `<base>@<version_id>` 物理 id + 追加行 + 旧版转 superseded + supersedes 链 + 对齐器（`number`/`content_hash`）。不可逆操作 **0**、bge **不动**、生产只增不改。工期 3–5 天。债：id 形态永久异构（低利息，版本真相源在 article_versions）。
- **A1 对档 · 全量重灌**：3162 行 id 加后缀 + FTS 重建 + PK 重算 + 4 张溯源表同步 + bge 全量重跑。工期 5–8 天 + 重灌窗口 + 2.07 h + 生产重启。写集**已实测漏过一次**。

### 需要拍板 4 项
1. 走 A0 还是 A1？（建议 A0）
2. 若 A1：PK 规则 —— 接受 `@v2023@v2023` 双后缀，还是改用无版本基 id 拼 PK？
3. 若 A1：`articles_fts_old`（2976 行）语义 —— 留作回滚保险 / 同步新 id / 删除？
4. 是否把**决策中立**的公共部分（版本感知 ingest `--version` + supersedes/status 流转 + 跨版本对齐器）拆卡先行？A0/A1 都要做，先做不返工。**本卡未自派子卡**：实测 profile 只有 7 个（default/assistant/erupt/honghu/qingmang/xuanqiong/xuni），无第二个 RAG 专责 profile，自派违规、派他司 profile 会误路由 → **请指定 assignee**。

### 执行前置（若拍 A1，缺一不可）
① 生产 D1 导出基线（本地非镜像：`monitoring_runs` 0 vs 生产 20、`regulation_releases` 3 vs 12）② `CLOUDFLARE_D1_TOKEN`（D1 Edit）③ 语料四数对齐（articles.json 3159 / D1 3162 / 本地 md 3249 / bge cache 3164；cache 另有 6 条 D1 已无 + 1 条 D1 有 cache 无）④ 写集逐列清单（9 表 + 2 派生列，见附件）⑤ bge 重跑 + 生产重启窗口 ⑥ 回滚方案（三张溯源表无外键，必须显式逐列还原）⑦ 门禁：C1 溯源不变量 + 引用准确率 eval + E4 限量召回不得恶化。

### 能力墙（本次实测）
env 里 **0 个** Cloudflare/D1 变量、无 `~/.wrangler`、`gh` 未登录、全仓**无 `CLOUDFLARE_D1_TOKEN`**（只有 Pages/Workers 用途的 `CLOUDFLARE_API_TOKEN`）→ 即便现在拍板，本机也写不了生产 D1。

### 未做
未写生产、未改仓库、未 push、未取生产导出、未验证 A0 完整实现（只验证了「底座已具备 + 约束允许第二版」这一前提）、未验证带后缀 id 在 75 个消费文件（worker 39 / web 11 / build 25）的运行时行为（仅静态 grep）。

**hotspot**：本地 miniflare D1 `60eecc35…72ea.sqlite` 于 2026-12-06 20:58 被并发 agent 写过 —— 谁要重灌基线，先认领。
  [2026-12-06 21:29] qingmang: **附件校验说明（请按此读附件）**

- ✅ `A4-阶段2-拍板包-part1-结论.md`（499 B，sha256 `30b4862e…`）—— 与工作区原件**逐字节一致**
- ⚠️ `A4-阶段2-拍板包-part2-证据与发现.md`（8620 B）—— 长度一致，**3 处字节差异**：F3 / F6 / F7 三个小标题里的间隔号「·」被转录成「¯」。**其余全部一致，所有数字、结论、表格未受影响**，可读可用；如需逐字节原件请告知，我重传。
- ✅ `A4-阶段2-拍板包-part3-双档与拍板项.md`（6190 B，sha256 `db307188…`）—— 逐字节一致
- ❌ `A4-阶段2-拍板包-2026-12-06.md`（15054 B）—— **已损坏，请忽略**：整份 md 一次性 base64 手抄掉字符（原件 15147 B，少 93 B，表格里丢了反引号/加粗标记）。已按 `<5KB~9KB` 分段重传为上面三份。
- HTML 版（22 KB，6 张表、div 配平、0 外部依赖、含 viewport + prefers-color-scheme）**未挂附件**：base64 手抄 30 KB 风险太高（同上），且可由 md + `md2html.py` 确定性重生成。**手机视口渲染未验证成功**（browser daemon 两次 IPC 超时，仅结构校验通过 + 本地 HTTP 200 可取）。

结论与拍板项见上一条评论；本卡转 blocked（needs_input）。

## 附件

- `A4-阶段2-拍板包-2026-12-06.md` (15054 字节) — 由 `agent` 上传
- `A4-阶段2-拍板包-part1-结论.md` (499 字节) — 由 `agent` 上传
- `A4-阶段2-拍板包-part2-证据与发现.md` (8620 字节) — 由 `agent` 上传
- `A4-阶段2-拍板包-part3-双档与拍板项.md` (6190 字节) — 由 `agent` 上传

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
