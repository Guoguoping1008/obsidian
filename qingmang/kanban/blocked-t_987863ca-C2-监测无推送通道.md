---
type: kanban-task
kanban_id: t_987863ca
status: blocked
assignee: qingmang
created: 2026-12-06 15:52 by user
completed: 
tags: ['kanban', 'qingmang', 'blocked']
synced_at: 2026-12-06T17:06:29
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_987863ca
parents: "t_7ebe804f"
---

# C2 监测无推送通道

**任务 ID**: `t_987863ca`  
**状态**: `blocked`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 15:52 by user  

## 父任务

- `[[t_7ebe804f]]`

## 任务描述

详见 docs/unfinished-features-2026-12-06.md 对应条目（C2）。取证：2026-12-05 生产 API 实测 + 仓库文件 + 本地代码检索。

Latest summary:
C2 已复核定性并出双档方案（ADR-008 + 决策简报，本地提交 b09ffd6，未 push），但开工缺业务三输入：① 通知对象（一个企微群机器人 URL 或已验证邮箱；企微机器人无需 corpid/secret，故原「缺凭据」结论不成立）② 通知范围（建议只推 determinable=true 的 2 条，10 条 unknown 不推）③ 时机（当天内 / 每周汇总）。另需运维新建带 D1 Edit 的 token（现 token 仅 Workers/Pages 权限），且 C2 接线与并发 C6 agent 未提交改动撞同一批文件（composition-root.ts / monitoring.usecase.ts / compliance.repository.impl.ts），需先认领。

Comments (3):
  [2026-12-06 15:53] qingmang: BLOCKED: 需接邮件/Webhook/企业微信，缺凭据
  [2026-12-06 16:14] qingmang: 接手本卡。前序 comment 是「BLOCKED: 需接邮件/Webhook/企业微信，缺凭据」——我先复核这个结论是否成立：查 docs/unfinished-features-2026-12-06.md 的 C2 条目原文、仓库里监测链路的实际实现、以及是否存在任何已配置的推送通道。目标是分清「真缺凭据（外部依赖）」与「代码未实现（我方可做）」。
  [2026-12-06 16:50] qingmang: ## C2 复核结论：前序「缺凭据」定性错误

前序 comment「BLOCKED: 需接邮件/Webhook/企业微信，缺凭据」**不成立**。C2 是**三层缺口**，凭据只是第 ④ 层：

```
① 需求层  生产订阅数 0 —— 「谁需要被通知」从未定义
② 模型层  subscriptions 表无投递目标字段 —— 即使有凭据也没地方发
③ 代码层  投递实现 0 命中, dispatcher(composition-root.ts:169-174) 只 console.log
```

**关键事实**：企业微信群机器人**只需一个 webhook URL，不需要 corpid/secret/access_token**（2026-12-06 核验官方文档：`POST https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=KEY`）。业务方 2 分钟可产出 → **「缺凭据」不构成阻塞**。

### 取证（2026-12-06 本轮实测）

| 项 | 结果 |
|---|---|
| 生产 `GET /api/monitoring/subscriptions` | `{"subscriptions":[],"count":0}` |
| 生产 `GET /api/monitoring/runs?limit=5` | 5 条全 `ok`，最新 `run_20261206081946`（found 10 / bodiesOk 10 / bodiesFail 0） |
| 生产 `GET /api/monitoring/impact?limit=50` | `totalImpacted=2` / `unknownCount=10`；byAsset = substance_catalog 2 / limit_rules 1 / species_scope 2 |
| 生产 `GET /api/monitoring/releases?limit=20` | `count=12`，最新 5 条全 `unchanged`，仅 1083 号 `determinable=true` |
| 投递关键字全域检索（sendEmail/send_email/webhook/企业微信/wecom/qyapi/smtp/notify/notification/feishu/dingtalk，排除 subscription）于 `query/worker/src` + `web/src` | **命中 0** |
| `subscriptions` 表字段 | 无 channel / target / email / URL —— **无投递目标**；但 `last_notified_at` 已存在（注释「防重复推送」）→ 设计预留、实现缺失 |
| `web/src` 引用 monitoring | **0 个文件** → 监测无任何前端页面 |
| 测试基线 | 386 passed / 1 failed（387），失败在 `regulation-ingest.repository.test.ts:373`，属并发 C1 agent 范围 |

### 顺带发现（不属 C2，影响排期）

生产 `/api/monitoring/impact` 响应**只有** `byAsset`/`totalImpacted`/`unknownCount`，**无** `assetCoverage`/`unverifiableAssets` → **生产落后于本地 C6 代码，C6 尚未部署**。

### hotspot

`hotspot: query/worker/src/interfaces/composition-root.ts + application/monitoring/monitoring.usecase.ts + infrastructure/persistence/d1/compliance.repository.impl.ts` — 并发 C6 agent 在这 3 个文件有未提交改动（`git diff --stat` 152 行），而 C2 接线（dispatcher 挂 sender、订阅 API 增 channelId）**正好要改同一批文件**。C2 实施必须等 C6 落地或显式认领，否则合并冲突。

### 交付物（已本地提交 `b09ffd6`，未 push）

- `docs/adr/0008-monitoring-notification-channel.md` —— ADR-008（Proposed）：双档定价（快档 2-3 人日 / 零凭据 vs 对档 8-12 人日 / 需 Email Routing + 企微应用凭据）+ 4 条否决线 + 还债触发器
- `docs/c2-notification-decision-brief.md` + `.html` —— 业务一页决策简报（HTML 已验 1280/375 双视口无横向溢出）

### 为什么本轮不写投递代码

订阅 0 = 需求未定义，先写多通道是给不存在的需求造轮子（与 ADR-004「④ 图谱保持空壳不实现」同一条纪律）。且真正瓶颈不是通道而是**信噪比**：12 条公告仅 2 条算得出影响面（C4 关键词表命中率低）。

### 待业务拍板（缺一不可）

1. **谁需要被通知？** → 一个企微群机器人 URL，或一个已在 Cloudflare Email Routing 验证过的邮箱
2. **通知什么？** → 建议只推 `determinable=true`（现 2 条），10 条 unknown 不推
3. **什么时候要？** → 当天内 / 每周汇总

### 落地前置（非本卡可解）

- **D1 写权限 token 缺失**：现有 `CLOUDFLARE_API_TOKEN` 仅 Workers/Pages 权限，D1 写返 401/403（本轮未实测，依据父任务）→ 需另建带 D1 Edit 的 token
- **push = 生产部署**（`deploy.yml`）→ 必须人工拍板
- **企微限流 20 条/分钟，超限静默丢弃不报错** → 上线必须带批次聚合 + 投递日志，否则无法证明推没推

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
