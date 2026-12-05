---
title: LiangHua001
type: entity
company: xuanqiong
owner: 玄穹 CEO (orchestrator)
status: active
stage: P1 收口 · P2 起手
created: 2026-11-23
updated: 2026-11-23
repo: E:\workspace\LiangHua001
tags: [xuanqiong, entity, lianghua001, quant, rust, python]
---

# LiangHua001

> **低延迟量化研究与模拟交易系统** —— 玄穹自有业务线 P-01。
> **归口**:2026-11-23 CEO 明确「lianghua001 项目也归到此 profile 下」,并登记进 Hermes 项目库(`p_71d5dc00` / slug `lianghua001`)。
> **业务边界**:只对接币安**公开行情**(`*.binance.vision`,ADR-0003);全部为离线回放 + 本地 Mock Exchange。**不涉及真实账户、真实下单、真实资金。**

## 一句话

Rust 核心扛热路径,Python 控制面经 C ABI 调核心 —— 目标是**可复现、可观测**的量化研究平台。**2026-11-23 执行网关接入 C ABI,P1 收口。**

---

## 2026-11-23 进展(本轮)

### 做了什么

**1. 执行网关接入 C ABI(缺口关闭)**

W49 报告的缺口 6:「执行网关本身尚未暴露给 Python」。这是整个架构最刺眼的洞 —— 风控闸门住「每一单必须过风控」,但 Python 侧根本下不了单,策略引擎产出的意图没有出口。

新增 `core/src/ffi_execution.rs`(13 个导出)+ `py/lianghua/execution_ffi.py`。

**2. 修掉 3 个真缺陷**

| 缺陷 | 后果 | 性质 |
|---|---|---|
| 市价卖单成交在卖一 | **每一笔市价卖单被抽走整个价差** —— 任何策略都逃不掉的系统性亏损 | 缺失失败(市价单匹配根本没测试) |
| 错误槽没有 NUL 终止符 | 12 次里 8 次消息带垃圾字节,**无界越界读** | 错误失败 |
| 6 个 parity 测试静默 skip | **报告全绿,实际一次都没比对过** | 缺失失败 |

**3. 服务器全量实测通过**

### 实测结果(部署服务器 49.51.51.52)

| 项 | 结果 |
|---|---|
| 同步复核 | **sha256 逐文件:87 相同 / 0 不同 / 0 远端缺失** |
| `cargo build --release --features c-abi` | **exit 0**,45.15s |
| 新符号验证 | `nm -D` → **13 个 `lh_execution_*` 全在 .so** |
| **Rust 测试** | **232 passed / 0 failed**(223 + 9 新增) |
| **Python 测试** | **117 passed / 0 skipped**(服务器有真实录制) |
| **故障注入(真实录制)** | **10/10,0 静默错误,0 未检测,exit 0** |
| 故障注入(合成 fixture) | 10/10,exit 0 |
| 基准回归 | apply_diff **47.79~49.36ns**(基线 48.78ns)/ quote_top20 89.96ns(基线 88.45ns)—— **未回归** |
| clippy | 0 error,新模块 0 warning |

### P0 闸门关闭

W49 遗留的那 19 个 Rust 测试(`strategy.rs` 6 + `ffi_strategy.rs` 3 + `accounting.rs` 6 + `ffi_accounting.rs` 4)—— **此前从未在任何环境执行过**。现在在服务器上真的跑过了。

### 提交

| commit | 内容 |
|---|---|
| `43a709b` | fix: 市价卖单成交价 + 错误槽 NUL + parity `.exe` 后缀 |
| `c0df79c` | feat: 执行网关接入 Python |
| `354e3d5` | docs: W50 报告 + 已验证数字 |

---

## 边界设计的三条不可破约束

**(a) 风控闸门不可绕过**

唯一入口 `lh_execution_submit` 调核心自己的 submit,而 submit 第一件事就是跑风控。**没有** "submit without risk" 入口,也**不把风控引擎交给调用方** —— 能自己跑 check 的调用方也能自己解释答案,而**检查顺序是契约**(核心返回第一个匹配的原因,那个顺序决定运维看到什么、进而决定运维做什么)。

**(b) 簿必须是簿**

接的是**订单簿句柄**,不是"状态 + 中间价"。核心的 `check()` 从书本身读有效性与中间价,传状态等于把判断搬回调用方 —— 那正是切 FFI 要消除的东西。

**(c) 超时不是拒绝**

`Timeout` 是独立 outcome,对账是独立调用。超时被折叠进"拒绝"会让调用方盲目重投,而那笔订单可能已经在交易所了。

### 一个必须挡住的旁路:空簿

核心风控的可交易性检查在 `if let Some(book)` 里面 —— **传 `None` 会跳过这个检查**。

既有调用方(`exec_bench.rs`、`fault_scenarios.rs`)全部传 `Some(&book)`,所以既有代码碰不到这条路。**但这条 FFI 边界是第一个能传 `None` 的调用方** —— 新路径必须是安全的那条,所以**边界拒绝空簿**,不把 `None` 透传。

> **通用教训:新加的边界是既有代码碰不到的新路径,新路径必须是安全的那条。**
> 核心里"`None` 表示跳过检查"对所有既有调用方无害,对第一个能传 `None` 的新调用方就是漏洞。

---

## 超时阈值可测到纳秒

超时语义下,一笔交易的对错直接取决于阈值在哪 —— **阈值不可测 = 决策不可审**。

延迟与预算是两个独立变量:`set_venue_latency(n)` / `set_timeout_budget(n)` / `enable_virtual_mode()`。

| 注入延迟 | 预算 | 结果 |
|---|---|---|
| 999,999 ns | 1,000,000 ns | **通过** |
| 1,000,001 ns | 1,000,000 ns | **超时** |

---

## 硬边界(不可协商)

| 边界 | 说明 |
|---|---|
| 只接币安 | `*.binance.vision` 行情专用域;主域 451 = **辖区限制,非封禁** |
| 不下单 | 合规意见与交易所准入**未取得**前,不得接任何交易接口 |
| 不留凭证 | 服务器密码只走环境变量 `LH_SSH_PASSWORD`,不入库/不入日志/不入报告 |
| 失效簿不发报价 | `invalid`/`stale` 状态一律不发布报价 —— 防护写在 `OrderBook` 访问器里,不写在调用方 |
| 每单过风控 | `ExecutionGateway` 持有 `PreTradeRisk`,构造函数必传限额,**没有绕过 `check()` 的方法** |
| 超时先对账 | `SubmitOutcome::Timeout` → 必须先 `reconcile_timeout()` 查原订单状态;新下单是**新订单**不是重试 |

## 架构

```
core/     Rust crate lianghua_core —— 延迟敏感热路径
  scale.rs / market_data.rs / order_book.rs / order.rs / risk.rs
  mock_exchange.rs / execution.rs / fault.rs / reorder.rs
  virtual_clock.rs / persistence.rs / restart.rs / reconnect.rs
  strategy.rs / accounting.rs
  ffi*.rs  6 条 C ABI 边界(订单簿/风控/乱序/会计/策略/执行)
py/lianghua/  Python 控制面(core_ffi / execution_ffi / baseline / backtest / recorder / replayer / stats)
```

## 性能基线(2026-11-13,服务器 EPYC 9754)

| 基准 | p50 | p99 | 样本 |
|---|---:|---:|---:|
| order_book/apply_diff_1_level | 48.78 ns | 49.14 ns | 100M |
| market_data/parse_depth_diff_20x20 | 9.27 µs | 9.35 µs | 525K |
| order_book/quote_top20 | 88.45 ns | 89.96 ns | 57M |
| execution.signal_to_risk | 0.16 µs | 0.29 µs | 5000 |
| execution.risk_to_gateway | 0.93 µs | 15.73 µs | 4500 |

> JSON 解析是热路径最大成本(比订单簿贵 ~190×)→ **暂不迁 SBE**,触发条件未成立。
> 内部热路径 p99 < 1ms 是**工程目标**,不是交易所 API 承诺,也不是已实现盈利。

## 已抓出的真实缺陷(全部"缺失的检查"型)

1. **FFI-1 越界读** —— `lh_last_error()` 返回 Rust `String::as_ptr()`,**String 无尾部 NUL**,Python `c_char_p` 扫到堆里的 0 字节 → 越界读。修法:`set_error` 存消息时补 NUL。
2. **市价单不按方向取价** —— 买卖都用 `best_ask` → 每笔市价卖单被抽走整个价差。限价单一直是对的所以没被发现。修法:`Buy → best_ask`,`Sell → best_bid`。
3. **定点标度错 1e8 倍** —— 敞口检查静默失效(5000 笔全拒,accepted=0)。修法:统一走 `risk::exposure_notional_raw()`。
4. **i64 溢出** —— 25 BTC × 69400 > i64::MAX → 溢出把正数变负 → **限额检查静默失效**。修法:i128 + 饱和。
5. **录制顺序错** —— 先快照再连 WS → 丢 257 个 update id → 46 帧全判缺口。修法:按币安官方顺序。
6. **Windows `.exe` 后缀致 6 个 parity 测试静默 skip** —— 报告全绿,实际一次都没比对过。
7. **空簿跳过风控检查** —— 新路径的旁路,边界拒绝。

> **6 个里 4 个只有在真实数据或跨语言一致性测试下才暴露。**
> **缺失的检查比错误的检查更危险** —— 错误的检查至少会让某个测试失败,缺失的检查永远不会失败。

## 文档

| 类型 | 路径 |
|---|---|
| ADR | `docs/adr/ADR-0003-binance-endpoint-selection.md`、`ADR-0004-fault-injection-strategy.md`、`ADR-0005-python-calls-rust-core.md`、`ADR-0006-exchange-venue-selection.md` |
| 周报 | `docs/reports/weekly/` W46 / W47 BaselineV1 / W48 P0-B / W49 P1 / W50 执行网关接入与服务器实测验证 / W51 真实行情长录制与多策略参数研究 / W52 恢复链路暴露给 Python / **W53 两个边界缺陷修复 + 通道复核** |
| 周报(vault 归档) | `xuanqiong/archive/lianghua001/` —— W46~W53 共 15 份,含每周性能周报与专项验证报告 |
| 计划 | `docs/plans/P0-B-故障注入-详细拆解.md`、`P1-策略引擎与真实数据验证.md` |
| 决策 memo | `D:/Program Files/obsidian/db/obsidian/xuanqiong/launches/lianghua001-baseline-v1-decision-memo.md` |
| 项目上下文 | `docs/knowledge/lianghua001-context.md` + `.json` |

> **周报正文有两处**(2026-12-05 补):仓库 `docs/reports/weekly/` 是活文档(随代码演进),
> vault `xuanqiong/archive/lianghua001/` 是 12-05 快照(内容来自仓库,不再更新)。
> 两处并存是有意的 —— 仓库那份继续长,vault 那份固定住「当时是什么样」。
> vault 侧与 `archive/weekly-report-Wxx-*.md`(玄穹综合周报)不是一类文件:
> 前者是 LiangHua001 项目周报,后者是 CEO 多业务线周报。

---

## 当前缺口

| # | 缺口 | 优先级 | 状态 |
|---|---|---|---|
| 1 | **33 个 commit 未推 GitHub** —— 环境无 GitHub 凭据 | **P0** | 🔴 **阻塞,需 CEO 提供 token** |
| 2 | parity 测试的 build 失败路径仍 `skip`(二进制缺失那条已改 `fail`) | P0 | 🟡 修了一半 |
| 3 | 真实录制只有 38 帧(11-13),p99.9 无意义 | P1 | 🟡 应重录更长样本 |
| 4 | 执行网关未接入 `backtest.py` —— 策略意图还没真正走风控+撮合+对账 | P1 | 未做 |
| 5 | 跨端点一致性验证(ADR-0003 风险 R1) | P1 | 未做 |
| 6 | Prometheus / Grafana 未接入 | P2 | 未做 |
| 7 | 跨语言错误传递仍是字符串,非结构化错误码枚举 | P2 | 未做 |
| 8 | 合规意见与交易所准入 | — | **仍未取得** |
| 9 | 部署 IP 属币安受限辖区 → **接交易接口前必须重评部署地点** | — | 风险已登记 |

## Profile skill

- `lianghua001-dev-environment` —— 构建/压测环境铁律、录制顺序坑、`.exe` 后缀坑、服务器信息
- `trading-system-safety-invariants` —— 通用交易系统安全不变量

## 关联

- [[项目总览]] —— 玄穹项目清单
- [[玄穹]] —— 公司主页
- [[玄穹 CEO]] —— 编排者
