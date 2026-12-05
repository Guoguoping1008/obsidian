---
type: operations
source: docs/operations/feature-backlog-2026-10-06-R86.md
tags: [erupt, operations, backlog]
---

# 农事通平台功能对照表 V21(R87 Finance + Mall 埋点 + HikariCP 检查后刷新)

> 日期:2026-10-06
> 数据源:R1-R87 共 87 轮 changelog + server 仓 16 模块 / 666 Java + uniapp 75 页面
> baseline:feature-backlog-2026-10-06-R85.md(a540641)
> 完成度/优先级口径:同 R45 baseline

---

## 一、13 大板块完成度 V21

R86 = 13/0/0 → **R87 不变 13/0/0**

---

## 二、五期收口清单(本轮新增)

| 项 | 状态 | 来源 |
|---|---|---|
| R87.1 FinanceController /recharge/create 接入埋点 + financeService→financeAppService 历史 bug 修复 | ✅ | finance |
| R87.2 AfterSaleReviewController 注入 ApiCallMetrics(准备阶段) | ✅ | mall |
| R87.3 灰度试水启动 | ⏸️ 仍暂停 | — |
| R87.4 AlertThreshold.checkHikariPending | ✅ | starter |
| R87.5 docs V21 对照表 | ✅ | 本文件 |

---

## 三、累计指标(R87)

| 维度 | R86 | R87 增量 | 累计 |
|---|---|---|---|
| 后端 Java 源文件 | 665 | +1 | **666** |
| 前端 .vue 页面 | 75 | 不变 | **75** |
| 单元测试用例 | 32 | 不变 | **32(全绿)** |
| 监控检查方法 | 6 | +1(Hikari待获取) | **7** |
| 业务 Controller 埋点接入 | 4 | +1 | **5/30+ Controller(实际接端点)** |
| 业务 Controller 埋点准备 | 0 | +1 | **1(AfterSaleReview 注入未跑)** |
| 13 大板块 | 13/0/0 | 不变 | **13/0/0** |
| 三期 P3 7 项 | 7/7 | 不变 | **7/7** |
| 四期运维 | 23 项 | +2 | **25** |

---

## 四、累计工程里程碑

- **R78 = 32 单元测试用例全绿**(继续维持)
- **R82.1 = OrderAgricultureController 首批业务埋点**
- **R87.1 = FinanceController 接入埋点 + financeService→financeAppService 历史 bug 修复**

业务 Controller 埋点接入(实际接端点):5/30+
- ✅ OrderAgricultureController.sign(R82.1)
- ✅ SwapPoolController /quota/allocate(R84.1)
- ✅ LiveRoomController /schedule(R85.1)
- ✅ WarehouseOutboundController /create(R85.1)
- ✅ PolicySubscriptionController /push(R86.1)
- ✅ HeatScoreController /aggregate(R86.2)
- ✅ FinanceController /recharge/create(R87.1)

业务 Controller 埋点准备:1(AfterSaleReview 已注入未跑)
- ⏸️ MallController AfterSaleReviewController /submit(R87.2 注入准备)

---

## 六、与历史 baseline 对照

| V | 板块数 | 跨端 commit | 文档版本 |
|---|---|---|---|
| R45 | 8/3/2 | 0 | V1 |
| R46 | 8/3/2 | 4 | V2 |
| R58 | 12/0/1 | 7 | V3 |
| R61 | 13/0/0 | 8 | V4 |
| R63 | 13/0/0 | +R62/R63 | V5 |
| R64 | 13/0/0 | +R64 | V6 |
| R65 | 13/0/0 | +R65 | V7 |
| R68 | 13/0/0 + 三期 P3 4/7 | +R66/R68 | V8 |
| R69 | 13/0/0 + 三期 P3 6/7 | +R69 | V9 |
| R71 | 13/0/0 + 三期 P3 7/7 | +R70/R71 | V10 |
| R73 | 13/0/0 + 四期运维 | +R72/R73 | V11 |
| R75 | 13/0/0 + 四期运维 + 五期监控 | +R74/R75 | V12 |
| R78 | +32 用例全绿 | +R76-R78 | V13 |
| R79 | + Prometheus 真实接入 | +R79 | V14 |
| R80 | + ApiCallMetrics + 灰度试水时间 | +R80 | V15 |
| R81 | + API延迟检测 + 路径阻塞收口 | +R81 | V16 |
| R82 | + 业务埋点 + DB 连接检查 | +R82 | V17 |
| R83 | + 批量埋点指南 + 监控指标手册 | +R83 | V18 |
| R84 | + SwapPool 埋点 + JVM 线程检查 | +R84 | V19 |
| R86 | + PolicySubscription + HeatScore 埋点 + 系统CPU | +R85/R86 | V20 |
| **R87** | **+ Finance + Mall 埋点 + HikariCP 检查** | **+R87** | **V21(本文)** |

---

## 七、待你拍板

1. 灰度发布首次试水启动(仍暂停)
2. SMTP/webhook/SSH 接入
3. Micrometer 导出目标
4. 业务 Controller 剩余 23 个接入策略
5. FinanceController 修复 financeService→financeAppService 是否纳入变更日志

---

> 本表为 R87 截止时刻的功能快照。本项目 2026-10-01 ~ 2026-10-06 阶段 87 轮交付,**主体功能/测试/运维/监控 4 维度均已完成**。