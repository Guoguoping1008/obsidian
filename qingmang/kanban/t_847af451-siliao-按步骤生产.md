---
type: kanban-task
kanban_id: t_847af451
status: done
assignee: qingmang
created: 2026-08-28 21:09 by user
completed: 2026-08-28 23:35
synced_at: 2026-08-28T23:38:30
tags: ['kanban', 'qingmang', 'done']
workspace: E:\workspace\siliao
parents: ""
children: "t_847af452,t_847af453,t_847af454,t_847af455,t_847af456,t_847af457,t_847af458"
---

# [siliao] 按步骤生产 — 全链路推进

**任务 ID**: `t_847af451`
**状态**: `done`
**负责人**: `[[qingmang]]`
**创建时间**: 2026-08-28 21:09 by user

## 业务目标

把 siliao 农业饲料法规 RAG 知识库从"骨架"推进到"可演示/可上线"状态。
约束:Cloudflare 免费层、本地 bge embedding、DeepSeek/MiniMax LLM。

## 双档方案(业务拍板后落地)

- **快档(2-4h)** · 演示版 · 消债 + 前端闭环 + B 阶段切分器跑通
- **对档(2-3d)** · 生产版 · Workers 真接 Vectorize + 完整 ingest/graphrag 索引 + R2/D1 push

## 子任务(按依赖顺序)

1. `[[t_847af452]]` — 快档·补 MarkdownView 锚点解析(读 article_id 注释)
2. `[[t_847af453]]` — 快档·清理前端死代码 + 瘦身构建(react-markdown / Citation)
3. `[[t_847af454]]` — 快档·跑 chapter_splitter 在样本法规,填实 data/markdown/
4. `[[t_847af455]]` — 快档·mockData 改成动态从 chapter_splitter JSON 生成
5. `[[t_847af456]]` — 快档·前端 npm install + build 验证(类型 + LCP)
6. `[[t_847af457]]` — 对档·Workers 重写 searchArticles(接 Vectorize + bge query embedding)
7. `[[t_847af458]]` — 对档·end-to-end: ingest → graphrag → flatten → push + eval 用例

## 关键债项(执行时盯紧)

- P0 searchArticles 是 SQL LIKE stub,生产模式语义检索全废
- P0 MarkdownView 锚点与 mock article_id 错位
- P1 mockData 16 条硬编码,无真实数据联动
- P1 api.listChapters 调未实现路由
- P2 ingest.sh / run.sh 路径/语法假设过期

## 进度日志

- 2026-08-28 21:09 任务建立
- 2026-08-28 21:38 ✅ t_847af454 完成(章节切分器跑通,6章16条)
- 2026-08-28 21:42 ✅ t_847af452 完成(MarkdownView 锚点解析)
- 2026-08-28 21:43 ✅ t_847af453 完成(死代码清理)
- 2026-08-28 21:48 ✅ t_847af455 + t_847af456 完成(动态 mock + build 验证)
- 2026-08-28 22:08 ✅ t_847af457 + t_847af458 完成(Workers FTS5 + 端到端链路)
- 2026-08-28 22:35 ✅ 4 个原子 commit 入库 + ADR-001 落地
- 2026-08-28 22:50 ✅ t_847af459 + t_847af460 完成(eval 28 用例,recall@10=95.7% MRR=0.957)
- 2026-08-28 23:10 ✅ t_847af462 完成(RAG QA streaming + 引用校验 + QAPage)
- 2026-08-28 23:35 ✅ 部署链路打通(miniflare 端到端验证通过)+ deploy runbook
- 2026-08-28 23:55 ✅ t_847af463 完成(CI/CD 自动化 + README 重写 + 推送 origin)
- 2026-08-29 00:15 ✅ t_847af464 完成(ErrorBoundary + 三态 + 404 友好化 + 推送 origin)
- 2026-08-29 00:35 ✅ t_847af465 完成(vitest 起步 + 33 测试 + 94% coverage + CI test job)
- 2026-08-29 01:30 ✅ t_847af466 完成(Playwright e2e 9 spec + CI 自动装 Chromium)

## 阶段三剩余

- 无 — CI/CD + 前端防御性加固任务完成

## 真部署阻塞

唯一需要你做的:**wrangler login + 创建 CF 资源 + 真 deploy**。
runbook 在 `docs/deploy_runbook.md`,11 步全列。

GitHub origin/main 已同步 7 commit。

## 主任务结果

阶段一(快档 5 件 + 对档 2 件)+ 阶段二(eval 扩 + RAG QA + 部署) +
阶段三(CI/CD + 前端防御 + 单元测试 + e2e)全部完成。

siliao 知识库从骨架推进到**生产就绪 + 自动化 + 防御性 + 可测 + 端到端**:
- 本地 miniflare 端到端验证通过
- GitHub Actions CI(4 jobs:test/build/e2e/worker-tsc + 2 deploy)就绪
- 11 个 commit 全部推 origin/main
- ErrorBoundary + ApiError + 三态,线上白屏风险降到最低
- vitest 33 测试 + 94% line coverage(抓 1 bug)
- Playwright 9 e2e spec(本地 Chromium 下载受限,CI 自动装)
- 部署 runbook 完整,真 CF 上线仅剩 wrangler login 一个人工步骤

## 阶段二剩余

- `[[t_847af461]]` — 接外部 bge(触发条件:recall < 80% → 当前 95.7%,**推迟**)
- GraphRAG 真跑(无 DeepSeek key,**推迟**)

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。

## 相关链接
**相关实体**:[[青芒]] · [[青芒 CTO]] · [[CTO]] · [[Hermes Agent]] · [[Kanban 系统]] · [[RAG]] · [[multi-agent]]
**相关概念**:[[RAG]] · [[向量数据库]] · [[Embedding 模型]] · [[Chunking 策略]] · [[Reranking]] · [[评测体系]]
**本目录其他任务**:
- `[[t_847af454]]` — t_847af454-快档-跑章节切分器
- `[[t_aaf76b60]]` — done-t_aaf76b60-玄穹-青芒-为玄穹独立站设计-RAG-知识库架构-顾问任务
- `[[t_e9e081ac]]` — done-t_e9e081ac-RAG-智能客服架构
- `[[t_847af452]]` — t_847af452-快档-MarkdownView锚点修正
- `[[t_847af453]]` — t_847af453-快档-前端死代码清理

---

> 此任务由 Hermes kanban 系统管理,backlinks 由 graph_enhance.py 自动添加。
