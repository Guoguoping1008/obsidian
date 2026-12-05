---
type: doc
source: docs/architecture/er-diagram.md
tags: [erupt, doc, architecture]
---

# ER 图（#R18-5）

> 农事通平台核心表 ER 图 — 共 62 张表，按模块分组。

---

## 一、全局 ER 关系图

```mermaid
erDiagram
    USER ||--o{ REFERRAL_RELATION : "推荐关系"
    USER ||--o{ REFERRAL_COMMISSION : "抽佣记录"
    USER ||--o{ WALLET_ACCOUNT : "钱包"
    USER ||--o{ NOTIFY_MESSAGE : "通知"

    MALL_PRODUCT ||--o{ MALL_ORDER_ITEM : "订单项"
    MALL_ORDER ||--o{ MALL_ORDER_ITEM : "包含"
    MALL_ORDER ||--o{ MALL_PAYMENT : "支付"
    MALL_PAYMENT ||--o{ MALL_REFUND : "退款"
    MALL_ORDER ||--o{ MALL_DELIVERY : "配送"
    MALL_ORDER ||--o{ MALL_EVALUATION : "评价"

    MALL_PRODUCT ||--o{ MALL_PICKUP_ITEM : "自提点库存"
    MALL_PICKUP_POINT ||--o{ MALL_PICKUP_ITEM : "存储"

    LABOR_ORDER ||--o{ LABOR_REVIEW : "评价"

    LIFT_MISSION ||--o{ LIFT_DELIVERY : "吊运配送"

    TASK_MAIN ||--o{ TASK_BID : "投标"
    TASK_MAIN ||--o{ TASK_EVALUATION : "评价"
    TASK_MAIN ||--o{ TASK_COMPLAINT : "投诉"
    TASK_MAIN ||--|| TASK_DASHBOARD_SNAPSHOT : "看板"

    REFERRAL_TRIGGER_CONFIG ||--o{ REFERRAL_COMMISSION : "配置"
    COMMISSION_SNAPSHOT }o--|| REFERRAL_COMMISSION : "snapshot"

    TRADE_MATCH ||--o{ TRADE_AGENT : "代办"
    POLICY ||--o{ POLICY_SUBSIDY : "补贴"
    COURSE ||--o{ ENROLLMENT : "报名"
    COURSE ||--o{ LEARNING_RECORD : "学习"
    COURSE ||--o{ CERTIFICATE : "证书"

    AGRI_SKU ||--o{ AGRI_PURCHASE : "集采"
    AGRI_PURCHASE ||--o{ AGRI_PURCHASE_PARTICIPANT : "参与"

    SYS_ROLE ||--o{ SYS_USER_ROLE : "用户角色"
    SYS_USER ||--o{ SYS_OPERATION_LOG : "操作日志"

    EXT_COLD_CHAIN_ORDER ||--o{ EXT_COLD_CHAIN_TEMP : "温度"
    EXT_CARBON_ACCOUNT ||--o{ EXT_CARBON_LEDGER : "流水"
    EXT_PICKUP_ACTIVITY ||--o{ EXT_CARBON_MALL_ORDER : "兑换"
    NOTIFY_MESSAGE ||--o{ SUBSCRIBE_FORM_ID : "formId"
```

---

## 二、模块表清单

### 2.1 用户 / 鉴权（3 表）

- `user` — 用户主表
- `user_role` — 用户角色
- `user_invitation` — 邀请关系

### 2.2 全民推荐（4 表）

- `referral_relation` — 推荐关系
- `referral_commission` — 抽佣记录
- `referral_trigger_config` — 抽佣配置（key/value/费率）
- `commission_snapshot` — 每日快照

### 2.3 钱包 / 资金（6 表）

- `wallet_account` — 钱包
- `wallet_transaction` — 交易流水
- `finance_config` — 配置
- `finance_distribution_log` — 分账日志
- `finance_transaction` — 入账流水
- `income_calculator_log` — 收入计算日志

### 2.4 集销商城（9 表）

- `mall_merchant` — 商户
- `mall_product` — 商品（含阶梯价）
- `mall_product_tier_price` — 阶梯价
- `mall_pickup_point` — 自提点
- `mall_pickup_item` — 自提点库存
- `marketplace_order` — 订单
- `mall_order_item` — 订单项
- `mall_payment` — 支付
- `mall_refund` — 退款
- `mall_delivery` — 配送
- `mall_evaluation` — 评价

### 2.5 农事劳务 + 无人机（4 表）

- `labor_order` — 劳务订单
- `labor_review` — 服务评价
- `lift_mission` — 吊运任务
- `lift_delivery` — 吊运配送

### 2.6 任务管理（5 表）

- `task_main` — 任务
- `task_bid` — 投标
- `task_evaluation` — 评价
- `task_complaint` — 投诉
- `task_dashboard_snapshot` — 看板快照

### 2.7 服务中心（4 表）

- `region` — 区域
- `service_center` — 服务中心
- `service_center_staff` — 服务点员工
- `dispatch_log` — 派单日志
- `dispatch_log_item` — 派单明细
- `region_dashboard` / `service_center_dashboard` — 看板

### 2.8 采购商 + 代办（3 表）

- `purchase_demand` — 采购需求
- `purchase_match_trade` — 撮合交易
- `agent_user` — 代办用户

### 2.9 政企协同（2 表）

- `policy` — 政策
- `policy_subsidy` — 补贴申报

### 2.10 培训商学院（5 表）

- `teacher` — 讲师
- `course` — 课程
- `enrollment` — 报名
- `learning_record` — 学习记录
- `certificate` — 证书

### 2.11 农资集采（3 表）

- `agri_sku` — SKU
- `agri_purchase` — 集采
- `agri_purchase_participant` — 参与者

### 2.12 系统管理（4 表）

- `sys_role` — 角色
- `sys_operation_log` — 操作日志
- `sys_config` — 配置
- `sys_message` — 消息

### 2.13 二期扩展（11 表）

- `ext_cold_chain_order` / `ext_cold_chain_temp` — 冷链
- `ext_insurance` — 保险
- `ext_carbon_account` / `ext_carbon_ledger` — 碳积分
- `ext_pickup_activity` — 采摘
- `ext_carbon_mall_item` / `ext_carbon_mall_order` — 碳积分商城
- `notify_message` / `subscribe_form_id` — 通知
- `perf_metric` — 性能

---

## 三、抽佣核心 ER 图

```mermaid
erDiagram
    REFERRAL_TRIGGER_CONFIG ||--o{ REFERRAL_COMMISSION : "生成"
    USER ||--o{ REFERRAL_COMMISSION : "获得"
    USER ||--o{ USER : "推荐关系"
    COMMISSION_SNAPSHOT ||--o{ REFERRAL_COMMISSION : "聚合"

    REFERRAL_TRIGGER_CONFIG {
        string trigger_key PK
        string role
        decimal rate_l1
        decimal rate_l2
        decimal rate_l3
        decimal onboard_bonus
    }

    REFERRAL_COMMISSION {
        bigint id PK
        bigint user_id FK
        string trigger_key
        string source_biz_no
        decimal source_amount
        decimal l1_amount
        decimal l2_amount
        decimal l3_amount
        decimal onboard_bonus
    }

    COMMISSION_SNAPSHOT {
        bigint id PK
        date snapshot_date
        decimal total_amount
        int record_count
        decimal l1_total
        decimal l2_total
        decimal l3_total
    }
```

**抽佣公式**：
```
L1 = sourceAmount × 0.5%
L2 = sourceAmount × 0.2%
L3 = sourceAmount × 0.1%
onboardBonus = 0.10 (首单奖励)
```

---

## 五、约束声明

- **唯一索引**：`referral_commission(source_biz_no, role)` — 同一订单同角色只抽一次（幂等）
- **外键**：实际项目用 `user_id` 数字字段（无 FK，因 SQL 设计更灵活）

---

## 注解

> 实际 ER 图工具推荐：
> - IDEA Ultimate Database 工具（自动反向）
> - MySQL Workbench
> - Navicat
> - draw.io（在线）