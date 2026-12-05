---
title: Phoenix 产品 Launch Plan v1
owner: xuanqiong (CEO 编排者 / synthesizer)
status: v1 草案 · 待 CEO 拍板 5 个阻塞项
date: 2026-08-28
task_id: t_a5673598
swarm_root: t_696a4510
inputs:
  - phoenix-seo.md (xuanqiong · SEO/GEO)
  - phoenix-rag.md (qingmang · RAG 智能客服)
  - phoenix-backend.md (nongfengyuan · SaaS 后端)
  - phoenix-miniprogram.md (nongshi · 小程序)
  - phoenix-verification.md (qingmang · verifier)
---

# Phoenix 产品 Launch Plan v1

> **本文档定位**:Swarm 4 worker + 1 verifier 交付物的最终整合。下游 = 玄穹 CEO 拍板 → 4 个 worker 进入执行。
>
> **关键事实**:**launch 下周硬约束不变**;**预算红线原文被截断,4 个 worker 给出 4 个不同口径假设**,CEO 必须先拍板预算数字,否则一切成本估算均为参考。
>
> **整合期真相**:本 Launch Plan 综合 4 子方案 + verifier 交叉评审 → 收敛成 1 个可执行序列。架构一致性风险 **8/10** 是最大风险,3 个 P0 阻塞必须在 launch D-1 之前解决。

---

## 0. Executive Summary(CEO 一页纸)

| 项 | 值 |
|---|---|
| 产品 | 玄穹 Phoenix SaaS(代号命名,业务域需 CEO 确认) |
| Launch 时间窗 | D0 = 下周(2026-09-04 前后);MVP GA 实际 = D11-D13(小程序审核 +1-3 天) |
| 核心战场 | 产品页(独立站)+ 微信小程序(扫码登录)+ RAG 智能客服 |
| 4 模块月度运营成本(快档) | **≈ ¥2,650/月**(SEO <¥1,500 + RAG ~¥350 + 后端 ~¥800 + 小程序 ~¥0) |
| 8 周稳态成本(含 RAG 对档) | **≈ ¥3,120/月** |
| 2 周冲刺现实性 | **5/10**(70% 概率 MVP 主流程准时可用,30% 延期 2-3 天) |
| 整体风险 | **6.5/10(中高)**;最大风险 = 架构一致性(8/10) |
| SEO 首月 UV 目标 | 10k 是激进;3-5k 是合理落地;真正 KPI = W12 = 30k |
| 必须 CEO 拍板 | **5 件**(详见 §4) |

**最坏情况**:**3 个 P0 阻塞(访客匿名调 RAG / RAG 语料源 / 扫码登录语义)若不解决,launch 后会出现"客服 widget 调不通 / 没文档可问 / 扫码登录不符合预期"中至少 1 个,直接打击转化漏斗。**

---

## 1. 4 子方案摘要

### 1.1 SEO/GEO 增长方案(xuanqiong)

| 项 | 值 |
|---|---|
| 文件 | `phoenix-seo.md` |
| 一句话 | 内容 + GEO 引用 + WebMCP 三轮驱动,首月 UV 10k 激进 / 3-5k 合理 |
| 月度成本 | **< ¥1,500**(假设总预算 < ¥5,000) |
| 上线时序 | launch 后启动 W1-W4(W0 与后端 launch 错位,推迟 1 周) |
| 关键产出 | llms.txt + /mcp-actions.json + 20 篇内容 + Looker Studio 看板 |
| 核心假设(未对齐) | 产品定位 = B2B AI 智能体 / 工作流自动化;域名 = `phoenix.xuanqiong.com` |
| 主要风险 | 首月 UV 不达预期(SEO 是按月复利);WebMCP 接口未在后端预留 |

### 1.2 RAG 智能客服(qingmang)

| 项 | 值 |
|---|---|
| 文件 | `phoenix-rag.md` |
| 一句话 | 产品页内嵌对话式客服,基于产品文档问答,带兜底降级 |
| 月度成本 | **快档 $48 ≈ ¥350**;对档 $112 ≈ ¥820(8 周后) |
| 上线时序 | **快档 launch 后 D5(launch + 5 天)才能上线**,不是 launch 当天 |
| 关键产出 | 30 条金牌评测集 + Qdrant 索引 + 兜底 3 按钮 |
| 核心假设 | 50 篇产品文档;P95 < 1.5s;500 Q&A/天 |
| 主要风险 | 访客匿名调 `/v1/rag/query` 与后端 API Key 鉴权冲突(§1.1 冲突) |

### 1.3 SaaS 后端(nongfengyuan)

| 项 | 值 |
|---|---|
| 文件 | `phoenix-backend.md` |
| 一句话 | Node.js + Fastify 单体 + 单 VPS,99.5% SLA,基础监控 |
| 月度成本 | **~¥800**(单 ECS 4C8G ¥600 + 域名/SSL/CDN ¥200) |
| 上线时序 | 2 周冲刺 D10 GO LIVE(后端自身) |
| 关键产出 | ADR-001~008 + API 清单 v1 + 监控告警 + 2 周冲刺计划 |
| 核心约束 | 多租户 `tenant_id` 强制索引 + 应用层 `withTenant(ctx)` 包装 + CI 卡点 |
| 主要风险 | 单 VPS 单点;P95 SLO 95% 而非 99%(MVP 阶段妥协) |

### 1.4 微信小程序(nongshi)

| 项 | 值 |
|---|---|
| 文件 | `phoenix-miniprogram.md` |
| 一句话 | 3 个核心页(首页/产品/我的)+ 扫码登录 + RAG 客服会话(分包) |
| 月度成本 | **~¥0**(微信侧零成本) |
| 上线时序 | D10 提交审核 → D11-D13 实际 GA(微信审核 1-3 天) |
| 关键产出 | 3 页面 + 扫码登录时序图 + 11 项技术债 |
| 核心约束 | 所有请求走 JWT;前端不做租户遍历;RAG 走小程序→后端→RAG worker 链路 |
| 主要风险 | 扫码登录语义未对齐(方案 A vs B 见 §3.6);首次审核可能被驳回 |

---

## 2. Verifier 找出的冲突 & 风险

### 2.1 🔴 P0 阻塞(launch 前必须解决)

#### P0-1:产品页 RAG 客服的"访客匿名访问"未在 API 清单中支持

| 维度 | 内容 |
|---|---|
| 现象 | RAG 假设"用户 = 访客为主,身份未登录";后端 `/v1/rag/query` 鉴权 = API Key(服务端),只供服务端转发 |
| 影响 | launch 当天 RAG 客服 widget 调不通 |
| 修复路径 | **A(推荐)**:后端加 `/v1/rag/query` 双鉴权(JWT 走登录用户 + 短期 visitor token 走未登录访客,24h 过期,无 tenant) |
| | B:RAG widget 先调 `/v1/auth/visitor-token` 拿临时 JWT(tenant_id=null),再调 RAG |
| | C:RAG 整个下沉到产品页独立 widget,不走后端 API 网关(违反协作假设,不推荐) |
| 截止 | D3 之前定案(后端 D2 schema 必须预留 visitor_token 表) |

#### P0-2:RAG 客服语料源缺失

| 维度 | 内容 |
|---|---|
| 现象 | RAG 假设"产品文档 ≤ 50 篇";后端 Product schema 只有 `description` 字段,无 `doc_body/faq/error_code` |
| 影响 | RAG 检索时找不到产品功能/FAQ/错误码类问题答案 |
| 修复路径 | **MVP 选 C(推荐)**:RAG 索引 = SEO 20 篇 + 后端 Product.description 字段;问题引导到"联系销售" |
| | 对档(8 周后)选 A:加 `product_docs` 表 + `/v1/products/:id/docs` 接口 |
| 截止 | MVP 不阻塞(D0 之前 RAG worker 知道索引源即可);对档 8 周后 |

#### P0-3:扫码登录"语义"未对齐产品/业务

| 维度 | 内容 |
|---|---|
| 现象 | 任务原文 = "扫码登录";后端 ADR + 小程序都默认"方案 A(网站应用扫码)";但 §2.3 时序图与 §1.1 注释自相矛盾 |
| 影响 | 如果实际是方案 B(小程序内 `wx.login`),3 个核心页面 + 登录流程需全部重写 |
| 修复路径 | **D1 开工前 CEO 必须明确**:方案 A(网站应用扫码,PC 网页 + 小程序码)/ 方案 B(小程序内 `wx.login`,一键登录) |
| 截止 | D1 之前 |

### 2.2 🟠 P1 阻塞(可 MVP 妥协,但需记账)

#### P1-1:WebMCP 注册/试用/预约 demo 接口未在后端 API 清单

| 维度 | 内容 |
|---|---|
| 现象 | SEO `/mcp-actions.json` 声明 3 个 action 指向 `/signup /trial /demo`,后端无对应端点 |
| 影响 | WebMCP 任务完成率偏低(< 50%),与 SEO §8.2 W2 = 30% KPI 一致 |
| 修复路径 | **MVP**:WebMCP 指向静态落地页 HTML 表单,AI 智能体填表;**对档(8 周后)**:后端加 `/v1/auth/visitor-register /v1/trial /v1/demo` |
| 截止 | MVP 不阻塞;对档 8 周后 |

#### P1-2:扫码登录 scan 二次调用语义冲突

| 维度 | 内容 |
|---|---|
| 现象 | 小程序时序图 scan 调用两次(scanned → confirmed);后端设计 3 端点状态机 |
| 修复路径 | **小程序 D2 改时序图**(后端 ADR 是先发契约,小程序 follow) |
| 截止 | D3 之前(记 TD-MP-012) |

#### P1-3:`/v1/me` vs `/v1/auth/me` 字段重复

| 维度 | 内容 |
|---|---|
| 现象 | 后端两个端点都列了,小程序同时引用;D5 编码会埋雷 |
| 修复路径 | 后端 D4 收口:`/v1/auth/me` = token 解码 user;`/v1/me` = user + tenant + role |
| 截止 | D4 之前(记 TD-BE-001) |

### 2.3 🟡 P2(本版不解决,记账)

- **P2-1**:产品定位(B2B AI 智能体 vs 其他赛道)未与产品/业务对齐 → SEO 全部假设需重做时,改 §1.1 主题集群。
- **P2-2**:P95 SLO 95% 而非 99%(MVP 妥协)→ 月活 > 1k 后观察噪音率。
- **P2-3**:RAG 数据留存策略未确认(GDPR)→ launch 后 30 天内补。

### 2.4 🟢 整体风险评分(verifier)

| 维度 | 评分 | 说明 |
|---|---|---|
| 预算超支 | 3/10 | 快档 ¥2,650/月,即使最严红线(¥3,600)也守得住,余量 ~¥1,000 |
| **架构一致性** | **8/10** | 3 个 P0 阻塞未解决前,launch 后必然出 1 个以上问题 |
| 2 周冲刺排期 | 6/10 | 单后端瓶颈 + 小程序审核 1-3 天 + SEO W0 错位 |
| 多租户数据隔离 | 2/10 | 后端 schema + 应用层 + CI 卡点正确,前端守底线 |
| 稳定性 | 4/10 | 99.5% SLO + 单 VPS + 无 APM(TD-004);MVP 够用 |
| WebMCP / GEO | 7/10 | 接口缺失 + GEO 指标 4 周内不可量化 |
| SEO 首月 10k UV | 8/10 | 文档自承"激进,3-5k 是合理落地";W0 推迟 1 周让目标更难 |
| 合规 / 法务 | 6/10 | 价格/合同拒答未过法务;数据留存未确认;ICP 备案未确认 |
| **综合** | **6.5/10** | **中高风险;但所有阻塞均可修复,关键是 D-1 之前的执行力** |

---

## 3. 12 周完整时间表(MVP launch + 稳态运营)

### 3.1 关键里程碑一览

```
W0  ←────────────────────── MVP launch 周 ──────────────────────→ W4  ←── 稳态运营 ──→ W12
│                                                                   │
D-7 ~ D0: 4 模块并行冲刺                                          GA + 4 周迭代           30k UV 目标
D11-D13: 实际 GA(小程序审核后)
```

### 3.2 Week-by-Week 详情

#### **W0:MVP 冲刺周(D-7 ~ D13)**

| 日 | 后端(nongfengyuan) | 小程序(nongshi) | RAG 客服(qingmang) | SEO/GEO(xuanqiong) | CEO |
|---|---|---|---|---|---|
| **D-3** | Swagger v1 发布 | 启动 D1 前扫码语义确认 | 启动 RAG worker | 准备 W0 内容清单 | **🔴 P0-3 拍板扫码登录语义(A/B)** |
| **D-2** | — | 项目脚手架 + 设计 token | — | 准备技术 SEO 基线 checklist | — |
| **D-1** | 仓库 + CI + Docker | utils/request.js + JWT 封装 | RAG 文档清洗 + chunking 脚本 | **🔴 P0-1 拍板访客匿名调 RAG 方案(A/B/C)** | **🔴 拍板 5 阻塞项见 §4** |
| **D1** | Postgres schema + 迁移 | `pages/auth/login` 完整 | 30 条金牌评测集标注 | — | — |
| **D2** | Auth 模块(JWT + wx-qrcode) | — | Embedding + Qdrant 索引 | 准备产品页 3 篇 SEO 文 | — |
| **D3** | Product CRUD + 多租户中间件 | 首页 + 产品列表 + 详情 | — | 提交 sitemap + 百度站长 | — |
| **D4** | 监控栈(Pro/Grafana/AM) | `pages/mine` + 全局拦截 | — | 发布 llms.txt + mcp-actions.json | — |
| **D5** | RAG proxy `/v1/rag/query` | RAG 会话页(分包) | **🟠 RAG 快档上线(launch + 5 天)** | 发布产品介绍文 #1 | — |
| **D6** | + 小程序联调 | + RAG worker 联调 | — | 发布快速开始文 #2 + 定价页 #3 | — |
| **D7** | 压测 wrk 1000 RPS + 调优 | 联调 + 性能压测 | — | 发布对比评测 #4 #5 #6 #7 | — |
| **D8** | 预发演练 + 备份恢复演练 | 兼容性测试(iOS/Android) | — | 发布 #8 #9 #10 #11 | — |
| **D9** | oncall 排班 | 隐私协议 + 类目资质 | — | 发布 #12 #13 #14 #15 #16 | — |
| **D10** | 生产部署 + **后端 GO LIVE** | 提交审核 | — | 发布 #17 #18 #19 #20 | — |
| **D11-D13** | — | **小程序实际 GA** | — | — | — |
| **D14(D+0)+1 周** | SRE oncall | 兼容性矩阵完成 | 启动 BM25 hybrid 还债 | 启动 W1 关键词排名监控 | — |

> **说明**:SEO W0 推迟到后端 D10 launch 后启动;RAG 快档在 launch 后 D5(D15)上线,launch 当天 RAG widget 仅显示"3 个固定 FAQ + 联系销售按钮"(降级)。

#### **W1-W4:稳态运营 + 迭代(launch 后)**

| 周 | 后端 | 小程序 | RAG 客服 | SEO/GEO |
|---|---|---|---|---|
| **W1** | 监控调优 + 错误率分析 | 首批用户反馈修复 | 收集用户真实 query,扩展金牌集到 100 条 | W1:加 FAQ Schema + WebMCP 表单标记;UV 目标 200 |
| **W2** | TD-004 APM 评估 | TD-MP-001 WS/SSE 升级评估 | 启动 BM25 hybrid P0 还债 | W2:百度站长 + WebMCP 模拟智能体测试;UV 目标 800 |
| **W3** | TD-006 蓝绿/灰度发布评估 | TD-MP-003 流式输出 RAG | 接 Together BGE-M3 fallback | W3:外链建设 + GEO 引用检测;UV 目标 2,000 |
| **W4** | TD-007 跨可用区备份 | TD-MP-005 JWT 过期对齐 | 接 BGE-reranker + Langfuse 完整 trace | W4:内容优化 + WebMCP 第 2 轮;UV 目标 5,000(累计 8k) |

#### **W5-W8:对档升级 + 扩量**

| 周 | 后端 | 小程序 | RAG 客服 | SEO/GEO |
|---|---|---|---|---|
| **W5** | 阿里云 ACK 迁移评估 | 包体优化 + 首屏 < 1s | 对档准备:父子切分 + 多供应商 | UV 目标累计 12k |
| **W6** | 多可用区部署 + DR 演练 | TD-MP-010 切换租户功能 | 对档主体执行 W1 | 长尾内容补 5-8 篇 |
| **W7** | APM 接入(Langfuse/SkyWalking) | 微信开放平台灰度 | 对档主体执行 W2 | AI 引擎引用监控 |
| **W8** | 灰度发布体系上线 | 全量发布 | **RAG 对档正式切流** | UV 目标累计 25k |

#### **W9-W12:规模化 + 复盘**

| 周 | 关键动作 | 目标 |
|---|---|---|
| **W9** | 后端 ACK 切流完成;Chaos Engineering 启动 | 稳定性 + SLA 99.9% 评估 |
| **W10** | 复盘首月 UV / RAG 引用次数 / 转化漏斗 | 数据驱动下一季度 |
| **W11** | 内容补 10 篇(对比评测 + 案例研究) | 累计 UV 28k |
| **W12** | **SEO W12 KPI = 30k UV 评估** | 若 < 30k 触发内容策略升级 |

---

## 4. ✅ 5 个 P0 决策已拍板(2026-09-05)

> **状态**:**全部拍 A**。详细决策卡见 [`decision-memo-v1.1-2026-09-05.md`](decision-memo-v1.1-2026-09-05.md)。下表为决策摘要。

| # | 决策项 | 拍板 | 关键数字 / 形态 | 责任人 | 落地动作 |
|---|---|---|---|---|---|
| **D1** | 预算红线 | **A** | < $500/月 ≈ **¥3,600/月** | CEO | §5 月度成本表按 ¥3,600 红线校准 |
| **D2** | 产品定位 | **A** | **B2B AI 智能体 / 工作流自动化**(类 n8n/Zapier 国内对标) | SEO | phoenix-seo.md §5 关键词主题集群直接执行 |
| **D3** | 扫码登录语义 | **A** | **网站应用扫码**(PC 网页 + 微信扫 + 回调) | 后端 + 小程序 | 后端 ADR-003 + 小程序 D2 `pages/auth/scan-success` |
| **D4** | RAG 访客匿名鉴权 | **A** | **双鉴权**:JWT(登录)+ visitor token(未登录,24h,tenant_id=null) | 后端 | 后端 D2 schema 加 `visitor_tokens` 表;D6 实现中间件链 |
| **D5** | RAG launch 当天兜底 | **A** | **3 FAQ 静态页 + 联系销售按钮**;RAG 完整功能 launch + D5 | 产品页 + RAG | D2 预留 widget 占位 div;D5 前端切流 |

**D1 = 2026-09-07(周一)**:4 worker 在此日开工;D0 launch 实际日期顺延 3 天至 **2026-09-07**。

**未拍板的 P1/P2 项**(TD-VRF 跨 worker 债项):详见 §6.1。

---

## 5. 月度运营成本汇总表

> **红线(2026-09-05 CEO 拍板 D1)**:**< $500/月 ≈ ¥3,600/月**(详见 decision-memo-v1.1-2026-09-05.md D1)。本节所有成本估算均在红线内。

### 5.1 Launch 当月(快档)

| 模块 | 月度成本(¥) | 占比 | 来源 |
|---|---|---|---|
| SEO/GEO | < 1,500 | 56.6% | phoenix-seo.md §0(假设无付费工具) |
| RAG 客服(快档) | ~350($48) | 13.2% | phoenix-rag.md §2.1 |
| SaaS 后端 | ~800 | 30.2% | phoenix-backend.md §10.1(ECS 4C8G ¥600 + 域名/SSL/CDN ¥200) |
| 小程序 | ~0 | 0% | phoenix-miniprogram.md §9.1 |
| **合计** | **~2,650** | 100% | 加和 |
| **红线** | **< 3,600** | — | **余量 ~¥1,000/月** |

### 5.2 8 周稳态(含 RAG 对档)

| 模块 | 月度成本(¥) |
|---|---|
| SEO/GEO | < 1,500 |
| RAG 客服(对档) | ~820($112) |
| SaaS 后端 | ~800 |
| 小程序 | ~0 |
| **合计** | **~3,120** |

### 5.3 vs 各种红线假设对照

| 红线口径 | 来源 | 守住? |
|---|---|---|
| < ¥5,000/月 | phoenix-seo.md 假设 | ✅ ¥2,650 < ¥5,000 |
| < ¥10,000/月 | phoenix-backend.md / phoenix-miniprogram.md 假设 | ✅ ¥2,650 < ¥10,000 |
| **< $500/月 ≈ ¥3,600** | **CEO 拍板(D1)** | ✅ ¥2,650 < ¥3,600,**余量 ~¥1,000** |
| < ¥1,000/月(原文字面) | swarm root 假设 | ❌ ¥2,650 > ¥1,000 |

### 5.4 隐性成本(verifier 提醒)

| 项 | 金额 | 说明 |
|---|---|---|
| ECS 8C16G 升级(若需) | +¥400/月 | 4C8G 同机跑快档 + RAG + 监控可能资源争抢 |
| Langfuse 独立部署 | +¥400/月 | 后端 VPS 同机部署会争资源 |
| 小程序 ICP + 加急 | +¥500(一次性) | 审核未通过兜底 |
| 微信类目资质 | ¥0 | 玄穹公司企业主体已有 |

---

## 6. 技术债总账(跨 worker 汇总)

**4 worker 自报**:13(RAG) + 11(后端) + 10(小程序) + 0(SEO) = **34 条**
**verifier 补充**:**6 条跨 worker 债项**
**合计**:**40 条**(本 Launch Plan 不展开,详见各 worker 文档)

### 6.1 P0 级跨 worker 债项(必须 launch 前还)

| ID | 描述 | 触发器 | 还债动作 | 责任人 |
|---|---|---|---|---|
| **TD-VRF-001** | 3 个 P0 阻塞未解(P0-1/2/3) | launch D-1 之前 | synthesizer + CEO 拍板 | CEO |
| **TD-VRF-002** | 预算数字未拍板 | launch D-3 之前 | CEO 拍板 | CEO |
| **TD-VRF-003** | 后端 D10 launch 与 SEO W0 错位 | D9 launch 前 | SEO W0 改为"launch 后 W1 启动",W1-W4 顺延 | SEO worker |
| **TD-VRF-006** | RAG 快档实际工期与 launch 错位 | D5(launch + 5 天) | launch 当天只上 3 FAQ + 联系销售按钮 | RAG worker |
| **TD-MP-005** | JWT 过期时间假定 7 天 | D2 与后端对齐 | 后端 D2 Swagger 发布时确认 | 小程序 worker |
| **TD-MP-007** | 小程序码生成责任方(前端 vs 后端) | D3 实现前确认 | D1 之前对齐 | 小程序 worker |

### 6.2 P1 级跨 worker 债项(MVP 妥协,记触发器)

| ID | 描述 | 触发器 | 还债动作 |
|---|---|---|---|
| **TD-VRF-004** | 扫码登录 scan 二次调用语义 | D3 之前 | 小程序改时序图 |
| **TD-VRF-005** | `/v1/me` vs `/v1/auth/me` 字段统一 | D4 之前 | 后端 D4 收口 |
| **TD-BE-001** | `/v1/me` 与 `/v1/auth/me` 字段定义重复 | D4 之前 | 同上 |
| **TD-MP-012** | scan 二次调用时序图 | D3 之前 | 小程序改时序图 |

### 6.3 P2/P3 级(MVP 不解决,记入稳态迭代)

详见各 worker 文档。

---

## 7. Launch Day Checklist(必须全绿)

### 7.1 后端(nongfengyuan)

- [ ] `GET /healthz` 200
- [ ] `GET /readyz` 200
- [ ] Prometheus targets 全部 `up`
- [ ] Alertmanager 测试告警触达企业微信
- [ ] 备份恢复演练通过(7 天内某一天)
- [ ] TLS 证书有效期 > 30 天
- [ ] 数据库迁移 dry-run 无报错
- [ ] oncall 手机 24h 待命
- [ ] **RAG proxy `/v1/rag/query` 双鉴权(A 方案)上线**

### 7.2 小程序(nongshi)

- [ ] `app.json` 类目已选"工具"且功能描述与实际一致
- [ ] 隐私协议覆盖 wx.login / wx.getUserProfile / 图片加载 CDN
- [ ] 首屏 < 1.5s(真机测)
- [ ] 包体积 < 2MB(主包 + 所有分包)
- [ ] 401 拦截 → 跳登录 → 登录成功 → 自动回到原页面
- [ ] RAG 客服可发送/接收
- [ ] 真机测 iOS SE / iPhone 14 / 小米 / 华为至少各 1
- [ ] 错误埋点上报 ≥ 99%

### 7.3 RAG 客服(qingmang)

- [ ] **launch 当天**:3 个固定 FAQ + 联系销售按钮静态页上线
- [ ] **launch + D5**:RAG 快档完整功能上线(30 条金牌集 + Qdrant + 兜底)
- [ ] **launch + W1**:启动 BM25 hybrid 还债
- [ ] **launch + W2**:对档准备启动

### 7.4 SEO/GEO(xuanqiong)

- [ ] launch 后启动 W1(推迟 1 周)
- [ ] llms.txt + /mcp-actions.json 发布
- [ ] Search Console + Bing Webmaster + 百度站长 三站验证
- [ ] 3 篇产品页 SEO 文已发(产品介绍/快速开始/定价)

### 7.5 跨 worker 集成测试(D14 launch + 1 周内必跑)

| # | 路径 | 失败 = 立即回滚 + 修 |
|---|---|---|
| 1 | 访客访产品页 → 点客服 widget → 问"它能不能 X" → 收到引文答案 | 回滚 |
| 2 | 访客扫码登录 PC 网页 → 进入小程序 → 看到登录态 | 回滚 |
| 3 | SEO 长文 → 跳产品页 → RAG 回答 → 点"联系销售" | 回滚 |
| 4 | 小程序首页 → 产品详情 → RAG 客服传 product_id | 回滚 |
| 5 | 我的页扫码退出 → 重新扫码登录 | 回滚 |

---

## 8. 4 个免责声明(必须写入 Launch Plan)

1. **预算红线原文截断**:4 个 worker 均基于假设,CEO 未拍板前所有数字仅为估算。
2. **RAG 客服 launch 不与产品页同步**:RAG 工期实际是 launch 后 D5(launch + 5 天),不是 launch 当天;**首版客服只上"3 个固定 FAQ + 联系销售"**。
3. **小程序审核窗口 1-3 天**:**实际 GA 时间 = D10 提交 + 1-3 天审核 = D11-D13**。
4. **SEO 首月 10k UV 是激进目标**:SEO 文档自承 3-5k 是合理落地;**真正 KPI 是 W12 = 30k UV**。

---

## 9. 决策交付物(Decision Memo)

### 9.1 Trigger(触发)

玄穹 Phoenix SaaS 下周 launch,4 worker + 1 verifier 完成交付,synthesizer 整合成可执行 Launch Plan v1,等 CEO 拍板 5 个阻塞项后进入 D1 执行。

### 9.2 选项对比

| 选项 | 描述 | 风险 | 成本 | 时间 |
|---|---|---|---|---|
| **A(推荐)**:接受 4 worker 假设 + CEO 拍板 5 阻塞项 + 按本 Launch Plan 12 周表执行 | 综合最优 | 中高(6.5/10) | ¥2,650/月(快档) | 12 周见 W12 = 30k UV |
| B:全部选对档方案(预算上调到 ¥10,000/月) | 一步到位 | 低 | ¥3,500/月 | 12 周见 W12 = 30k UV |
| C:推迟 launch 4 周,全部做对档 | 时间换质量 | 中 | ¥4,000/月 | 12 周见 W12 = 30k UV |

### 9.3 决定(待 CEO)

**synthesizer 建议 = 选项 A**:接受快档(满足下周 launch 硬约束)+ 对档(8 周后升级)。**关键前提**:CEO 必须 D-1 之前拍板 §4 的 5 件事。

### 9.4 暂缓项

- 后端 ACK 迁移 / 多可用区 → W5 评估,W6-W8 执行
- RAG 对档切流 → W8 正式切流
- WebMCP 对档后端 API → 8 周后补
- 小程序切换租户 / WS 登录 → W3 评估

### 9.5 资源来源

- 1 后端(nongfengyuan)+ 1 前端(nongshi)+ 1 SRE/CTO(兼)+ 2 内容创作者 = **峰值 5 人**
- 预算假设 < $500/月 ≈ ¥3,600/月(待 CEO 拍板)
- 外部依赖:阿里云 ECS + Qdrant Cloud + OpenAI / Together API + 阿里云 CDN

### 9.6 止损线

- **MVP launch 准时**:D10 后端 GO LIVE + D11-D13 小程序 GA,**任一延期 > 3 天触发风险升级**
- **月度成本**:> 红线 80% → 触发快档降级(RAG 对档暂停 / Langfuse 改 SaaS / 后端迁共享型 ECS)
- **SLA**:99.5% 月度错误预算 3.6 小时;burn rate 告警触发后 2h 内响应

### 9.7 复盘指标

| 指标 | 目标 | 频率 |
|---|---|---|
| 后端 SLA | 99.5% | 月度 |
| 小程序启动 | < 1.5s | 周度 |
| RAG P95 | < 1.5s(快档)/ < 1.2s(对档) | 周度 |
| RAG 评测集 | recall ≥ 0.85 / faithfulness ≥ 0.88 | 周度 |
| SEO 自然搜索 UV | W4=5k / W8=12k / W12=30k | 周度 |
| GEO 引用次数 | W4=5 / W8=15 / W12=40 | 周度 |
| WebMCP 任务完成率 | W4=80% / W8=90% | 周度 |
| 月度成本 | < 红线 80% | 月度 |

---

## 10. 变更记录

| 日期 | 变更 | 作者 |
|---|---|---|
| 2026-08-28 | 初版 v1 整合 4 worker + verifier | xuanqiong (synthesizer) |
| 2026-09-05 | **v1.1**:CEO 拍板 5 个 P0 全部选 A;D0 顺延至 2026-09-07(原 2026-09-04);生成 [decision-memo-v1.1-2026-09-05.md](decision-memo-v1.1-2026-09-05.md);§4 / §5 红线标注 | xuanqiong (CEO) |

---

## 附录 A:交付物清单(整合自 4 worker)

- [ ] `D:/Program Files/obsidian/db/obsidian/xuanqiong/launches/phoenix-launch-plan.md`(本文)
- [ ] `https://phoenix.xuanqiong.com/llms.txt`(SEO W1 发布)
- [ ] `https://phoenix.xuanqiong.com/mcp-actions.json`(SEO W1 发布)
- [ ] `https://phoenix.xuanqiong.com/sitemap.xml`(SEO 自动生成)
- [ ] `https://api.phoenix.example.com/docs`(后端 Swagger,D2 发布)
- [ ] `https://api.phoenix.example.com/v1/rag/query`(后端 D6,带双鉴权)
- [ ] 30 条金牌 RAG 评测集(D5 上线)
- [ ] 20 篇 SEO 内容(W1-W4)
- [ ] Looker Studio 看板(W2)
- [ ] oncall runbook + Alertmanager 配置(D5)

## 附录 B:参考资料

- SEO/GEO:phoenix-seo.md
- RAG 客服:phoenix-rag.md(ADR-001 ~ ADR-007)
- 后端:phoenix-backend.md(ADR-001 ~ ADR-008)
- 小程序:phoenix-miniprogram.md
- Verifier 报告:phoenix-verification.md

---

*Owner: xuanqiong (CEO 编排者 / synthesizer)*
*Status: v1 草案,等待 CEO 拍板 5 阻塞项*
*下游:CEO 拍板 → 4 worker 进入 D1 执行 → 12 周 W12 = 30k UV*
*Synthesizer task: t_a5673598*
*Swarm root: t_696a4510*

---

## 反向链接

- 公司主页:[[玄穹]]
- 公司索引:`xuanqiong/index.md`
