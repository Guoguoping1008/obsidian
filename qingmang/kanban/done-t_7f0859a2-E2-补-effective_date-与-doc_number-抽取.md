---
type: kanban-task
kanban_id: t_7f0859a2
status: done
assignee: qingmang
created: 2026-12-06 15:52 by user
completed: 2026-12-06 21:34
tags: ['kanban', 'qingmang', 'done']
synced_at: 2026-12-06T21:39:17
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_7f0859a2
parents: "t_7ebe804f"
---

# E2 补 effective_date 与 doc_number 抽取

**任务 ID**: `t_7f0859a2`  
**状态**: `done`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 15:52 by user  
**完成时间**: 2026-12-06 21:34  

## 父任务

- `[[t_7ebe804f]]`

## 任务描述

详见 docs/unfinished-features-2026-12-06.md 对应条目（E2）。取证：2026-12-05 生产 API 实测 + 仓库文件 + 本地代码检索。

Latest summary:
E2 交付 v4 抽取器，独立复核 33 项检查 0 FAIL。修掉 v3 的 3 个真缺陷：B12 被引文档施行日被当成本文档生效日（1 条语义冒充，生效日早于公布日 6 个月）、B13 inferred 缺失 94 条无原因、B14 复核清单漏 3 条「既冲突又被改写」。父会话 17:02 的拍板点 ①②已解决无需拍板，③（18 条 doc_number 冲突）产出 34 行人工复核清单待业务判定。commit 07a38d0 本地未 push。

Comments (4):
  [2026-12-06 15:55] qingmang: 已派发子任务执行（deleg_61bf0c8c，模型 minimax-m2.7，2026-12-06）。约束：不得 git 写操作、不得写生产、不得改既有文件（E1 除外其指定的 0953.md）、必须真跑验证并回读。结果回来后由 minimax-m4 独立复核，通过后本卡才 complete。
  [2026-12-06 17:02] qingmang: 父会话复核（任务因 minimax-m2.7 HTTP 429 Token Plan 限流标记 failed，但产物已落盘）：doc_dates_v2.json 196 条记录，real_documents 177（跳过 19 个目录/封面伪文档）；doc_number 165/177（基线 53）、effective_date 148/177（基线 0）、publish_date 146。三个问题需拍板：① 78 条 effective_date 为 low 置信度，basis 是『公告类未写具体日期，以文末落款成文日期回填』——成文日期不等于生效日，属语义冒充，不能直接当 effective_date 用；② 48 条缺失未标注原因（任务要求第 4 项未满足）；③ 与 documents.json 现有 doc_number 冲突 18 部，抽查显示现有值是脏数据（如『日中华人民共和国农业部令2017年第8号』），抽取值更干净。
  [2026-12-06 17:16] qingmang: **B7 复核（t_ebe99437）登记 —— E2 抽取结果未回填到版本表**

来自 B7 版本追溯独立复核（2026-12-06 本地 D1 只读实测）。

**D-B7-6（中利息）· `doc_versions.effective_date` 全空，数据停在 E2 表**
- `doc_versions` 196 行：`issue_date` / `effective_date` / `source_url` **均 0/196 非空**；`documents` 表同样 0/196。
- 但 `regulation_effective_dates`（196 行，E2 抽取器 `extract_doc_dates.py` 产物）**100% 覆盖全部 `doc_versions.doc_id`**（交叉验证：无对应生效日期行的 doc_id = 0），含 `publish_date / effective_date / evidence / evidence_article_id / extractor_confidence / basis`。
- 后果：版本谱系行缺生效日期，「现行有效版本」判定只能靠 `status` 单字段。
- 建议：E2 回填时**一并写 `doc_versions`**，别只停在 E2 表。

**N4 · `doc_number` 文号冲突（会污染未来的谱系读接口）**
- `documents.doc_number` 与 `doc_versions.doc_number` 均 **53/196** 非空，两者**一致**（documents 有而 doc_versions 没有的 = 0）。
- 但 `regulation_effective_dates.doc_number` 与之**冲突**。例：`01法规_01_（一）法规_01_饲料和饲料添加剂管理条例`
  - `documents` / `doc_versions` = 「中华人民共和国国务院令 **2011 年第 609 号**」
  - `regulation_effective_dates` = 「中华人民共和国国务院令 **第 266 号**」
- 后果：谱系读接口若 join 两表，`doc_number` 会给出两个答案。**建议明确只取 `doc_versions` 侧，并在 E2 表侧标注冲突**，不静默择一。

完整报告：`B7-版本追溯-复核-定稿-2026-12-06.md`（B7 卡附件）。
  [2026-12-06 21:34] qingmang: **E2 完成 —— v4 抽取器交付，独立复核 33 项检查 / 0 FAIL**

commit `07a38d0`（本地，**未 push** —— deploy.yml 为 push 触发）。只提交本卡 6 个文件，并发 agent 的 55 处未提交改动未被带入。

## 父会话 17:02 三个拍板点的处置

| 拍板点 | 处置 |
|---|---|
| ① 78 条 low 置信 effective_date 是语义冒充 | **已解决，无需拍板**。v3/v4 拆三层：`effective_date` strict 65 / `inferred` 83（须带免责）/ `signature_date` 99（独立字段）。实测 `signature == strict` **0 条** |
| ② 48 条缺失未标注原因 | **已解决，无需拍板**。v4 五个字段缺失原因覆盖 100%（14/112/94/31/78 全部有原因） |
| ③ doc_number 与 documents.json 冲突 18 部 | **需业务拍板**。v4 不自动覆盖，产出 `doc_number_review_checklist_v4.md`（34 行）：冲突 18（其中 10 条既有值是脏数据、8 条两值均干净须人工判定）/ 实质改写 11 / 排除的引用标准号 5 |

## 本轮复核在 v3 上新发现并修掉的 3 个真缺陷

**B12（🔴 语义冒充）** v3 的 66 条 strict 里有 1 条把**被引法规的施行日**当成本文档生效日：《农业部办公厅关于贯彻落实饲料行业管理新规…》v3 给 `eff=2012-05-01`，原文是「**《饲料和饲料添加剂管理条例》**…已于2012年5月1日起正式施行」，该文落款 `2012-11-27` —— 生效日早于公布日 6 个月。v1 也错在这，v2 靠落款回填躲过，v3 拆 strict/inferred 时又捞回 strict。修法：新增 `detect_citation_effective()`，三条判据同时命中才降级。**窗口方向刻意收窄** —— 第一版把书名号窗口放宽到日期之后，实测误伤《兽药注册评审工作程序》（`2021-04-15` 是本文档公告第392号自身施行日，《兽药管理条例》在其后一句）；收窄后命中 1 / 误报 0。

**B13（🟡）** v3 的 B10 声明覆盖 5 个字段，实测 **94 条 `effective_date_inferred` 缺失全部无原因**。

**B14（🟡）** `write_checklist()` 用 `if 冲突 / elif 改写`，吞掉 3 条同时满足的记录 —— 「抽取值做过实质改写」这个事实在冲突清单里丢了。改写数 8 → 11。

## 复核判据本身修了 4 处（避免假 FAIL）

第一版报 5 个 FAIL，逐条取证后 **4 个是我判据问题、1 个是真缺陷**。修正后同一套判据下 **v3 FAIL 4 项 / v4 FAIL 0 项** —— 判据有区分力，没被改松到失去意义。

## ⚠️ 必须登记：ADR-0010 §5 基线失效

ADR-0010 §5「v1 vs v2 裁定」的实测前提**已不成立**：

| 项 | ADR-0010 记录 | 本轮实测 |
|---|---|---|
| v1 vs v2 `effective_date` 不同 | **4 处**（v1 对 3 / v2 对 1） | **0 处** |
| v1 vs v2 `publish_date` 不同 | 11 | 11 ✓ |
| v1 vs v2 `doc_number` 不同 | 40 | 40 ✓ |

原因：`doc_dates_v2.json` 于 **17:23:44 被重跑**（快照 17:23:43 md5 `d33499f7…` vs 当前 `3a898793…`），而 `extract_doc_dates_v2.py` **md5 未变** —— 抽取器没改，是**语料变了**：`articles.json` mtime `17:21:11`，`git diff` **4464 行**（+2212/−2254）**未提交**。重跑使 v1/v2 收敛，ADR-0010 逐条判定的证据在当前语料下无法复现。

**B5 若要重拍数据源，须重做 v1 vs v4 对比，不能引用 ADR-0010 §5 原文。** `articles.json` 4464 行改动的归属未确认（并发 agent 产物，父卡已登记 hotspot）—— **本卡无法自行了结**。

## 未做

不写生产 D1（不可逆，须与 A4 阶段 2 同批拍板）/ 不 push / 18 条 doc_number 冲突的人工判定需业务拍板 / 83 条 inferred 真实性不可验证（只能标免责）/ 9 条「生效早于公布」逐条看原文均为税收类回溯条款，**未做法律效力核实**。

B7 建议的「E2 回填时一并写 `doc_versions`」（`doc_versions.effective_date` 0/196 非空）已登记，等拍板。

## 交付物

- `build/export/extract_doc_dates_v4.py`（md5 `bc194aeb…`）
- `build/export/doc_dates_v4.json`（md5 `2908d812…`，196 条 = 177 真实 + 19 伪文档）
- `build/export/doc_number_review_checklist_v4.{csv,md}`（34 行）
- `docs/e2-effective-date-doc-number-2026-12-06.{md,html}`（HTML 手机可看、深浅色自适应、零外部依赖，桌面 1280 / 手机 375 双视口零横向溢出）

v1/v2/v3 产物全部保留不动作基线。v3/v4 产物均逐字节可复现。

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
