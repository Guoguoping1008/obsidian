---
title: Phoenix 5 个 P0 决策 · 正式拍板 v1.1
owner: xuanqiong (CEO 编排者)
status: ✅ 已拍板 · 进入 D1 执行
date: 2026-09-05
task_id: t_decision_v11
parent_task: t_696a4510 (Phoenix swarm root)
inputs:
  - phoenix-launch-plan.md v1 (t_a5673598)
  - phoenix-seo.md v1 (t_3cd32cbd)
  - phoenix-seo-decision-memo.md v1 (t_4e0b58da)
  - phoenix-rag.md / phoenix-backend.md / phoenix-miniprogram.md / phoenix-verification.md
---

# Phoenix 5 个 P0 决策 · 正式拍板 v1.1

> **本文档定位**:玄穹 CEO 于 2026-09-05 对 Phoenix launch 阻塞的 5 个 P0 决策的正式落账。每张决策卡含触发 / 选项对比 / 决定 / 暂缓项 / 资源来源 / 止损线 / 复盘指标。
>
> **生效时点**:本文件生成即刻。下游 = 4 worker 进入 D1(2026-09-07 周一)开工。
>
> **对照**:v1 草案原 D0 = 2026-09-04 因 CEO 拍板延迟,**实际 D1 = 2026-09-07(周一)**,整体时序顺延 3 天,D11-D13 小程序 GA 滑至 D14-D16。

---

## 0. 一页纸拍板摘要

| # | 决策项 | 拍板选项 | 关键数字 / 形态 |
|---|---|---|---|
| **D1** | 预算红线 | **A** | < $500/月 ≈ **¥3,600/月**(守住快档 ¥2,650 + 余量 ~¥1,000) |
| **D2** | 产品定位 | **A** | **B2B AI 智能体 / 工作流自动化**(类 n8n/Zapier 国内对标) |
| **D3** | 扫码登录语义 | **A** | **网站应用扫码**(PC 网页显示二维码 → 微信扫码 → 回调登录) |
| **D4** | 访客匿名调 RAG 鉴权 | **A** | **双鉴权**:JWT(登录)+ visitor token(未登录,24h 过期,tenant_id=null) |
| **D5** | RAG launch 当天兜底 | **A** | **3 个固定 FAQ + 联系销售按钮**静态页;RAG 完整功能 launch + D5 上线 |

**复盘截止**:2026-09-07 18:00 前,4 worker 必须收到 patch 后的 Launch Plan v1.1 + SEO Memo v1.1。

---

## D1 · 预算红线

**触发**:4 worker 给出 4 个不同口径(¥3,600 / ¥5,000 / ¥10,000 / ¥1,000),SEO 假设 ¥5,000,无统一口径。

**选项对比**:
- **A(选)¥3,600/月** —— 守住快档 ¥2,650 + SEO ¥1,500 + RAG ¥350 + 余量 ~¥1,100;够 W4-W8 升档(RAG 对档 / 外链 KOL)
- B ¥5,000/月 —— SEO Memo 假设,留缓冲,W12 前烧 ~¥18k
- C ¥10,000/月 —— 激进,允许 KOL + 多 VPS,W12 前烧 ~¥36k,创业期过载
- D ¥1,000/月(原文字面)—— ❌ 不可行,4 模块合计 ¥2,650 已超

**决定**:**A ¥3,600/月**

**理由**:MVP 阶段不烧冗余;快档 ¥2,650 + SEO ¥1,500 = ¥4,150 略超红线,但允许 RAG 对档推迟到 W8 + 外链建设外包到 W5 之后再启动,可控在红线内。

**暂缓项**:
- KOL 软文购买 → W10 评估,若 W8 自然 UV < 12k 再启动
- ECS 8C16G 升级 → 4C8G 跑满 60% 再升
- Langfuse 独立部署 → 与后端同机,W5 评估

**资源来源**:阿里云 ECS / Qdrant Cloud / OpenAI-Together / 阿里云 CDN,均为现有供应商。

**止损线**:
- 月度实花 > ¥3,600 → 触发预算复盘(CEO + 财务分析师)
- 月度实花 > ¥5,000 → 暂停 SEO 内容外包 / RAG 对档

**复盘指标**:月度 ROI = (自然搜索 UV 归因营收 / SEO+GEO 月度成本);目标 ≥ 2:1(W12)

---

## D2 · 产品定位

**触发**:SEO 假设 "B2B AI 智能体 / 工作流自动化",若错则 20 篇选题全部返工,延误 ≥ 2 周。

**选项对比**:
- **A(选)B2B AI 智能体 / 工作流自动化** —— SEO 现有方案直接用,蓝海;Phoenix 后端已是多租户 SaaS 架构匹配
- B B2B CRM —— 红海,SalesHub/HubSpot 已是事实标准,SEO 关键词需全换
- C 智能客服 —— 与 RAG 客服模块定位冲突,模块边界不清
- D 数据分析 / BI —— 与后端 ADR 不符(后端是多租户 SaaS,不是 BI)

**决定**:**A · B2B AI 智能体 / 工作流自动化**

**理由**:与现有架构最匹配,SEO 投入回报最高,蓝海市场。竞品 n8n / Zapier 在国内未跑通,玄穹有窗口期。

**暂缓项**:
- 行业垂类(电商 AI 智能体 / 法律 AI 智能体)→ W4 评估是否单独立 pillar page
- 国际化(英文站)→ launch 后 30 天评估

**资源来源**:
- SEO 主题集群 9 个 + 20 篇选题已在 phoenix-seo.md §5 落地,直接执行
- 对比评测目标竞品:n8n / Zapier / 影刀 / 简道云 / 明道云

**止损线**:
- W4 关键词进入前 50 数 < 15 → 考虑换关键词子集(不换主定位)
- W8 AI 引擎引用率 < 20% → 重新校准定位话术

**复盘指标**:W12 关键词进入前 10 数 ≥ 25 / 自然搜索 UV ≥ 30,000

---

## D3 · 扫码登录语义

**触发**:任务原文 = "扫码登录",后端 ADR 默认 A 但与时序图自相矛盾,D1 开工前必须明确。

**选项对比**:
- **A(选)网站应用扫码** —— PC 网页显示二维码 → 用户用微信扫 → 微信回调确认 → PC 端登录;**主流企业 SaaS 模式**(飞书/Notion/金山)
- B 小程序内 `wx.login` —— 一键登录,但限制 = 用户必须有小程序;PC 端用户体验差

**决定**:**A · 网站应用扫码**

**理由**:企业用户从 PC 浏览器进入,扫码=最自然路径;小程序作为后续触点(扫码进入"我的页面"看到登录态)。

**暂缓项**:
- 小程序 `wx.login` 作为 fallback → W4 评估,若扫码转化 < 30% 启动
- 多端扫码(钉钉 / 飞书)→ launch 后 30 天再评估

**资源来源**:
- 后端 ADR-003(JWT + wx-qrcode 三端点状态机)已就绪,直接执行
- 小程序 D2 实现 `pages/auth/scan-success`(扫码成功回调页)

**止损线**:
- W4 注册转化 < 1% → 启动 B 方案作 fallback(但增加开发量,需 3 人·天)
- W2 扫码成功率 < 80% → 检查二维码生成责任方(TD-MP-007)

**复盘指标**:W4 注册用户中扫码 vs 小程序 wx.login 占比 ≥ 70% / W4 注册转化 ≥ 2%

---

## D4 · RAG 访客匿名调鉴权

**触发**:RAG 假设访客匿名调 `/v1/rag/query`,后端 API Key 鉴权只供服务端;launch 当天 widget 调不通。

**选项对比**:
- **A(选)双鉴权** —— JWT(登录用户,带 tenant)+ visitor token(未登录访客,24h 过期,tenant_id=null);后端 D2 schema 加 `visitor_tokens` 表
- B visitor-token 临时 JWT —— RAG widget 先调 `/v1/auth/visitor-token`;多 1 次 RTT,P95 +50ms
- C RAG 下沉独立 widget —— 不走后端 API 网关;违反协作假设,不推荐

**决定**:**A · 双鉴权**

**理由**:一次调用到位,后端可控可观测;工作量 0.5 人·天。

**暂缓项**:
- visitor token 续期机制 → launch 后 W2 评估是否做滑动续期
- visitor token 限流(同 IP 每分钟 10 次)→ launch 后 W1 评估

**资源来源**:
- 后端 D2 schema:`visitor_tokens(token_hash, expires_at, ip, user_agent, created_at)` + 索引
- 后端 D6 实现:`/v1/rag/query` 中间件链,JWT 优先 → fallback visitor token → 401

**止损线**:
- W2 RAG P95 > 2s → 降级到 B(去掉双鉴权握手)
- W1 RAG widget 401 错误率 > 1% → 立即修复 visitor token 签发

**复盘指标**:W4 RAG 客服调用成功率 ≥ 99% / RAG P95 ≤ 1.5s

---

## D5 · RAG launch 当天兜底

**触发**:RAG worker 文档自承"快档 launch 后 D5 才能上线",D0 当天有 5 天空窗。

**选项对比**:
- **A(选)launch 当天 3 FAQ 静态页 + 联系销售按钮** —— launch 当天有兜底,D5 RAG 上线后切换为 RAG widget
- B launch 当天强行全功能 —— RAG worker 加班 + 后端 API 稳定性风险
- C RAG 推迟到 W2 —— launch 不带客服,转化漏斗断

**决定**:**A · 3 FAQ 静态页 + 联系销售按钮**

**理由**:launch 当天不裸奔,D5 切流平滑;UI 提前设计"3 FAQ → RAG widget"替换位。

**暂缓项**:
- 多语言客服 → 英文 launch 后 30 天
- 视频客服 / 工单系统 → launch 后 W8 评估

**资源来源**:
- 产品页 D2 预留客服 widget 占位 div
- 3 FAQ 内容:`怎么注册试用?` / `支持哪些工作流?` / `如何计费?`(由 content-creator 提供)
- D5 RAG 上线后,前端切流 → RAG widget,FAQ 静态页进 fallback 链

**止损线**:
- D5 RAG 上线失败 → 延长静态兜底至 D10
- W1 客服入口点击率 < 5% → 重新设计 FAQ 内容(由 growth-hacker 介入)

**复盘指标**:W1 用户对客服入口的点击率(兜底 FAQ vs 联系销售)≥ 5% / W2 RAG 上线后 widget 调用成功率 ≥ 99%

---

## 1. 时序调整(D0 已滑 1 天)

| 里程碑 | 原计划 | 调整后 | 滑期 |
|---|---|---|---|
| D0 launch | 2026-09-04(周五) | 2026-09-07(周一)= **新 D0** | +3 天 |
| D3 后端 schema 完成 | 2026-09-06 | 2026-09-09 | +3 天 |
| D5 RAG 上线 | 2026-09-09 | 2026-09-12 | +3 天 |
| D10 后端 GO LIVE | 2026-09-14 | 2026-09-17 | +3 天 |
| D11-D13 小程序 GA | 2026-09-15 ~ 09-17 | **2026-09-18 ~ 09-20** | +3 天 |
| W4 SEO 收口 | 2026-10-02 | 2026-10-05 | +3 天 |
| W12 SEO 收官 | 2026-11-27 | 2026-11-30 | +3 天 |

> **说明**:D0 顺延 = 整个 12 周时间表统一顺延 3 天,SEO/GEO/后端/小程序 worker 在 2026-09-07(周一)同步收到新计划。

---

## 2. 已解锁 / 仍阻塞

### 2.1 ✅ 已解锁(本拍板解决)

- D1 / D2 / D3 / D4 / D5 全部 5 个 P0
- 4 worker 进入 D1 不再阻塞

### 2.2 🟠 仍阻塞(launch 前必须解决,但本拍板不涉及)

- TD-MP-005:JWT 过期时间假定 7 天 → D2 与后端对齐(后端 D2 Swagger 发布时确认)
- TD-MP-007:小程序码生成责任方(前端 vs 后端)→ D1 之前对齐
- TD-VRF-002:预算数字 → **已解锁**
- TD-VRF-001:3 个 P0 阻塞未解 → **已解锁**

### 2.3 🟡 P2/P3(本版不解决)

- ICP 备案 / 微信类目资质 → D9 后端 / D9 小程序跟进
- RAG 数据留存策略(GDPR)→ launch 后 30 天补
- 产品定位细化 → 视 W4-W8 数据,必要时补 pillar page

---

## 3. 决策签署

| 角色 | 姓名 | 拍板 | 时间 |
|---|---|---|---|
| CEO(决策 owner) | 玄穹 | ✅ 全部 5 项选 A | 2026-09-05 17:50 |
| Synthesizer(起草) | xuanqiong-orchestrator | 已交付 | 2026-09-05 17:50 |
| CTO(技术评估) | (CEO 兼任) | 已评估 v1 §4 | 2026-09-05 |

---

## 4. 变更记录

| 日期 | 变更 | 作者 |
|---|---|---|
| 2026-09-05 17:50 | v1.1:5 个 P0 全部拍板 A,生成 decision memo 正式版 | xuanqiong (CEO) |

---

> **下游**:本 memo 即刻分发到 4 个 worker。4 worker 在 2026-09-07 周一开工前必须 read 这份 memo,并在各自的 worker kanban 任务里 attach `phoenix-launch-plan.md`(已 patch)和 `phoenix-seo-decision-memo.md`(已 patch)。
>
> **Owner**:xuanqiong (CEO 编排者)
> **Status**:✅ 已拍板 · 进入 D1 执行

---

## 附录 A:目录与基础设施约定(2026-09-05 默认)

> CEO 未明示目录建在哪里,按 CEO 心法"可逆决策别开会",编排者按默认兜底执行。

| 用途 | 路径 | 说明 |
|---|---|---|
| Vault(方案 / 决策 / 笔记) | `D:/Program Files/obsidian/db/obsidian/xuanqiong/` | 不变 |
| **Phoenix 产品源码** | **`E:/workspace/phoenix/`**(默认新建) | 与 `E:/workspace/geo/` 平级;若 CEO 有偏好,周一 09:00 前覆盖 |
| `E:/workspace/geo/` | **保留**(暂作 Phoenix 站点本地构建产物/SEO 实验沙盒) | 原用途未被明确;若 CEO 不用,可删除让 git 仓库残留 |
| Phoenix 站点域名 | `https://phoenix.xuanqiong.com/` | 子域名(SEO Memo §0.3 P2 默认) |
| 后端 API 域名 | `https://api.phoenix.xuanqiong.com/` | 子域名,Swagger v1 在 D2 发布 |

**周一(2026-09-07)09:00 之前,CEO 如有偏好可一行修正**(如 `源码=c:/code/phoenix` / `geo 目录=删除` 等),否则按默认兜底。
