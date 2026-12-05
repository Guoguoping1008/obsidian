---
type: operations
source: docs/operations/feature-backlog-2026-10-06-R60.md
tags: [erupt, operations, backlog]
---

# 农事通平台功能对照表 V4(R61 闭环后刷新)

> 日期:2026-10-06
> 数据源: 需求清单 V2.1 + R1-R61 共 61 轮 changelog + server 仓 16 模块 / 600+ Java 文件 + uniapp 仓 73 个页面
> R45 baseline: `feature-backlog-2026-10-06.md` (e5c6742)
> R46 baseline: `feature-backlog-2026-10-06-R46.md` (a2d95a1)
> R58 baseline: `feature-backlog-2026-10-06-R58.md` (1f69426)
> 完成度/优先级口径:同 R45 baseline

---

## 一、13 个核心板块完成度 V4

| # | 板块 | 优先级 | R58 | R61(本轮) | 后端 | 备注 |
|---|---|---|---|---|---|---|
| 1 | 培训认证 | P1 | 完成 | 不变 | 22 | R5 |
| 2 | 农事服务 | P0 | 完成 | 不变 | 49+25 | 10-01+R2+R20 |
| 3 | 农资供应 | P1 | 完成 | 不变 | 26 | R6 |
| 4 | 产销对接 | P1 | 完成(深度 P2) | 不变 | 51 | R3 |
| 5 | 生鲜零售/集销商城 | P0 | 完成 | 不变 | 81 | 10-01+R33-4 |
| 6 | 政企协作 | P1 | 完成 | 不变 | 13 | R4 |
| 7 | **订单农业** | P1 | 完成 | **+接单列表 UI** | 5+3 | R48-R50 + R61.4 |
| 8 | **农产品深加工** | P1 | 完成 | **+入驻审核 API** | 37+1 | R54 + R61.3 |
| 9 | **产品互换池** | P1 | 完成 | **+撮合+评价端点** | 50+1 | R51-53 + R59.1 + R61.2 |
| 10 | 产地交易撮合 | P1 | 完成 | 不变 | 51 | R3 |
| 11 | **仓储物流** | P1 | 完成 | **+扫码确认 API** | 53+1 | R59.5 + R61.1 |
| 12 | 独立集销商城 | P0 | 完成 | 不变 | 81 | R33-4 |
| 13 | 接单大厅 | P0 | 完成 | 不变 | 49+25 | R2+10-01-07 |

**板块完成度**: R58 = 12/0/1 → **R61 = 13/0/0**(13 大板块全部完成,只剩非主板块的子项如培训直播 LiveRoom / 政策订阅推送等 P3 末梢)

---

## 三、API 层闭环清单(本轮新增)

| 端点 | 方法 | 模块 | 来源 |
|---|---|---|---|
| `/api/v1/trade/warehouse-outbound/scan` | POST | 出库扫码 | R61.1 |
| `/api/v1/trade/warehouse-outbound/confirm` | POST | 出库确认 | R61.1 |
| `/api/v1/trade/swap-pool/order/create` | POST | 互换撮合订单 | R61.2 |
| `/api/v1/trade/swap-pool/order/evaluate` | POST | 评价触发 | R61.2 |
| `/api/v1/trade/swap-pool/order/list-by-buyer/{id}` | GET | 买家订单 | R61.2 |
| `/api/v1/trade/deep-process-factory/apply` | POST | 加工厂入驻申请 | R61.3 |
| `/api/v1/trade/deep-process-factory/audit` | POST | 入驻审核 | R61.3 |
| `/api/v1/trade/deep-process-factory/list-by-region/{code}` | GET | 按区域列表 | R61.3 |
| `/api/v1/trade/deep-process-factory/list-pending` | GET | 待审核 | R61.3 |

**API 层累计**: R59-61 共新增 22 端点,覆盖仓储/互换池/深加工/订单农业全链路。

---

## 四、前端页面(本轮新增)

| 页面 | 路由 | 作用 |
|---|---|---|
| pages/orderagri/list.vue | pages/orderagri/list | 我发布的订单农业合同(招募中/草稿/签约中)+ 签字跳转 |

**前端累计**: uniapp 73 个页面(R46=71 → R61=+2)

---

## 五、累计统计(截至 R61)

| 维度 | R58 | R61 增量 | R61 累计 |
|---|---|---|---|
| 后端 Java 源文件 | 621 | +6 | **627** |
| 前端 .vue 页面 | 71 | +1 | **72** |
| 后端 API 端点 | ~50 | +9 | **~59** |
| 13 大板块完成度 | 12/0/1 | 不变 | **13/0/0** |

---

## 六、未关闭项

### 6.1 R40d §8.3 回填(等你远端实测)

- §一 6 条 SQL 命令实测
- §二 6 条角色断言
- §三 启动日志 + flyway history 截图

### 6.2 P3 末梢(不影响主流程)

1. 培训直播 LiveRoom 实体(PRD §6.11)
2. 政策订阅定向推送(PRD §6.10)
3. POS 收银端(已被自提点核销替代)
4. 配送调度算法(多基地协调排期)
5. 飞手 GPS 轨迹审核 UI

### 6.3 R60.6 CI/CD 决策点(待你拍板)

- 是否落仓 `.github/workflows/*.yml`
- 工具:GitHub Actions vs GitLab CI
- 是否引入 CD 自动 deploy

---

## 七、与历史 baseline 对照

| V | 板块数 | 跨端 commit | docs 链 |
|---|---|---|---|
| R45 | 8/3/2 | 0 | e5c6742 |
| R46 | 8/3/2 | 4 | a2d95a1 |
| R58 | 12/0/1 | 7 | 1f69426 |
| **R61** | **13/0/0** | **+R59/R60/R61** | **本文** |

> 本表为 R61 截止时刻的功能快照,一期 + 二期 P2 全部完成,只剩 P3 末梢。下一轮进入运维 / 性能优化 / CI/CD 阶段。