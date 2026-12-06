---
type: kanban-task
kanban_id: t_9201c760
status: blocked
assignee: qingmang
created: 2026-12-06 23:12 by qingmang
completed: 
tags: ['kanban', 'qingmang', 'blocked']
synced_at: 2026-12-06T23:31:58
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_9201c760
parents: "t_029c2a47"
children: "t_f275849f"
---

# 灌库后重跑引用准确率基线 —— citation_accuracy_baseline.json 记录的是旧索引 article_id

**任务 ID**: `t_9201c760`  
**状态**: `blocked`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 23:12 by qingmang  

## 子任务

- `[[t_f275849f]]`

## 父任务

- `[[t_029c2a47]]`

## 任务描述

## 背景

t_029c2a47 全量重建了 `data/index/minimax/`（commit 4b5134f），15 个 article_id 消失、2 个新增。其中一条被 `evals/citation_accuracy_baseline.json` 引用：

```
02制度文件_01_（一）新产品审定_03_关于新饲料添加剂申报材料要求的公告__a019_s00
```

该 id 已不存在 —— 剥注释后文本变短，原 `__a019_s00` + `__a019_s01` 合并为单条 `__a019`。

## 现在不会坏（已核实）

`evals/citation_accuracy_baseline.json` 是**生产 API 缓存**（`eval_citation_accuracy.py` 从 `https://siliao-web.pages.dev/api` 抓的答案 + 引用），CI 用它离线复算，**不校验仓库索引**。生产 D1 仍是旧索引（灌库被 Cloudflare token 权限挡住，见 `CLOUDFLARE_D1_TOKEN`），所以基线与生产一致、当前有效。

## 触发器

**D1 用新索引重灌之后**（不是现在）。届时基线里的 article_id 与生产返回的会不一致，必须重跑：

```
python evals/eval_citation_accuracy.py --live --update-baseline
```

## 验收

1. 基线里所有 `article_id` 都能在 `data/index/minimax/articles.json` 里找到（用 `scan_dangling2.py` 复扫，期望 0 命中）
2. `citation_accuracy_report.md` 引用准确率 ≥ 95%（阈值在 `eval_citation_accuracy.py` 的 `THRESHOLD_CITATION_ACCURACY`）
3. 无引用用例占比 ≤ 20%

## 依赖

- 前置：D1 灌库（需要带 D1 Edit 权限的 API Token，存为 secret `CLOUDFLARE_D1_TOKEN`；现有 `CLOUDFLARE_API_TOKEN` 只给 Workers/Pages，D1 写返 401/403）
- 灌库 workflow：`seed-compliance.yml`；`build/export/seed.sql` 已在 t_029c2a47 重生成（gitignored，不入库）

## 边界

- 只动 `evals/citation_accuracy_baseline.json` 与它产出的 report / jsonl
- 不改 `data/index/minimax/`，不改抽取器


Latest summary:
触发器实测未满足，本卡三项验收均未到执行时点（非失败，是前置未就绪）。已实测：(1) 生产 D1 仍是旧索引 —— 用不烧 LLM 的 GET /api/search 探到 __a019_s00/__a019_s01 在生产仍是两条，仓库新索引已合并为单条 __a019，累计 69 个 unique id 中 3 个只存在于旧索引；(2) 生产 POST /api/qa 连续 5/5 返 429「已达到 Token Plan 用量上限」（含 60s 间隔重试，非瞬时）—— 即便 D1 灌库完成本卡也跑不了。已核实卡片「现在不会坏」成立：离线复算 exit 0（引用准确率 100.0% / 无引用 0.0% / 同步 15/15），基线 15 用例 39 引用 0 error，scan_dangling2 悬空 1 处与卡片一致。需人工解决两个前置：A) 建带 Account→D1→Edit 权限的 API Token 存为 secret CLOUDFLARE_D1_TOKEN（现有 CLOUDFLARE_API_TOKEN 无 D1 权限，seed-compliance.yml 实测 401/403；gh 未登录无法核对 secret 是否已建）；B) 升级 LLM Token Plan 或购买积分解除 429。另：隔离实测发现 --update-baseline 在 API 失败时仍覆盖基线且 error=None，会把现有 100% PASS 基线静默写坏 —— 已派 t_7a4b59f0 修守卫（t_f275849f 因误 gate 已作废）。**重跑前必须先完成 t_7a4b59f0**，否则失败会写坏基线。完整实测数据见卡内评论。

Comments (2):
  [2026-12-06 23:19] qingmang: ## 实测核查结论（2026-12-06，触发器**未满足**，本卡不能执行重跑）

不按卡片快照下结论，逐项实测：

### 1. 触发器状态：生产 D1 **仍是旧索引** → 不能跑 `--live --update-baseline`

用**不烧 LLM** 的 `GET /api/search` 探生产 D1（`degraded=false`，检索正常）：

| 查询 | hits | 生产有 / 新索引无 |
|---|---|---|
| 三废处理报告 | 20 | 2 |
| 中试生产总结 | 20 | 3 |
| 联合申报协议书 | 20 | 1 |
| 新饲料添加剂申报材料要求 | 20 | 1 |

累计 69 个 unique article_id，其中 **3 个只存在于旧索引**：

```
02制度文件_01_（一）新产品审定_03_关于新饲料添加剂申报材料要求的公告__a019_s00
02制度文件_01_（一）新产品审定_03_关于新饲料添加剂申报材料要求的公告__a019_s01
02制度文件_01_（一）新产品审定_07_饲料和饲料添加剂畜禽靶动物有效性评价试验指南（试行）__a011_s03
```

`__a019_s00` + `__a019_s01` 在生产里**仍是两条**，仓库新索引已合并为单条 `__a019` → 生产 D1 未重灌，**卡片触发器未满足**。

### 2. 卡片「现在不会坏」**实测成立**

- `python evals/eval_citation_accuracy.py`（离线复算，CI 走这条）→ **exit 0**
  - 引用准确率 **100.0%** ≥ 95% ✅
  - 无引用占比 **0.0%** ≤ 20% ✅
  - 引用标记同步 **15/15** ✅
- 基线完好：`generated_at=2026-10-31T23:10:13`，15 用例 / 39 引用 / 0 error
- `scan_dangling2.py`（新=工作区，旧=61e8b98）→ 悬空 **1 处**，唯一命中 `evals/citation_accuracy_baseline.json` 的 `__a019_s00`，与卡片一致

### 3. ⚠️ 卡片未预见的**第二个独立阻塞**：生产 QA API 429 Token Plan 用量上限

`POST /api/qa` 连续 **5/5 全部 429**（含 60s 间隔重试，非瞬时抖动）：

```json
{"error":"llm_error","status":429,
 "body":"{\"type\":\"error\",\"error\":{\"type\":\"rate_limit_error\",
   \"message\":\"已达到 Token Plan 用量上限：请升级 Token Plan 套餐或购买积分补充用量。 (2056)\"}}"}
```

即**即使 D1 灌库完成，本卡也跑不了** —— `--live` 要打 15 次 `/api/qa`，全部会 429。需要先解决 LLM Token Plan 额度。

### 4. ⚠️ 隔离实测发现脚本缺陷：`--update-baseline` 在 API 失败时**仍覆盖基线**

在 scratch 隔离副本（输出路径全部重定向，**仓库基线未被触碰**，已 `git status` 复核为空）跑 `--live --update-baseline`，429 下：

```
[baseline] → .../ISO_baseline.json     ← 照样写盘
引用准确率   : 无法计算
无引用占比   : 100.0%
❌ 引用准确率无法计算 —— 全部用例都没产生引用
❌ 无引用用例占比 100.0% > 20.0%
exit=1
```

写出的基线每条 `answer=""` / `citations=[]` / **且 `error` 字段为 None** —— 失败被记成「成功但无引用」，基线从 39 引用被静默清成 0。

**这意味着**：若在 429 期间按卡片命令跑 `python evals/eval_citation_accuracy.py --live --update-baseline`，会把当前 100% PASS 的基线**写坏且不可自动恢复**（`error` 字段为 None，事后无法从基线分辨是 API 挂了还是 LLM 退化）。已派 `t_` 子卡修这个守卫。

### 5. 卡片数字偏差（不影响结论）

卡片写「15 个 article_id 消失、2 个新增」，实测任何基线都复现不出：

| 基线 → HEAD | 消失 | 新增 |
|---|---|---|
| 61e8b98 | 14 | 5 |
| 424097d | 13 | 5 |
| 8a6297c | 14 | 5 |

恒为 14/5 或 13/5。悬空引用只有 1 条这一结论不受影响。

### 6. 灌库前置仍未就绪

`gh auth status` → 未登录任何 GitHub host，无法核对 `CLOUDFLARE_D1_TOKEN` secret 是否已建。`seed-compliance.yml` 用的仍是 `secrets.CLOUDFLARE_API_TOKEN`（workflow 内注释自述该 token 无 D1 权限，实测 401/403）。

### 结论

本卡**三项验收均未到执行时点**，不是失败，是前置未就绪：
- 前置 A：D1 重灌（需带 D1 Edit 的 token，现有 token 无权限）
- 前置 B：LLM Token Plan 额度（429 硬阻塞）

前置 A、B 都解决后，按卡片命令重跑即可 —— 但**必须先修 `t_` 的 `--update-baseline` 守卫**，否则失败会写坏基线。
  [2026-12-06 23:30] qingmang: 前置修复已落地（t_7a4b59f0 完成，commit `c8c8f1b`，本地未 push）—— **本卡重跑基线现在是安全的**。

修好的东西：
- `call_api` 把 HTTP 200 的业务错误体（`error` 字段 / `status>=400` / 缺 answer+citations）一律翻译成 `RuntimeError`，`build_live` 会记 `error`（此前 429 被记成「成功但无引用」，`error` 保持 None）
- `--update-baseline` 加写盘守卫：任一 case 有 error / 成功数<总数 / 全部 `total_citations==0` → **拒绝写盘、基线字节不变、非零退出**；正常覆盖前留 `.bak`

实测证据（本地假 `/api/qa`，未碰生产 API 与仓库基线）：
- 旧版脚本 + 200 业务错误体：基线被覆盖，引用 39→0，error 记录 0 条（bug 复现）
- 新版脚本 + 同一响应：exit=1，基线 sha 不变，引用仍是 39
- 新版脚本 + 正常响应：exit=0，基线更新，`.bak` 与旧基线字节一致

仓库当前基线完好：`evals/citation_accuracy_baseline.json` 15 用例 / 39 引用，sha `6de6c525…`，离线复算仍 exit 0（100.0% / 0.0% / 同步 15/15）。

⚠️ 本卡触发器仍未满足（D1 未重灌 + 生产 LLM 429），**不要**在触发器满足前跑 `--live --update-baseline`；即便跑了，守卫也只会拒绝写盘，不会再写坏基线。

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
