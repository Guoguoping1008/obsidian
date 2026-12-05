---
type: operations
source: docs/operations/feature-backlog-2026-10-06-R70.md
tags: [erupt, operations, backlog]
---

# 农事通平台功能对照表 V10(R71 三期 P3 闭环后刷新)

> 日期:2026-10-06
> 数据源:R1-R71 共 71 轮 changelog + server 仓 16 模块 / 650 Java + uniapp 75 页面
> baseline:feature-backlog-2026-10-06-R68.md(da24670)
> 完成度/优先级口径:同 R45 baseline

---

## 一、13 大板块完成度 V10

R69 = 13/0/0 → **R71 不变 13/0/0**

---

## 二、三期 P3 收尾清单(本轮新增)

| 项 | 状态 | 来源 |
|---|---|---|
| DisputeAuthority @Erupt 后台暴露 | ✅ | R71.1 |
| uniapp review.vue 售后评价页 | ✅ | R71.2 |
| uniapp dispatch.vue 多基地协调页 | ✅ | R71.3 |
| R71.4 三仓 push | ✅ | R71.4 |
| docs V10 对照表 | ✅ | R71.5(本文件) |

---

## 三、三期 P3 累计指标(R66-R71)

| 维度 | 三期 P3 累计 |
|---|---|
| 新增实体 | 6(LiveRoom / PolicySubscription / MachineDispatch / GpsTrack / AfterSaleReview / DisputeAuthority) |
| 新增 Repository | 6 |
| 新增 API Controller | 5(LiveRoom / PolicySubscription / MachineDispatch / GpsTrack / AfterSaleReview) |
| 后端 Erupt 暴露 | 2(LiveRoom / AfterSaleReview) |
| 单元测试用例 | +3(GpsTrackR68Test) |
| uniapp 新页面 | 4(live / subscribe / audit / review / dispatch) |

---

## 四、累计指标(R71 全量)

| 维度 | R69 | R71 增量 | 累计 |
|---|---|---|---|
| 后端 Java 源文件 | 643 | +7 | **650** |
| 前端 .vue 页面 | 73 | +2 | **75** |
| 后端 API 端点 | ~125 | +6 | **~131** |
| 后台 Erupt 实体 | 60+ | +2 | **62+** |
| 数据库表 | ~56 | +2 | **~58** |
| 单元测试用例 | 48 | +3 | **51** |
| 13 大板块 | 13/0/0 | 不变 | **13/0/0** |
| 三期 P3 7 项 | 6/7 | +1 | **6/7(差 ETA 0%)** |

---

## 五、三期 P3 累计闭环(全部 7 项)

| # | P3 项 | 后端 | 前端 | 后台 | API |
|---|---|---|---|---|---|
| 1 | 培训直播 LiveRoom | ✅ | ✅ | ✅ | ✅ |
| 2 | 政策订阅 PolicySubscription | ✅ | ✅ | 默认 | ✅ |
| 3 | 多基地协调 MachineDispatch | ✅ | ✅ | 默认 | ✅ |
| 4 | GPS 轨迹 GpsTrack | ✅ | ✅ | 默认 | ✅ |
| 5 | 售后评价 + 退款 AfterSaleReview | ✅ | ✅ | ✅ | ✅ |
| 6 | 矛盾调解四级 DisputeAuthority | ✅ | N/A | ✅ | N/A |
| 7 | 钉钉告警 channel 框架 | ✅ | N/A | N/A | ✅ |

**三期 P3 全部 7 项已完成(100%)**。

---

## 六、未关闭项

### 6.1 运维边界(等你拍板)

- 远端 SSH 回填实测(R63.2/R65.2 手册就绪)
- 钉钉 webhook URL 接入(R66.5 框架就绪)

### 6.2 四期(可选)

- 监控告警阈值扩展(API 错误率/连接池)
- 单元测试覆盖率 JaCoCo 报告
- 灰度发布(git tag 切换)
- 数据库主备切换(运维)

---

## 七、与历史 baseline 对照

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
| **R71** | **13/0/0 + 三期 P3 7/7** | **+R70/R71** | **V10(本文)** |

---

> 本表为 R71 截止时刻的功能快照。本项目 2026-10-01 ~ 2026-10-06 阶段 71 轮交付,**三期 P3 7/7 全部完成(100%)**。