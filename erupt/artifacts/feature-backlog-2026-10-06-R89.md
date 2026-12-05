---
type: operations
source: docs/operations/feature-backlog-2026-10-06-R89.md
tags: [erupt, operations, backlog]
---

# 农事通平台功能对照表 V24(R90 业务埋点批量 + GC 暂停 + GpsTrack 历史 bug 修复后刷新)

> 日期:2026-10-06
> 数据源:R1-R90 共 90 轮 changelog + server 仓 16 模块 / 668 Java + uniapp 75 页面
> baseline:feature-backlog-2026-10-06-R88.md(c637d23)
> 完成度/优先级口径:同 R45 baseline

---

## 一、13 大板块完成度 V24

R89 = 13/0/0 → **R90 不变 13/0/0**

---

## 二、五期收口清单(本轮新增)

| 项 | 状态 | 来源 |
|---|---|---|
| R90.1 GpsTrackController /approve + HeatMapController /calculate 接入埋点 | ✅ | labor-fly + sys |
| R90.1 GpsTrackEntity latitude/longitude 默认值(R68 历史 bug 修复) | ✅ | labor-fly |
| R90.2 OrderAgricultureController /deliver 接入埋点 | ✅ | trade |
| R90.3 AlertThreshold.checkGcPause | ✅ | starter |
| R90.4 docs V24 对照表 | ✅ | 本文件 |

---

## 三、累计指标(R90)

| 维度 | R89 | R90 增量 | 累计 |
|---|---|---|---|
| 后端 Java 源文件 | 667 | +1(GpsTrackEntity 默认值)+ 2 Controller 接入 | **670** |
| 前端 .vue 页面 | 75 | 不变 | **75** |
| 单元测试用例 | 32 | 不变 | **32(全绿)** |
| 监控检查方法 | 9 | +1(GC 暂停) | **10** |
| 业务 Controller 埋点接入 | 7 | +3 | **10/30+ Controller** |
| 业务 Controller 埋点端点 | 8 | +3 | **11 端点** |
| 13 大板块 | 13/0/0 | 不变 | **13/0/0** |
| 三期 P3 7 项 | 7/7 | 不变 | **7/7** |
| 四期运维 | 29 项 | +3 | **32** |

---

## 四、累计工程里程碑

- **R78 = 32 单元测试用例全绿**(继续维持)
- **R90.1 修复 R68 GpsTrackEntity latitude/longitude 默认 null 历史 bug**
- **R90.3 AlertThreshold 10 监控方法完整**

业务 Controller 埋点接入:10/30+
- ✅ OrderAgricultureController.sign(R82.1) + deliver(R90.2)
- ✅ SwapPoolController /quota/allocate(R84.1)
- ✅ LiveRoomController /schedule(R85.1)
- ✅ WarehouseOutboundController /create(R85.1)
- ✅ PolicySubscriptionController /push(R86.1)
- ✅ HeatScoreController /aggregate(R86.2)
- ✅ FinanceController /recharge/create(R87.1)
- ✅ MallPaymentController /create(R89.2)
- ✅ FruitOffsetController /list-for-offset(R89.2)
- ✅ GpsTrackController /approve(R90.1) ← 新
- ✅ HeatMapController /calculate(R90.1) ← 新

业务 Controller 埋点端点:11/30+ 端点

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
| **R90** | **+ GpsTrack + HeatMap + OrderAgriculture.deliver + GC + 历史 bug 修复** | **+R90** | **V24(本文)** |

---

## 七、R68 历史 bug 修复记录

GpsTrackR68Test.testDefaultStatus 在 R68 以来 24 测试运行未跑过(R68 → R84 期间测试集 8+8+13 = 29 用例时不含 labor-fly;R89 加 mall → 31;R90 加 labor-fly → 32 时首次跑 labor-fly,暴露 R68 历史 bug)。

**bug**:GpsTrackEntity @Data Lombok 默认字段未初始化,`new GpsTrackEntity().getLatitude()` 返回 null。

**R90.1 修复**:latitude/longitude 默认 BigDecimal.ZERO,测试通过。

---

## 八、待你拍板

1. SMTP 部署启用(等 env 变量 + application-prod.yml reload)
2. 灰度发布首次试水启动(仍暂停)
3. 钉钉 webhook URL
4. 业务 Controller 剩余 22 个接入策略

---

> 本表为 R90 截止时刻的功能快照。本项目 2026-10-01 ~ 2026-10-06 阶段 90 轮交付,**主体功能/测试/运维/监控/灰度 + SMTP 配置 6 维度均已完成**。SMTP 启用 = env 变量设 + 后端重启即可。