---
type: kanban-task
kanban_id: t_94fb7501
status: cancelled
assignee: qingmang
created: 2026-08-31 11:20 by user
cancelled: 2026-08-31 11:25
synced_at: 2026-08-31T11:30:00
tags: ['kanban', 'qingmang', 'cancelled', 'ocr-eval', 'hardware-block']
workspace: E:\workspace\siliao
parents: ""
children: ""
---

# [siliao] 评估 Unlimited-OCR 替换 PaddleOCR 流水线 — 延期

**任务 ID**: `t_94fb7501`
**状态**: `cancelled`(硬件不达标,延后到配备目标 GPU 的机器再启动)
**负责人**: `[[qingmang]]`
**创建时间**: 2026-08-31 11:20 by user

## 业务目标

把当前 `build/ocr/pic2md.py`(PaddleOCR 中文 v4,开方向分类)和 `build/ocr/run_mineru.py`(PDF/扫描版)作为两条基线,
横向评估 baidu/Unlimited-OCR 是否值得作为 RAG 灌库前的统一 OCR 入口(卖点:one-shot 长视野 + 结构化输出)。

约束:
- 输入: `raw-pic/` 下 47 张手机翻拍测试图
- 横评指标: 字段覆盖率 / 行序正确率 / 字符集分布 / 公式+表格命中率
- 显存预算: 8GB
- 工程目标: 上线后 offline batch 跑 raw-pic 全量 + data/raw/ 全部 PDF

## 双档方案(未执行即延期)

### 快档(原计划 0.5d)
- `uv venv .venv-unlimited --python 3.12.3` + 装 README 锁版依赖
- 写 `build/ocr/run_unlimited.py`,transformers 路径,offline + 单图串行
- 用 `--from-cache` 复用现有 `raw_ocr/*.json`,加快档首轮验证
- 产出 `data/markdown/feed-law-collection-2023/unlimited_ocr/*.md`

### 对档(原计划 1d)
- 写 `build/ocr/eval_compare.py`: 同图分两路(现有 PaddleOCR / Unlimited-OCR),
  输出覆盖率 + 字符差 + 段落顺序 diff 三项 CSV
- 接 `evals/`,作为 `qa_faithfulness_report.md` 配套的 OCR 层 baseline
- 若 Unlimited-OCR 全面胜出,考虑替换 pic2md 入口;否则保留 PaddleOCR

## 取消原因 — 硬件硬卡点

| 维度 | Unlimited-OCR 锁版 | 本机现状 | 冲突 |
|---|---|---|---|
| Python | 3.12.3 | 3.11.15(uv 已补 3.12) | ✓ 可达 |
| torch | 2.10.0+cu129(Linux only wheel) | Windows + 无 WSL | ✗ 死锁 |
| 显卡 | ≥16GB(3B BF16 单权 6GB + KV) | RTX 2060 SUPER 8GB(compute_cap 7.5) | ✗ 装得上也跑爆 |
| transformers | 4.57.1 | 现有 .venv-ocr 4.57.6(.venv-unlimited 全新) | ✓ 接近 |
| 显存温度墙 | 单 base 模式 (1024×1024) 也要 ≥10GB | 8GB | ✗ gundam/base 都得量化或降图 |

**根因**:README 锁版 + 仓库 `infer.py` 是 SGLang 客户端(不是 transformers 离线),意味着作者从未承诺过 Windows 单机路径。
再加上 RTX 2060 SUPER 8GB 装不下 3B BF16,即使退到 int8 量化的 vLLM 也只能勉强跑 demo 单图。

→ 本机(Windows + RTX 2060)不是合适测试床。改造环境(WLS2 + GPU passthrough 或换 Linux 主机)
比折腾 compat mode 划算。

## 还债触发器(重启信号)

满足任意 2 条即可重启:
1. 拿到 ≥16GB 显存的 Linux 主机(本机 RTX 4090/A5000 起步,或者云上 A10/H100)
2. 业务侧出现"扫描版法规进库"或"手写体翻拍"超出 PaddleOCR 当前能力
3. 新版 Unlimited-OCR 出 Windows wheel / 出 mini 模型(2B 或 1B)
4. 出现 deepseek-ocr 或 paddleocr-vl 的更低硬件门槛分支通过评测

## 关键债项(重生时盯紧)

- **P0**: 没有 OCR 前端基线评测 — `evals/` 只有 faithfulness / retrieval,OCR 端无 recall 指标
- **P0**: raw-pic/ 在 .gitignore,只能本地用,无 git diff 复演
- **P1**: 现有 PaddleOCR + MinerU 双管线并存,入口分裂(章节归属 bug 见于 commit 42ad05c)
- **P2**: test 目录图片无 ground-truth 标签 — 评估"覆盖率/行序"需要先请业务给一份金标

## 进度日志

- 11:18 user 拍板 `47 张都跑` + `uv 装独立 venv` + `显存稳定优先`
- 11:20 创建任务,准备 uv venv + 拉 HF 模型
- 11:22 验证 torch 2.10.0+cu129 在 PyPI/uv 仅 manylinux wheel,Windows 不可装
- 11:24 验证 RTX 2060 SUPER 显存 8GB,装 3B BF16 必然 OOM(预估峰值 ~11GB)
- 11:25 决策:停手记录,不消耗 GPU 时间在 unpiloted path 上
- 11:25 取消任务,沉淀为 ADR + 项目债项

## 产物

- `[[ADR-002]] · Unlimited-OCR 横评延期(本任务衍生)
- `siliao · 技术决策.md` 增加"OCR 前端选型"未拍板项
- `siliao · 任务看板.md` 子任务时间线追加 1 条 cancelled
