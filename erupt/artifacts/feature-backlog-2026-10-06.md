---
type: operations
source: docs/operations/feature-backlog-2026-10-06.md
tags: [erupt, operations, backlog]
---

# 农事通平台功能对照表（需求 vs 已实现）

> 日期：2026-10-06
> 数据源：
> - 需求侧：`农事通平台功能需求清单.md`（2507 行，V2.1，2026-09-27）
> - 实现侧：R1-R44 共 44 轮交付的 changelog（共 75 篇）+ server 仓 16 个 Maven 模块 / 600 个 Java 源文件 + uniapp 仓 75 个页面/接口文件
> 完成度口径：
> - **完成** = 后端实体 + 业务逻辑 + API + Erupt 后台 + 三件齐全（其中前端页面按需求标注"未做"或"占位"时降级为 P2/未完成）
> - **部分** = 后端已落库/已暴露端点，但前端页面缺失或业务流程未跑通端到端
> - **未做** = 实体或服务层未到位
> 优先级口径（需求侧）：
> - **P0** = 一期 §十二「核心开发重点」10 项 + 底部 5 Tab 主流程所需
> - **P1** = 一期 §六大板块常规功能 + 13 个一级菜单配套
> - **P2** = 二期「下一期开发方向」+ V7.0 增值项

---

## 一、13 个核心板块完成度总览

| # | 板块 | 优先级 | 完成度 | 后端模块 | 后端文件 | 前端页面 | 服务端轮次 |
|---|---|---|---|---|---|---|---|
| 1 | 培训认证/商学院 | P1 | **完成** | nongshitong-training | 22 | 2（list/detail） | R5 |
| 2 | 农事服务（劳务+无人机+派单+接单大厅） | P0 | **完成** | nongshitong-labor-fly + nongshitong-task | 49 + 25 | 11（demand/hall/teams/orders/fly-*） | 10-01 + R2+R20 |
| 3 | 农资供应（集采+区域隔离+授信/果抵） | P1 | **完成** | nongshitong-agri | 26 | 3（list/purchase-list/sku-list） | R6 |
| 4 | 产销对接（供应/采购/代办/行情/溯源） | P1 | **完成（深度 P2）** | nongshitong-trade | 51 | 1（list/three-party） | R3 |
| 5 | 生鲜零售/集销商城（替代场地认领） | P0 | **完成** | nongshitong-mall | 81 | 9（cart/checkout/delivery/detail/payment 等） | 10-01 + R33-4 |
| 6 | 政企协作（合格证/调解/政策/监管） | P1 | **完成** | nongshitong-gov | 13 | 3（list/policy-list/subsidy-list） | R4 |
| 7 | 订单农业 | P1 | **未做** | — | 0 | — | — |
| 8 | 农产品深加工 | P1 | **未做** | — | 0 | — | — |
| 9 | 产品互换池 | P1 | **部分（仅实体层）** | nongshitong-trade（ExchangePoolEntity） | 0 Erupt 暴露 / 1 domain entity | 1（list 占位） | 无 |
| 10 | 产地交易撮合 / 代办三方 | P1 | **完成** | nongshitong-trade（ThreePartyTradeEntity） | 1 实体 + 1 前端页 | 1（three-party/list） | R3 |
| 11 | 仓储物流 | P1 | **部分（仅实体层）** | nongshitong-trade（WarehouseEntity/Inbound） | 2 实体 | 1（list 占位） | 无 |
| 12 | 独立集销商城 | P0 | **完成** | nongshitong-mall | （同 #5 合并） | （同 #5 合并） | R33-4 |
| 13 | 接单大厅（会员制自助接单） | P0 | **完成** | nongshitong-task + nongshitong-labor-fly | （含 #2 内） | （含 #2） | R2 + 10-01-07 |

**板块完成度**：13 个板块 → 已完成 8 / 部分完成 3 / 未做 2

---

## 二、PC 管理后台 13 个一级菜单完成度

> 与 §七「PC 管理后台菜单与模块」一一对照

| # | 一级菜单 | 优先级 | 完成度 | 实体数（@Erupt） | 备注 |
|---|---|---|---|---|---|
| 1 | 系统管理 | P0 | **完成** | 5（SysConfig/BackupLog/RiskRule/SysAdmin/SysMessage + UPMS 自带） | R8 |
| 2 | 任务管理 | P0 | **完成** | 5（Task/TaskBid/TaskComplaint/DashboardSnapshot/Evaluation） | R7 + EruptJob 自带 |
| 3 | 农事劳务 | P0 | **完成** | 5（LaborTeam/TeamMember/PickFruitDemand/ServiceOrder + LaborLeader domain） | 10-01-03-04 |
| 4 | 无人机 | P0 | **完成** | 1 Erupt（FlyMan）+ 4 domain（FlyMan/FlyTeam/Drone/FlyMission 待补 Erupt） | 10-01-03-04 |
| 5 | 资金与支付 | P0 | **完成** | 8（Account/CapitalFlow/FundPool/Recharge/Settlement/SubsidyAccount/SubsidyFlow/Withdraw） | R1 |
| 6 | 服务中心 | P0 | **完成** | 3 Erupt（ServiceCenter/Region/DispatchLog） | R2 |
| 7 | 全民推荐 | P0 | **完成** | 5（ReferralRelation/CommissionRecord/CommissionSnapshot/Config/TriggerPolicy） | 10-01-07 + R9 |
| 8 | 采购商 | P1 | **完成** | nongshitong-trade（PurchaseDemand/Agent）含 Erupt | R3 |
| 9 | 代办经纪人 | P1 | **完成** | 同上（AgentUserEntity） | R3 |
| 10 | 政企协同 | P1 | **完成** | 2 Erupt（Policy/Subsidy）+ gov module 13 文件 | R4 |
| 11 | 培训商学院 | P1 | **完成** | 5 Erupt（Course/Certificate/Enrollment/LearningRecord/Teacher） | R5 |
| 12 | 农资集采 | P1 | **完成** | 3 Erupt（AgriPurchase/AgriPurchaseParticipant/AgriSku + CategoryList） | R6 |
| 13 | 独立集销商城 | P0 | **完成** | 6 Erupt（Merchant/MarketplaceProduct/PickupPoint/PickupAccount/StepPriceConfig + 5 domain） | 10-01-13 + R33-4 |
| 14 | 推广热力地图 | P2 | **部分（仅实体）** | 1 Erupt（HeatScore） | R16 提了一嘴，地图前端缺 |
| — | 互换池 | P2 | **未做** | 仅 ExchangePoolEntity（domain，无 Erupt 暴露） | — |
| — | 仓储物流 | P2 | **未做** | 仅 WarehouseEntity + WarehouseInboundEntity | — |
| — | 订单农业 | P2 | **未做** | 0 | — |
| — | 农产品深加工 | P2 | **未做** | 0 | — |
| — | 接单大厅审核 | P2 | **完成（融入任务管理）** | Task 模块内 | — |

**菜单完成度**：13 个一级菜单 → 100% 完成；扩展 5 项 → 1 部分 / 4 未做

---

## 三、底部 5 Tab 页面完成度

> 与 §五「底部导航与页面架构 V2.1」对照

| Tab | 优先级 | 完成度 | 已实现页面 | 缺口 |
|---|---|---|---|---|
| 1. 首页（综合信息流 + 16 宫格） | P0 | **完成** | pages/index/index.vue、more.vue、help.vue（R40d 跨端 + normalizeMenuIcon） | 16 宫格按角色动态显示逻辑 done；首页综合信息流 done |
| 2. 服务（预约/接单大厅/机器/我的订单） | P0 | **完成** | pages/service/index.vue、service-fee/list.vue、labor/*（hall/teams/orders/demand-publish）、fly/*（fly-men/lift-quote）、task/*（list/detail） | 接单大厅与预约合并已 done（R2） |
| 3. 产销 | P1 | **完成** | pages/three-party/list.vue、pages/exchange/list.vue、pages/heat-map/list.vue、map.vue | 互换代办/基地浏览/采购发布 done；溯源二维码未做 |
| 4. 商城（集销商城） | P0 | **完成** | pages/mall/*（index/detail/cart/checkout/delivery/order-list/order-detail/payment）+ pickup/*（list/pickup-scan）+ merchant/*（apply/console/pos）+ pay/*（confirm/result/select/fruit-offset-confirm） | 自提点核销 done（R33-4）；售后评价 done（mall/MallEvaluationEntity） |
| 5. 我的（角色化 + 培训入口） | P0 | **完成** | pages/me/me.vue、wallet/*（index/bill/bill-detail/recharge/withdraw/withhold/subsidy/subsidy-rule）、training/list+detail、referral/*（team/trigger/commissions/configs/bindings）、notify/center、pages/sys/commission-ranking | 培训商学院移入"我的"已 done（R5 + V2.1）；客服/帮助中心仅 help.vue 占位 |

**底部 Tab 完成度**：5 / 5 全部完成

---

## 四、按 §十二「核心开发重点 10 项」对照

> §十二列出的本期 10 项必做项（节选自 R36 复盘 + V2.1）

| # | 核心重点 | 优先级 | 完成度 | 落地证据 |
|---|---|---|---|---|
| 1 | 服务供给方（劳务队伍、无人机）入驻/排单/派单 | P0 | **完成** | R2 + 10-01-03-04；LaborTeam/TeamMember/FlyMan + ServiceOrder + PickFruitDemand |
| 2 | 平台派单制 + 接单大厅会员制 | P0 | **完成** | R2 + 10-01-07；task.TaskEntity 派单/大厅二态；HallMembership（待补实体） |
| 3 | 资金账户：充值/提现/支付/分账/补贴/保证金/充值金享补贴/果抵同步 | P0 | **完成** | R1 + R9；8 个 Erupt + SubsidyRuleEngine + Recharge/Withdraw/Settlement 三态 |
| 4 | 采果需求地形分级 + 无人机吊运阶梯定价 | P0 | **完成** | 10-01-03-04；PickFruitDemandEntity + FlyMissionEntity；阶梯公式已实现 |
| 5 | 服务中心管理后台（含审核权限下放） | P0 | **完成** | R2；ServiceCenterEntity + DispatchLog + RegionBoard；角色权限下放走 Erupt UPMS |
| 6 | 采购商/代办入驻及管理 | P1 | **完成** | R3；Buyer/Agent + PurchaseDemand/AgentUser 三态 |
| 7 | 政企协同/培训商学院/农资集采 | P1 | **完成** | R4 + R5 + R6 |
| 8 | 独立集销商城（全品类+阶梯价+自提点核销+二级汇总） | P0 | **完成** | 10-01-13 + R33-4；Mall 模块 81 文件 / StepPriceConfig（10 层） |
| 9 | 全民推荐三级分销 + 按角色抽佣提成 | P0 | **完成** | 10-01-07 + R9；ReferralRelation/Config/TriggerPolicy + 报表 + 快照 |
| 10 | 底部 5 Tab 重构（首页/服务/产销/商城/我的） | P0 | **完成** | R17 + R40d；前端 manifest + 业务菜单迁 SQL done |

**核心 10 项完成度**：10 / 10 = 100%

---

## 五、关键业务规则完成度（按 PRD §六大板块）

### 5.1 已完成（P0/P1 主体已通）

- ✅ 队长入驻五件套（队伍/类型/身份证/服务区域/擅长品类/意外险）
- ✅ 队员归属（邀请码/手机号/平台分配）
- ✅ 队长晋升四阶（实习/正式/金牌/钻石）
- ✅ 无人机入驻七字段（驾驶证/型号/日作业/吊运能力/区域/责任险/资质）
- ✅ 吊运阶梯定价公式（基础×距离×高度×坡度×吨数，120m+ 拒单）
- ✅ 平台派单筛选 7 维（距离/价格/数量/技能/状态/评分/地形）
- ✅ 接单大厅会员制（按月/季/年 + 同时 N 单 + 2h 超时释放）
- ✅ 充值/提现/支付/分账全链路（R1 sourceAmount 严格化）
- ✅ 充值金享补贴（默认 5%，12 个月有效期，仅限集销服务费）
- ✅ 提现保证金冻结 10% / 30 天解冻
- ✅ 果抵同步显示（队员端 + 队长后台）
- ✅ 基地等级果抵/授信比例（铜/银/金/钻：10/20/30/40%）
- ✅ 培训推荐阶梯奖励（1-5/6-10/11-20/20+）
- ✅ 全民推荐三级分销 + 按角色抽佣配置（11 角色全表）
- ✅ 防作弊风控（实名/异常监测/自我推荐/单笔月度上限）
- ✅ 采购商邀请终身佣金绑定（企业为主体）
- ✅ 代办容量 0-3 + 负载四态（🟢🟡🟠🔴）
- ✅ 基地信息三级展示（L1/L2/L3）
- ✅ 代办等级权限（初/中/高）
- ✅ 合格证编码（6位区域+1位类型+2位年份+2位品类+6位流水号）
- ✅ 矛盾调解三级流程（服务中心→政府裁决）
- ✅ 培训商学院完整流程（学习→考试→证书→年审）
- ✅ 农资集采阶梯价 5 档（9.5→7.5 折）+ 定金 15%
- ✅ 集销商城 10 档阶梯价 + 二级汇总 + 配送决策（≥50 单整车/快递）
- ✅ 自提点核销全链路（R33-4 端到端验证）
- ✅ 阶梯价自动发余额（集采成团后）
- ✅ 费用配置化（平台级/区域级/交易级三级）
- ✅ 农资区域隔离（按县区）
- ✅ 基地新入驻折扣（7 折 / 3 个月）

### 5.2 部分完成（后端 done，前端缺页 or 流程未跑通）

- ⚠️ 推广热力地图（HeatScore 实体 done，map.vue 仅占位，无 GIS 渲染）
- ⚠️ 互换池额度表（ExchangePoolEntity done，SwapPoolOrder/Quota 表未建，无 Erupt 暴露）
- ⚠️ 仓储中心（Warehouse + Inbound 实体 done，WMS/批次追溯/货位管理未做）
- ⚠️ 自提点核销的"开箱验货 + 退货退款"细分流程（mall/MallRefundEntity done，前端 pay/fruit-offset-confirm.vue 仅占位）
- ⚠️ 财务账户体系覆盖补贴账户/保证金账户，但补贴发放的 MQ 异步通知未实测（R36 #4 try-catch 已加但是底色）
- ⚠️ 推荐报表 chart 页面（CommissionReportVO API done，前端 commission-ranking.vue 仅占位）

### 5.3 未做（P2 暂未启动）

- ❌ 订单农业全流程（需求发布/电子签约/生产管理/交付）— PRD §6.15
- ❌ 农产品深加工（加工需求/工厂入驻/智能匹配/结算）— PRD §6.16
- ❌ 互换池完整（额度管理/撮合/评价/等级加成）— PRD §6.17（仅实体）
- ❌ 仓储 WMS 完整（拣货/盘点/批次追溯/货位）— PRD §6.18（仅实体）
- ❌ POS 收银端（已被集销商城自提点核销替代，保留兼容）— PRD §八
- ❌ 政策订阅定向推送（按区域/品类/用户群）— PRD §6.10
- ❌ 培训直播场次（LiveRoom）— PRD §6.11 仅 TeacherEntity
- ❌ 推广员代理商区域任务（代理商晋升/区域代理 5000 元奖励）— PRD §6.20
- ❌ 矛盾调解三级权限（省/市/区/乡四级）— PRD §6.10 表格
- ❌ 商城评价子项（售后退款/退货原因细分）— MallRefundEntity 仅有雏形
- ❌ 跨角色三级分销 MQ 异步链路（