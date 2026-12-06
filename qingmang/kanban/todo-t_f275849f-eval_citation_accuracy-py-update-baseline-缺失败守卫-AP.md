---
type: kanban-task
kanban_id: t_f275849f
status: todo
assignee: qingmang
created: 2026-12-06 23:20 by qingmang
completed: 
tags: ['kanban', 'qingmang', 'todo']
synced_at: 2026-12-06T23:58:13
workspace: scratch
parents: "t_9201c760"
---

# eval_citation_accuracy.py --update-baseline 缺失败守卫 —— API 挂时静默写坏基线且 error=None

**任务 ID**: `t_f275849f`  
**状态**: `todo`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 23:20 by qingmang  

## 父任务

- `[[t_9201c760]]`

## 任务描述

## 问题（隔离实测已复现）

`evals/eval_citation_accuracy.py` 的 `--live --update-baseline` **在 API 失败时仍然覆盖基线**，且失败被记成「成功但无引用」。

### 实测复现（scratch 隔离副本，输出路径重定向，未碰仓库基线）

生产 `/api/qa` 返 429（Token Plan 用量上限）时跑 `--live --update-baseline`：

```
[baseline] → .../ISO_baseline.json     ← 照样写盘，不看失败
引用准确率   : 无法计算
无引用占比   : 100.0%
❌ 引用准确率无法计算 —— 全部用例都没产生引用
❌ 无引用用例占比 100.0% > 20.0%
exit=1
```

写出的基线每条：
- `answer = ""`
- `citations = []`
- **`error = None`** ← 致命：失败被记成成功

后果：现有 100% PASS 基线（15 用例 / 39 引用）被静默清成 0 引用；事后**无法从基线分辨是 API 挂了还是 LLM 引用退化**（`error` 字段为 None）。

### 根因

`build_live()`（`evals/eval_citation_accuracy.py` 约 175-194 行）：

```python
try:
    result = call_api(q["q"])
except RuntimeError as e:
    print(f"    ⚠️ 失败: {e}", flush=True)
    item["error"] = str(e)      # ← 只在 call_api 抛 RuntimeError 时才记 error
    rows.append(item)
    continue
item["answer"] = result.get("answer") or ""
item["citations"] = result.get("citations") or []
item["score"] = score_one(result)
```

而 `/api/qa` 对 LLM 限流返的是 **HTTP 200 + `{"error":"llm_error","status":429,...}`** —— `call_api` 只在 `HTTPError` 时抛，200 的业务错误体被当成功。于是 `answer`/`citations` 取到空串/空数组，`error` 保持 None。

`main()` 的 `--update-baseline` 分支（约 331-345 行）**无条件写盘**，不看 `rows` 里有几个 error / 几个空引用。

### 要改什么

1. **`call_api` 识别业务错误体**：HTTP 200 但 body 含 `error` 字段（或 `status >= 400`）→ 抛 `RuntimeError`，让 `build_live` 记 `error`。
2. **`--update-baseline` 加写盘守卫**：出现下列任一情况时**拒绝覆盖基线**，非零退出并打印原因：
   - 任一 case 有 `error`
   - 全部 case 的 `total_citations == 0`
   - 成功 case 数 < 总数
   守卫触发时**基线文件保持原样**（这是关键 —— 宁可不动也不能写坏）。
3. 可选：写盘前把旧基线备份到 `citation_accuracy_baseline.json.bak`，或至少在报告里打印「基线已更新 / 已拒绝更新」。

### 验收

- 单元/集成测试覆盖：mock `/api/qa` 返 (a) 200+业务错误体 (b) 500 (c) 全空 citations (d) 正常 → 前三种**基线文件字节不变**且非零退出，第四种正常更新
- 现有离线复算 `python evals/eval_citation_accuracy.py` 仍 exit 0（引用准确率 100.0% / 无引用 0.0% / 同步 15/15）
- 不改 `data/index/minimax/`，不改抽取器

### 边界

- 只动 `evals/eval_citation_accuracy.py`（+ 它的测试）
- **不要**在本卡跑 `--live --update-baseline` 去更新真实基线 —— 生产 QA API 当前 429，见 t_9201c760 卡内实测

### 关联

- 发现于 t_9201c760（灌库后重跑引用准确率基线）的触发器核查
- 修好后 t_9201c760 才能安全重跑基线

Comments (2):
  [2026-12-06 23:20] qingmang: ⚠️ **本卡作废，请归档 —— 请改执行 t_7a4b59f0**

建卡时误把 `parents=[t_9201c760]` 当成「关联」传了，结果本卡 `gated_by=t_9201c760`。而 t_9201c760 的触发器实测未满足（生产 D1 仍是旧索引 + QA API 429），将长期阻塞 → 本卡永远不会自动放行。

更关键的是**方向反了**：本卡的修复必须在 t_9201c760 重跑基线**之前**完成（否则 429 期间重跑会把基线写坏）。gate 在下游卡上会形成死锁。

已建等价替代卡 **t_7a4b59f0**（无 parents，`gated=false`，status=ready），内容与本卡一致并标注了本卡作废。
  [2026-12-06 23:30] qingmang: 本卡已被 **t_7a4b59f0** 取代并完成，建议归档（作废）。

t_f275849f 被 gate 在 t_9201c760 上，而 t_9201c760 的触发器（D1 未重灌 + 生产 LLM 429）长期不满足 —— 那张卡不会自动放行，修复却必须在重跑基线**之前**落地。

实际修复已在 t_7a4b59f0 完成（commit `c8c8f1b`，本地未 push）：
- `call_api` 识别 HTTP 200 业务错误体 → 抛 `RuntimeError` → `build_live` 记 `error`
- `--update-baseline` 加写盘守卫：任一 error / 成功数<总数 / 全部引用为 0 → 拒绝写盘、基线字节不变、非零退出
- 24 项 unittest 全绿 + 本地假 API e2e 12/12（旧版脚本复现写坏基线，新版拒绝且 39 引用原样保留）

t_9201c760 已收到同一条说明。

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
