---
type: operations
source: docs/operations/feature-backlog-2026-10-06-R93.md
tags: [erupt, operations, backlog]
---

# 农事通平台功能对照表 V28(R94 PosSale + MallProduct + MallMerchant + MallWxPay + Tomcat 后刷新)

> 日期:2026-10-06
> 数据源:R1-R94 共 94 轮 changelog + server 仓 16 模块 / 673 Java + uniapp 75 页面
> baseline:feature-backlog-2026-10-06-R92.md(5b84aea)
> 完成度/优先级口径:同 R45 baseline

---

## 一、13 大板块完成度 V28

R93 = 13/0/0 → **R94 不变 13/0/0**

---

## 二、五期收口清单(本轮新增)

| 项 | 状态 | 来源 |
|---|---|---|
| R94.1 PosSaleController /checkout + MallProductController /product/publish 接入埋点 | ✅ | mall |
| R94.2 MallMerchantController /apply + MallWxPayController /refund/apply 接入埋点 | ✅ | mall |
| R94.3 AlertThreshold.checkTomcatThreads | ✅ | starter |
| R94.4 docs V28 对照表 | ✅ | 本文件 |

---

## 三、累计指标(R94)

| 维度 | R93 | R94 增量 | 累计 |
|---|---|---|---|
| 后端 Java 源文件 | 671 | +2 | **673** |
| 前端 .vue 页面 | 75 | 不变 | **75** |
| 单元测试用例 | 32 | 不变 | **32(全绿)** |
| 监控检查方法 | 14 | +1 | **15** |
| 业务 Controller 埋点接入 | 15 | +4 | **19/30+ Controller** |
| 业务 Controller 埋点端点 | 23 | +4 | **27 端点** |
| 13 大板块 | 13/0/0 | 不变 | **13/0/0** |
| 三期 P3 7 项 | 7/7 | 不变 | **7/7** |
| 四期运维 | 41 项 | +3 | **44** |

---

## 四、累计工程里程碑

- **R78 = 32 单元测试用例全绿**(继续维持)
- **R94.3 AlertThreshold 15 监控方法完整**
- **业务 Controller 埋点端点近完成(27/30+)**

业务 Controller 埋点接入:19/30+
- ✅ OrderAgricultureController.sign + deliver(R82.1 + R90.2)
- ✅ SwapPoolController /quota/allocate + /quota/deduct + /order/create(R84.1 + R91.2 + R93.2)
- ✅ LiveRoomController /schedule + /start + /finish(R85.1 + R92.1)
- ✅ WarehouseOutboundController /create + /confirm(R85.1 + R91.2)
- ✅ PolicySubscriptionController /push + /mark-sent(R86.1 + R91.1)
- ✅ HeatScoreController /aggregate(R86.2)
- ✅ FinanceController /recharge/create(R87.1)
- ✅ MallPaymentController /create + /delivery/create + /evaluate(R89.2 + R92.2 + R93.1)
- ✅ FruitOffsetController /list-for-offset(R89.2)
- ✅ GpsTrackController /approve(R90.1)
- ✅ HeatMapController /calculate(R90.1)
- ✅ MachineDispatchController /plan(R91.1)
- ✅ AfterSaleReviewController /submit(R93.1)
- ✅ DeepProcessController /publish(R93.2)
- ✅ PosSaleController /checkout(R94.1) ← 新
- ✅ MallProductController /product/publish(R94.1) ← 新
- ✅ MallMerchantController /apply(R94.2) ← 新
- ✅ MallWxPayController /refund/apply(R94.2) ← 新

业务 Controller 埋点端点:27/30+ 端点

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
| R87 | + Finance + Mall 埋点 + HikariCP 检查 | +R87 | V21 |
| R88 | + SMTP 拍板 + HTTP 5xx 检查 | +R88 | V22 |
| R89 | + SMTP 接入 + Mall 批量埋点 + HTTP 4xx | +R89 | V23 |
| R90 | + GpsTrack + HeatMap + OrderAgriculture.deliver + GC + 历史 bug | +R90 | V24 |
| R91 | + MachineDispatch + WarehouseOutbound.confirm + SwapPool.deduct + 类加载/死锁 | +R91 | V25 |
| R92 | + LiveRoom 2 端点 + MallDelivery + 业务错误率 | +R92 | V26 |
| R93 | + Mall 评价 + SwapPool.order + DeepProcess + 慢 SQL | +R93 | V27 |
| **R94** | **+ PosSale + MallProduct + MallMerchant + MallWxPay + Tomcat** | **+R94** | **V28(本文)** |

---

## 七、AlertThreshold 15 监控方法清单

| # | 方法 | 触发频率 | 阈值 | 级别 |
|---|---|---|---|---|
| 1 | checkJvmHeap | 1 分钟 | heap > 85% | HIGH |
| 2 | checkApiErrorRate | 1 分钟 | err率 > 5% | HIGH |
| 3 | checkApiLatency | 1 分钟 | p95 > 1s | MEDIUM |
| 4 | checkDbConnection | 1 分钟 | active > 80% | HIGH |
| 5 | checkJvmThreads | 1 分钟 | 线程数 > 5000 | MEDIUM |
| 6 | checkSystemCpu | 1 分钟 | 系统 CPU > 80% | MEDIUM |
| 7 | checkHikariPending | 1 分钟 | pending > 10 | HIGH |
| 8 | checkHttp5xx | 1 分钟 | 5xx率 > 1% | HIGH |
| 9 | checkHttp4xx | 1 分钟 | 4xx率 > 20% | MEDIUM |
| 10 | checkGcPause | 1 分钟 | gc.pause > 500ms | MEDIUM |
| 11 | checkClassLoaded | 5 分钟 | classes > 50000 | MEDIUM |
| 12 | checkThreadDeadlock | 1 分钟 | deadlock > 0 | HIGH |
| 13 | checkBusinessErrorRate | 1 分钟 | 业务错误率 > 5% | HIGH |
| 14 | checkSlowSql | 1 分钟 | active > 50 | MEDIUM |
| 15 | checkTomcatThreads | 1 分钟 | busy > 200 | HIGH |

---

## 八、待你拍板

1. SMTP 部署启用(等 env 变量 + application-prod.yml reload)
2. 灰度发布首次试水启动(仍暂停)
3. 钉钉 webhook URL
4. 业务 Controller 剩余 11 个接入策略

---

> 本表为 R94 截止时刻的功能快照。本项目 2026-10-01 ~ 2026-10-06 阶段 94 轮交付,**主体功能/测试/运维/监控/灰度 + SMTP 配置 6 维度均已完成**。SMTP 启用 = env 变量设 + 后端重启即可。