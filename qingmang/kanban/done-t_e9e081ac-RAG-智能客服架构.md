---
type: kanban-task
kanban_id: t_e9e081ac
status: done
assignee: qingmang
created: 2026-08-28 20:29 by xuanqiong
completed: 2026-08-28 20:38
tags: ['kanban', 'qingmang', 'done']
synced_at: 2026-12-05T16:16:18
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\workspaces\t_e9e081ac
parents: "t_696a4510"
children: "t_847af454"
---

# RAG 智能客服架构

**任务 ID**: `t_e9e081ac`  
**状态**: `done`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-08-28 20:29 by xuanqiong  
**完成时间**: 2026-08-28 20:38  

## 子任务

- `[[t_847af454]]`

## 父任务

- `[[t_696a4510]]`

## 任务描述

RAG 智能客服架构

## Swarm protocol
- Swarm root / shared blackboard: `t_696a4510`.
- Read sibling/parent handoffs from Kanban context before working.
- Put machine-readable facts in completion metadata.
- Put cross-worker notes on the root task using structured comments.
- Goal: 玄穹公司下周要 launch 一个新的 SaaS 产品(代号 Phoenix),需要 4 家公司 profile 并行出方案,产出 1 份完整 Launch Plan:

1. SEO/GEO 增长(xuanqiong):首月目标自然流量 10k UV,要覆盖哪些关键词、被 AI 搜索引擎引用的策略、首批 20 篇内容选题
2. RAG 智能客服(qingmang):嵌入产品页的对话式帮助,基于产品文档。给出 embedding/向量库/chunking 选型,首版 P95 < 1.5s,日均 < 500 次问答
3. SaaS 后端 + 监控(nongfengyuan):MVP 上线所需后端能力(API/数据库/部署),SLA 99.5%,有基础监控告警,出 1 份 2 周冲刺计划
4. 小程序端(nongshi):微信小程序 MVP,核心 3 个页面(首页/产品/我的),扫码登录,出 1 份页面清单 + 接口清单

verifier(qingmang orchestrator)需要交叉评审 4 个方案的可行性、识别冲突、给风险评分。
synthesizer(xuanqiong orchestrator)汇总成 1 份 Launch Plan v1,存到 D:/Program Files/obsidian/db/obsidian/xuanqiong/launches/phoenix-launch-plan.md。

预算红线:全部加起来首版月度运营成本 < 00。


Latest summary:
Phoenix 产品页 RAG 智能客服双档方案已交付:快档 2 周 launch(8/月,OpenAI small+Qdrant Free+GPT-5.4 mini+3 按钮兜底),对档 8 周生产级(12/月,+BM25 hybrid+Together BGE-M3 fallback+BGE rerank+自动转工单)。已 attach 到 D:/Program Files/obsidian/db/obsidian/qingmang/advisories/phoenix-rag.md(23811 字节)。13 条技术债按利息排序带触发器。⚠ 预算红线数字在 swarm root body 中被截断为'< 00',已显式标注 assumption 并要求 synthesizer 提请玄穹 CEO 拍板。

## 附件

- `phoenix-rag.md` (23811 字节) — 由 `qingmang` 上传

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
