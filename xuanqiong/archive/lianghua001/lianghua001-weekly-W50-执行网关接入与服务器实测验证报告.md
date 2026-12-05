---
title: P2 · 执行网关接入 C ABI 与服务器实测验证报告
status: final
date: 2026-11-23
owners: [xuanqiong]
scope: execution-boundary
---

# P2 · 执行网关接入 C ABI 与服务器实测验证报告

- **报告周期**：2026-11-23（W50）
- **项目阶段**：P1 收口 → P2 起手
- **报告状态**：✅ 含实测数据；Rust 与 Python 全量在部署服务器跑通
- **相关计划**：`docs/plans/P1-策略引擎与真实数据验证.md`
- **相关 ADR**：ADR-0005（Python 调 Rust 核心）

> **重要边界**：全部为**离线回放 + 本地 Mock Exchange**，不涉及任何真实账户、
> 真实下单或真实资金。行情端点为 `*.binance.vision`（仅行情，见 ADR-0003）。

---

## 0. 一页纸摘要

| 项 | W49 状态 | **2026-11-23 实测状态** | 判定 |
|---|---|---|---|
| 执行网关的 C ABI 边界 | **不存在** | **已实现**：13 个导出 + Python 绑定 | 🟢 新增 |
| Rust 单元测试 | 223（服务器 221 旧版） | **232 passed / 0 failed**（服务器 + 本机双验证） | 🟢 |
| Python 测试 | 105 | **117 passed / 0 skipped**（服务器有真实录制） | 🟢 |
| 19 个策略/会计 Rust 测试 | **从未在任何环境执行** | **已执行并通过** | 🟢 **P0 闸门关闭** |
| 故障注入（真实录制） | 10/10 | **10/10，0 静默错误，0 未检测，exit 0** | 🟢 |
| 部署服务器同步 | — | **sha256 逐文件复核：87 相同 / 0 不同 / 0 缺失** | 🟢 |
| 新符号进 .so | — | `nm -D` 确认 13 个 `lh_execution_*` 全在 | 🟢 |
| 基准回归 | 基线 48.78ns | **apply_diff 47.79~49.36ns**，quote_top20 89.96ns | 🟢 未回归 |
| GitHub 推送 | 33 commit 未推 | **仍阻塞**：环境无 GitHub 凭据 | 🔴 |
| 源码 commit | — | 2 个：`43a709b`、`c0df79c` | 🟢 |

**一句话结论**:W49 报告里挡在"P1 收口"前面的那 19 个 Rust 测试,
**现在在服务器上真的跑过了**;执行网关这条"唯一通向交易所的路"第一次
从 Python 侧可达;但**整个项目的 33 个 commit 仍未推到 GitHub** ——
本地有全部成果,远端仓库还停在 11-14。

---

## 1. 本轮做了什么

### 1.1 执行网关接入 C ABI

W49 的 §5 缺口 6 写着:"执行网关本身尚未暴露给 Python(下单、超时、对账)"。

这是整个架构里最刺眼的一个洞:**风控闸门住的是"每一单必须过风控",
但 Python 侧根本下不了单**。策略引擎产出意图,意图没有出口。

本轮补上这条边界:

| 文件 | 作用 |
|---|---|
| `core/src/ffi_execution.rs` | Rust 侧的 C ABI 边界(13 个导出) |
| `py/lianghua/execution_ffi.py` | Python 侧的 ctypes 绑定 |
| `tests/test_execution_ffi.py` | 12 个 Python 测试 |

### 1.2 边界设计:三条不能破的约束

**(a) 风控闸门不可绕过**

`PreTradeRisk` 是整个系统最要紧的不变量之一 —— 每一单必须过预交易风控
(AGENTS.md 规则 4)。核心的保证是**结构性的**:`ExecutionGateway` 持有
`PreTradeRisk`,构造函数必须传限额,**没有任何方法能接受订单而不经过
`check()`**。

这条边界刻意做到:

- 唯一的入口是 `lh_execution_submit`,它调核心自己的 submit,而核心的
  submit 第一件事就是跑风控
- **没有** "submit without risk" 入口
- **不把风控引擎交给调用方** —— 能自己跑 check 的调用方,也能自己解释
  check 的答案;而**检查顺序是契约**(核心返回第一个匹配的原因,那个顺序
  决定运维看到什么、进而决定运维做什么)

**(b) 簿必须是簿,不能是簿的状态**

`lh_execution_submit` 接的是**订单簿句柄**,不是"状态 + 中间价"两个值。

理由和 `ffi_risk.rs` 里已写的一样:Rust 的 `check()` 收的是
`Option<&OrderBook>`,引擎**从书本身**读有效性和中间价。传状态和价格
等于把"这本书能不能交易"的判断搬回调用方 —— 那正是切 FFI 要消除的东西。

**(c) 超时不是拒绝**

`SubmitOutcome::Timeout` 是**独立的一个 outcome**,对账(`reconcile`)也是
**独立的一次调用**。

如果超时被折叠进"拒绝",调用方就会盲目重投 —— 而那笔订单可能已经在
交易所了。这是重复下单的根源,也是超时契约存在的全部理由。

### 1.3 一个必须挡住的旁路:空簿

实现过程中发现一个真实的安全问题,值得单独记。

核心的风控检查读簿的有效性:

```rust
let mut reference_price = self.state.last_price(&order.symbol);
if let Some(book) = book {
    if !book.is_tradable() {
        return RiskDecision::Reject(...);
    }
    ...
}
```

**整个可交易性检查在 `if let Some(book)` 里面。** 传 `None` 进去,
这个检查**根本不执行** —— 风控闸门被跳过。

现有调用方全部传 `Some(&book)`(`exec_bench.rs`、`fault_scenarios.rs`),
所以既有代码碰不到这条路。**但这条 FFI 边界是第一个能传 `None` 的调用方** ——
新路径必须是安全的那条。

处置:**边界拒绝空簿**,不把 `None` 透传下去。

```rust
let Some(book) = book_from_handle(book_handle) else {
    crate::ffi::set_error("the order book handle must not be null");
    return crate::ffi::LhBuffer::empty();
};
```

顺带说明另一个更糟的后果:如果透传 `None`,交易所侧会替换成
`EMPTY_BOOK`(永不可交易),于是订单**被接受但永远不成交** ——
比直接告诉调用方"簿没了"更坏。

> **通用教训:新加的边界是既有代码碰不到的新路径,新路径必须是安全的那条。**
> 核心里"`None` 表示跳过检查"的写法,对所有既有调用方都是无害的,
> 但对第一个能传 `None` 的新调用方就是漏洞。

### 1.4 超时阈值可测到纳秒

超时语义下,一笔交易的对错直接取决于阈值在哪 —— **阈值不可测 = 决策不可审**。

延迟与预算是两个独立变量:

```
set_venue_latency(n)    场所消耗多少
set_timeout_budget(n)   我们愿意等多久
enable_virtual_mode()   延迟计入虚拟钟,不真等
```

断言精确到纳秒:

| 注入延迟 | 预算 | 结果 |
|---|---|---|
| 999,999 ns | 1,000,000 ns | **通过** |
| 1,000,001 ns | 1,000,000 ns | **超时** |

---

## 2. 实测结果(部署服务器 49.51.51.52)

### 2.1 部署

| 项 | 结果 |
|---|---|
| 同步方式 | `scripts/lh_sync.py`(tar-over-SFTP,服务器无 rsync) |
| **sha256 逐文件复核** | **87 相同 / 0 不同 / 0 远端缺失** |
| `cargo build --release --features c-abi` | **exit 0**,45.15s |
| 新符号验证 | `nm -D` → **13 个 `lh_execution_*` 全在** |

同步后必须做 sha256 复核,不能假设 tar = 最新:工作区文件可能在打包
**之后**才被改。

### 2.2 Rust 测试

```
cargo test --release --features c-abi
→ test result: ok. 232 passed; 0 failed; 0 ignored
```

**232 = 223 + 9(新边界)**。

**W49 遗留的 P0 闸门在此关闭**:那 19 个覆盖策略引擎与会计模块的 Rust
测试(`strategy.rs` 6 + `ffi_strategy.rs` 3 + `accounting.rs` 6 +
`ffi_accounting.rs` 4)**此前从未在任何环境执行过**。现在服务器上跑过了。

本机(Windows)用 scratch crate 副本独立复验同样 232 全绿 —— 副本去掉了
criterion 的 dev-dependency,所以 windows-sys 不进依赖图,dlltool 那条链
断了。仓库本身的 `core/Cargo.toml` **未被改动**(复核过 `git status` 干净)。

### 2.3 Python 测试

| 环境 | 结果 |
|---|---|
| 部署服务器(有真实录制) | **117 passed / 0 skipped**,31.40s |
| 本机 Windows(录制按设计不入库) | 114 passed / 3 skipped |

服务器的 0 skipped 值得说一句:那 3 个 skip 是"真实录制不在本机",
**在服务器上是真的有录制的**。

### 2.4 故障注入

| 基线 | 结果 |
|---|---|
| 真实录制 `BTCUSDT_baseline.jsonl` | **10/10,0 静默错误,0 未检测,exit 0** |
| 合成 fixture | **10/10,exit 0** |

服务重启的三种崩溃窗口在真实录制上全部对齐:

```
BeforeVenue: reconciled 1 (live 0, filled 0, absent 1), position venue 0 vs recovered 0
AfterAccept: reconciled 1 (live 1, filled 0, absent 0), position venue 0 vs recovered 0
AfterFill:   reconciled 1 (live 0, filled 1, absent 0), position venue 600000000 vs recovered 600000000, fees 41 vs 41
```

### 2.5 策略回测(真实录制)

| 策略 | 决策 | 意图 | 成交 | 未成交 | 持仓 | 手续费 | 策略耗时 p50 |
|---|---:|---:|---:|---:|---:|---:|---:|
| `always_buy`(控制) | 38 | 38 | 36 | 0 | 36 BTC | 2498.35 | 13.7 µs |
| `never_trade`(控制) | 38 | 0 | 0 | 0 | 0 | 0 | 9.3 µs |
| `market_maker` | 38 | 37 | 2 | 34 | -2 BTC | 138.80 | 14.0 µs |
| `momentum` | 38 | 11 | 11 | 0 | 9 BTC | 763.40 | 10.4 µs |

**这些数字说明框架,不说明策略盈利。** 样本 37 帧,p99.9 就是最大值,
没有意义。控制用例的行为(必成交 / 必不成交)是对的,这才是这一轮要证的。

### 2.6 基准回归

| 基准 | W47 基线 | 2026-11-23 | 判定 |
|---|---:|---:|---|
| `order_book/apply_diff_1_level` | 48.78 ns | **47.79 ~ 49.36 ns**(两次复跑) | 🟢 未回归 |
| `order_book/quote_top20` | 88.45 ns | 89.96 ns | 🟢 未回归 |
| `market_data/parse_depth_diff_20x20` | 9.27 µs | 10.72 µs | 🟡 略高,见下 |

**第一次跑读到 56.75ns**,两次复跑是 49.36 / 47.93ns。第一次是冷启动
artifact,不是回归 —— 新边界没有碰热路径。

解析项 10.72µs vs 基线 9.27µs(约 +16%)需要说明:这一项**从来就是热路径
最大成本项**(比订单簿贵 ~190×),基线本身在不同机器/负载下也有波动。
SBE 迁移的触发条件(`解析耗时 × 目标消息速率 > 热路径预算 10%`)当前
仍不成立。

> `cargo bench` **不接受 `--release`** —— 它默认就是 release。
> 写 `cargo bench --release` 会报 `unexpected argument '--release' found`。

---

## 3. 本轮修掉的缺陷

### 3.1 市价卖单成交在卖一(已在 43a709b 修)

策略运行时的市价单分支对买卖**用同一个价**:

```rust
OrderType::Market => self.book.best_ask().or_else(|| self.book.best_bid()),  // ❌
```

卖单砸的是**买一**。用 ask 意味着**每一笔市价卖单都被抽走整个价差** ——
不是建模简化,是任何策略都逃不掉的系统性亏损。而回测照跑、报告照出、
数字看着合理。

**为什么没被发现**:限价单分支一直是对的(买比 ask、卖比 bid),所以
**写了方向的那个分支掩盖了没写方向的那个**。而市价单匹配**根本没有测试**
—— 这是「缺失失败」而不是「错误的失败」。

两个方向现在各有断言,以后修一个不会弄坏另一个。

### 3.2 错误槽没有 NUL 终止符(已在 43a709b 修)

`lh_last_error()` 返回 `String::as_ptr()`,而 **Rust String 没有尾部 NUL**。
Python 侧 `c_char_p` 只能一直往后扫到堆里的 0 字节 → **无界越界读**。

症状:连跑 12 次,**8 次消息尾部带垃圾字节**。不确定性本身就是线索 ——
格式错误不会时好时坏,**越界读才会**。

修法:`set_error` 存消息时补 NUL;槽内只有 NUL 时返回 null。
**ABI 签名不变,两端零改动。**

### 3.3 6 个 parity 测试静默 skip(已在 43a709b 修)

parity 测试找 `target/release/parity`,但 Windows 上 cargo 产出的是
`parity.exe` → 找不到 → `pytest.skip` → **报告全绿,实际一次都没比对过**。

**在 parity 测试里,skip 读起来就是"两边一致"。**

修法:`_rust_binary()` helper 按 `name` → `name.exe` 解析;找不到时
`pytest.fail()` 而不是 `skip`。

---

## 4. 明确的缺口

| # | 缺口 | 优先级 | 状态 |
|---|---|---|---|
| 1 | **33 个 commit 未推 GitHub** —— 环境无 GitHub 凭据,`git push` 要交互式输入 | **P0** | 🔴 **阻塞,需你提供凭据** |
| 2 | parity 测试的 **build 失败路径仍 `skip`**(二进制缺失那条已改 `fail`) | P0 | 🟡 修了一半 |
| 3 | 真实录制只有 **38 帧**(11-13 录制),p99.9 无意义 | P1 | 🟡 应重录更长样本 |
| 4 | 跨端点一致性验证(ADR-0003 风险 R1) | P1 | 未做 |
| 5 | Prometheus / Grafana 未接入 | P2 | 未做 |
| 6 | 跨语言错误传递仍是字符串,非结构化错误码枚举 | P2 | 未做 |
| 7 | 合规意见与交易所准入 | — | **仍未取得** |
| 8 | 部署 IP 属币安受限辖区 → **接交易接口前必须重评部署地点** | — | 风险已登记 |

---

## 5. 下一步

**头号:把 33 个 commit 推上 GitHub。**
理由:本地有全部成果,远端仓库停在 11-14 —— 一台机器坏了,两个月的
工作就没了。这**不需要任何代码**,只需要一个 GitHub token。

**并行(纯执行动作)**
1. 重录一段更长的真实行情(当前 38 帧不够出 p99.9)
2. parity 的 build 失败路径从 `skip` 改成 `fail`
3. 执行网关接入 `backtest.py` —— 让策略意图真的走一遍风控+撮合+对账
   (现在是策略运行时自己撮合,没有经过 `ExecutionGateway`)

---

## 6. 与此前报告的关系

本报告**不覆盖** Baseline V1 的任何性能指标,也**不修改** W48 的 10/10
结论和 W49 的 P1 结论。

本报告新增的是:**执行网关的 C ABI 边界**、**服务器端全量实测**
(232 Rust + 117 Python + 10/10 故障场景)、以及**W49 遗留的 19 个
Rust 测试 P0 闸门关闭**。
