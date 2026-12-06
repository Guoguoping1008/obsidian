---
type: kanban-task
kanban_id: t_7ebe804f
status: done
assignee: qingmang
created: 2026-12-06 15:51 by user
completed: 2026-12-06 16:13
tags: ['kanban', 'qingmang', 'done']
synced_at: 2026-12-06T16:19:03
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_7ebe804f
children: "t_0ff6f5a6,t_15cd795b,t_3a124b97,t_5038d7f7,t_68b88eb3,t_6d4bd873,t_740d1b8c,t_7f0859a2,t_94774713,t_987863ca,t_a7bbce59,t_b93f4cc0,t_c24d9f25,t_c8994dd1,t_d9666f4f,t_e2b7d3d8,t_e48bd01d,t_ebe99437,t_f8b05a17,t_fa5c760a,t_ff794259"
---

# siliao 未完成功能清单 17 项（2026-12-06 实测）

**任务 ID**: `t_7ebe804f`  
**状态**: `done`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 15:51 by user  
**完成时间**: 2026-12-06 16:13  

## 子任务

- `[[t_0ff6f5a6]]`
- `[[t_15cd795b]]`
- `[[t_3a124b97]]`
- `[[t_5038d7f7]]`
- `[[t_68b88eb3]]`
- `[[t_6d4bd873]]`
- `[[t_740d1b8c]]`
- `[[t_7f0859a2]]`
- `[[t_94774713]]`
- `[[t_987863ca]]`
- `[[t_a7bbce59]]`
- `[[t_b93f4cc0]]`
- `[[t_c24d9f25]]`
- `[[t_c8994dd1]]`
- `[[t_d9666f4f]]`
- `[[t_e2b7d3d8]]`
- `[[t_e48bd01d]]`
- `[[t_ebe99437]]`
- `[[t_f8b05a17]]`
- `[[t_fa5c760a]]`
- `[[t_ff794259]]`

## 任务描述

范围口径：合同 v3 承诺范围 + 仓库既有清单。17 项 = A(4) + B(7) + C(6)；另有 D1 已完成未上线、E1-E3 数据缺陷。

交付物：
- docs/unfinished-features-2026-12-06.md
- docs/unfinished-features-2026-12-06.html

关键约束：
- A4 阶段 2 需重灌 D1 + 重跑 bge，不可逆，必须人工拍板
- B1 37 条规则校核需人做判断，不可自动化
- 合同期 2026-12-10 → 2027-12-31

取证：生产 API 实测 2026-12-05 + 仓库文件 + 本地代码检索。

Latest summary:
按 2026-12-06 实测重写并交付《siliao 未完成功能清单》：17 项（A4+B7+C6）结论维持，但复核修正了 9 处数字/措辞、新增 E4「限量类问答召回缺口」、并登记了复核期间并发 agent 产出的 A3/E2 抽取器。交付物 md + html 已本地提交（cc33311，仅这两个文件），未 push（push 会触发 deploy.yml 生产部署）。

Comments (1):
  [2026-12-06 16:13] qingmang: **hotspot: `minimax/04标准及标准目录/02_饲料卫生标准/0953.md` — 工作区有未提交的 1 行改动（`GB 13078—2018` → `2017`），生产 D1 实测已是 2017，提交前须确认不是并发 agent 的改动。**

复核期间（16:07-16:08）工作区另新增 4 个**未跟踪**产物，正好覆盖本清单的 A3 / E2：

- `build/export/extract_gb13078_limits.py`（23 KB）+ `gb13078_limits.json`（108 KB）→ **161 条限量记录 / 24 项 / 2 unparsed_cells**，脚本自述"不写生产、不调接口、不做 git 操作"
- `build/export/extract_doc_dates.py`（32 KB）+ `doc_dates.json`（528 KB）→ 196 条，**doc_number 174/196（基线 53）· effective_date 109/196（基线 0）· publish_date 94**

→ 派 A3（t_6d4bd873）/ E2 相关卡之前先认领这批产物，别重复劳动；灌库属写生产，须与 A4 阶段 2 的重灌窗口一起拍板。

本次交付：`docs/unfinished-features-2026-12-06.md` + `.html` 已按 2026-12-06 实测重写并本地提交（`cc33311`，仅这两个文件，**未 push** —— push 会触发 `deploy.yml` 生产部署）。工作区其余 4 处未提交改动保持原样未动。

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
