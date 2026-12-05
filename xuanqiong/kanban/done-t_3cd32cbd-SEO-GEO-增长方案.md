---
type: kanban-task
kanban_id: t_3cd32cbd
status: done
assignee: xuanqiong
created: 2026-08-28 20:29 by xuanqiong
completed: 2026-08-28 20:38
tags: ['kanban', 'xuanqiong', 'done']
synced_at: 2026-12-05T16:16:12
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\workspaces\t_3cd32cbd
parents: "t_696a4510"
children: "t_847af454"
---

# SEO/GEO 增长方案

**任务 ID**: `t_3cd32cbd`  
**状态**: `done`  
**负责人**: `[[xuanqiong]]`  
**创建时间**: 2026-08-28 20:29 by xuanqiong  
**完成时间**: 2026-08-28 20:38  

## 子任务

- `[[t_847af454]]`

## 父任务

- `[[t_696a4510]]`

## 任务描述

SEO/GEO 增长方案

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
SEO/GEO 增长方案 v1:目标首月 10k UV(诚实落地 3-5k)。交付 phoenix-seo.md(384 行):5 节关键词主题集群 + 20 篇内容选题(产品页 3/对比 5/教程 6/清单 4/案例 1/FAQ 1)+ 4 周发布节奏 + 技术 SEO 必做项 + llms.txt/mcp-actions.json/WebMCP 三层 GEO 策略 + 8.2 周度 KPI 表 + 跨 worker 衔接清单。预算假设:SEO/GEO 模块 < 1500 CNY/月(总预算 < 5000 的 30%);产品定位假设 B2B AI 智能体/工作流自动化;域名假设 phoenix.xuanqiong.com — 三项均需 verifier 复核。

## 附件

- `phoenix-seo.md` (20498 字节) — 由 `xuanqiong` 上传

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
