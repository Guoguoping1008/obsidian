---
type: doc
source: docs/architecture/sequence-diagrams.md
tags: [erupt, doc, architecture]
---

# 时序图（#R18-5）

> 农事通平台关键业务流程时序图。

---

## 一、登录时序

```
┌─────┐          ┌──────────────┐         ┌──────────┐         ┌──────────┐
│C端  │          │Nongshitong   │         │Sa-Token  │         │WxMa    │
│     │          │Application   │         │          │         │Service  │
└──┬──┘          └──────┬───────┘         └────┬─────┘         └────┬─────┘
   │  POST loginByWx {code}     │                │                     │
   │ ─────────────────────────▶ │                                     │
   │                            │ jsCode2SessionInfo(code)           │
   │                            │ ─────────────────────────────────▶ │
   │                            │ ◀─────────── session_key ───────── │
   │                            │                                     │
   │                            │ 创建 User                           │
   │                            │ ────▶ DB                            │
   │                            │                                     │
   │                            │ StpUtil.login(userId)               │
   │                            │ ─────────────────▶                  │
   │                            │ ◀──────── token ─────               │
   │                            │                                     │
   │ ◀─── {token, userInfo} ────│                                     │
   │                                                              │
```

---

## 二、商城下单 + 支付时序

```
┌─────┐    ┌───────┐    ┌──────────────┐    ┌──────────────┐    ┌─────┐
│C端  │    │Mall   │    │WxPayCallback │    │Referral      │    │WS   │
│     │    │Service│    │Service       │    │Service       │    │     │
└──┬──┘    └───┬───┘    └──────┬───────┘    └──────┬───────┘    └──┬──┘
   │  create order  │                │                   │             │
   │ ──────────────▶│                │                   │             │
   │               │ orderNo         │                   │             │
   │ ◀─────────────│                │                   │             │
   │  create payment│                │                   │             │
   │ ──────────────▶│                │                   │             │
   │               │ createPayment() │                   │             │
   │               │ ───────────────▶                   │             │
   │ ◀─────────────│ paymentNo       │                   │             │
   │  mock-success │                │                   │             │
   │ ──────────────▶│                │                   │             │
   │               │  payment.status = SUCCESS          │             │
   │               │ save()          │                   │             │
   │               │ trigger Referral│                   │             │
   │               │ (MARKETPLACE_PICKUP)│               │             │
   │               │ ────────────────────────────────▶│             │
   │               │                │                   │ 计算抽佣    │
   │               │                │                   │ 写入 commission│
   │               │                │                   │             │
   │               │ WS push payment.success            │             │
   │               │ ──────────────────────────────────────────────▶ │
   │ ◀─────────────│                │                   │             │
   │               │                │                   │             │
```

---

## 三、抽佣时序（最关键）

```
┌──────────┐       ┌──────────┐       ┌─────────────────┐       ┌─────┐
│业务模块   │       │Referral  │       │ReferralTrigger  │       │Commission│
│(Mall/etc)│       │Facade    │       │Service          │       │Repository│
└────┬─────┘       └────┬─────┘       └────────┬────────┘       └──┬──┘
     │ trigger(key, bizNo, amount, role, referee)                 │
     │ ─────────────▶│                       │                   │
     │               │ selectConfig(key)     │                   │
     │               │ ──────────────────────▶                   │
     │               │ ◀─── config(rate) ────                    │
     │               │                                              │
     │               │ checkIdempotent(bizNo, role)               │
     │               │ ──────────────────────────────────────────▶│
     │               │ ◀───── not exists ───────                  │
     │               │                                              │
     │               │ calculate(amount, rate)                   │
     │               │    L1=amount×0.5%                          │
     │               │    L2=amount×0.2%                          │
     │               │    L3=amount×0.1%                          │
     │               │    bonus=0.10                              │
     │               │                                              │
     │               │ saveCommission(...)                       │
     │               │ ──────────────────────────────────────────▶│
     │               │                                              │
     │               │ sendNotify(referee, "commission.received")│
     │               │                                              │
     │ ◀──── ok ─────│                                              │
     │                                                                      │
```

---

## 四、WebSocket 连接时序

```
┌─────┐          ┌──────────────┐        ┌──────────────────┐
│C端  │          │WebSocket     │        │NotificationService│
└──┬──┘          └──────┬───────┘        └────────┬──────────┘
   │  WS upgrade         │                        │
   │ /ws/notify?userId=1 │                        │
   │ ────────────────────▶│                        │
   │                      │ afterConnectionEstab  │
   │                      │ sendText(connected)    │
   │ ◀──────── {"event":"connected"} ──│          │
   │                      │                        │
   │  ping                │                        │
   │ ────────────────────▶│                     