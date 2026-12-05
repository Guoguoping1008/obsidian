---
title: P1 · 策略引擎与 FFI 边界验证报告
status: draft
date: 2026-11-17
owners: [xuanqiong]
scope: strategy-engine
---

# P1 · 策略引擎与 FFI 边界验证报告

- **报告周期：** 2026-11-17（W49），2026-11-20 复核更新
- **项目阶段：** P1（策略引擎）
- **报告状态：** ⚠️ 含实测数据；**FFI-1 已修复并独立复验**；Rust 测试仍需服务器确认
- **相关计划：** `docs/plans/P1-策略引擎与真实数据验证.md`
- **相关 ADR：** ADR-0004（故障注入）、ADR-0005（Python 调用 Rust 核心）

> **重要边界**：全部为**离线回放 + 本地 Mock Exchange**，不涉及任何真实账户、
> 真实下单或真实资金。行情端点为 `*.binance.vision`（仅行情，见 ADR-0003）。
>
> 本报告**不新增**性能分位数 —— 那属于 Baseline V1 的范畴，见
> `2026-W47-BaselineV1-性能基线报告.md`。

---

## 0. 2026-11-20 复核结论

本轮在不改动任何被测逻辑的前提下，**独立复验**了本报告的结论，
并修掉了两处会让"绿灯"名不副实的问题。

| 项 | W49 时的状态 | 2026-11-20 实测状态 | 证据 |
|---|---|---|---|
| FFI-1 越界读 | 未修 | **已修复并复验** | 500/500 次调用返回**逐字节相同**的 NUL 结尾消息 |
| Rust 单元测试 | 未在任何环境执行 | **本机仍无法执行**（缺 `as.exe`），需服务器 | 见 §2.2 与 §5 |
| Python 测试 | 85 通过 / 8 skip | **85 通过 / 3 skip** | 修了 Windows `.exe` 路径 bug |
| 故障注入 | 10/10 | **10/10（本机复跑）** | `fault_report` 退出码 0 |
| 策略引擎 | 真实数据已跑 | **本机合成数据端到端跑通** | 4 策略 + 确定性 |

### 0.1 本轮修的第二个缺陷：Windows `.exe` 后缀让 6 个 parity 测试静默 skip

W49 §2.3 把 8 个 skip 归因为"本机环境缺口"。**其中 6 个不是环境缺口，是
代码 bug**：`tests/test_parity.py` 用

```python
rust_bin = REPO_ROOT / "target" / "release" / "parity"
```

找 Rust 二进制，而 Windows 上 cargo 产出的是 `parity.exe`。
`Path.exists()` 找不到 → 测试 `pytest.skip("parity binary not produced")`
→ **报告全绿，实际一次都没比对过。**

这与"找不到 cargo 就 skip"是同一个失效模式换了个马甲：
**在 parity 测试里，skip 读起来就是"两边一致"。**

修法：新增 `_rust_binary(name)` helper，按 `name` → `name.exe` 顺序解析；
找不到时 `pytest.fail()` 而不是 `pytest.skip()`。

**修前 → 修后（本机）**

| | skip 数 | 其中 Rust↔Python parity 是否真的跑过 |
|---|---:|---|
| 修前 | 8 | ❌ 6 个从未比对 |
| 修后 | 3 | ✅ 全部真的执行并通过 |

修后剩下的 3 个 skip 全部是"真实录制不在本机"
（`data/recordings/` 按设计不入库），属于**合法 skip**。

修完实际跑过的 parity 测试（13 passed / 2 skipped）：

```
PASSED test_python_rust_parity
PASSED test_duplicate_semantics_agree_across_the_core_and_the_cli
PASSED test_staleness_semantics_agree_across_the_core_and_the_cli
PASSED test_execution_semantics_agree_across_the_ffi_and_the_cli
PASSED test_risk_decisions_agree_across_the_ffi_and_the_cli
```

### 0.2 本机 Rust 测试仍跑不了，但原因和 W49 记的不一样

W49 记的是"缺 `dlltool.exe`"。**实际上 `dlltool.exe` 就在 rustup 自带目录里**：

```
~/.rustup/toolchains/stable-x86_64-pc-windows-gnu/lib/rustlib/
  x86_64-pc-windows-gnu/bin/self-contained/dlltool.exe
```

把它加进 PATH 后 `dlltool` 能启动，但报 `CreateProcess` 失败 ——
**dlltool 还需要汇编器 `as.exe`**。`rust-mingw` 组件虽然标记为已安装，
树里并没有 `as.exe`（`rustup component remove` + `add` 重装也不解压出来）。

**结论不变，但更精确**：本机 `cargo test`（dev-dependency `criterion` →
`windows-sys` → dlltool + as）不可用；本机 `cargo build --release
--features c-abi` **可用**，Python 全套可用，`fault_report` 等 CLI 可用。

**§5 的第 2 条待办（221 个 Rust 测试实际执行）仍然成立 —— 必须上服务器。**

---


## 1. 本轮做了什么

P0-B（故障注入）收尾后，热路径规则已收敛到核心的**唯一实现**。
本轮把**策略引擎**接上，并做了一次**独立于既有测试**的边界审计。

| 阶段 | 产出 |
|---|---|
| S1 核心策略运行时 | `core/src/strategy.rs`（快照 / 意图 / 事件循环） |
| S2 快照 FFI 边界 | `core/src/ffi_strategy.rs` |
| S3 Python 策略接口与基准策略 | `py/lianghua/core_ffi.py`、`py/lianghua/baseline.py` |
| S4 真实数据回测 runner | `py/lianghua/backtest.py` |
| S5 结构保证测试 | `tests/test_strategy.py` |
| S6 策略计算耗时实测 | 回测报告内的延迟分位 |
| **S7 本轮新增：FFI 错误路径审计** | **发现 FFI-1** |

---

## 2. 实测验证结果（本机 Windows，GNU 工具链）

本轮**首次在本机完成完整构建与测试**（此前均依赖部署服务器），
这本身暴露了工具链上的一个事实。

### 2.1 构建

```bash
cd core && cargo build --release --features c-abi
# 产物: target/release/lianghua_core.dll
```

| 项 | 结果 |
|---|---|
| Rust 核心（release + c-abi） | ✅ 构建成功，56.08s |
| Rust CLI 二进制（parity / core_probe / reorder_report / execution_report / risk_report / fault_report） | ✅ 全部构建成功 |
| `cargo test` | ❌ **本机失败** —— 见 §2.2 |
| clippy | 本轮未跑（`cargo test` 未通过，工具链链式阻断） |

### 2.2 `cargo test` 在本机失败的原因

```
error: error calling dlltool 'dlltool.exe': program not found
error: could not compile `windows-sys` (lib) due to 1 previous error
```

**根因**：dev-dependency `criterion` → `windows-sys` 需要 `dlltool.exe`
（GNU 链接器工具）。本机 Git-Bash 环境没有 `dlltool`，也没有 `pacman`
可安装。MSVC 工具链装了但**缺 cargo component**。

**这不是代码缺陷，是本机工具链缺口。** 核心库本身构建正常，
说明问题只在 dev-dependency 链上。部署服务器（Linux）不受影响。

**影响面**：本机无法跑 Rust 单元测试，因此本轮 Rust 测试计数用
**静态统计 `#[test]` 标注**核对，而非实际执行。

### 2.3 Python 测试

```bash
export LIANGHUA_CORE_LIB="E:/workspace/LiangHua001/target/release/lianghua_core.dll"
PYTHONPATH=py python3 -m pytest tests/ -q
```

**85 个 Python 测试全部通过，0 失败**（与知识库记录的 85 一致）。

| 测试文件 | 个数 | 状态 |
|---|---:|---|
| `test_contracts.py` | 15 | ✅ |
| `test_ffi.py` | 8 | ✅ |
| `test_ffi_accounting.py` | 13 | ✅ |
| `test_ffi_reorder.py` | 11 | ✅ |
| `test_ffi_risk.py` | 12 | ✅ |
| `test_parity.py` | 15 | ✅ |
| `test_strategy.py` | 11 | ✅ |
| **合计** | **85** | **✅ 全绿** |

**8 个 skip**（不是失败，但需要说清楚原因）：

| skip 原因 | 个数 | 说明 |
|---|---:|---|
| `the recording is not available` | 1 | 真实录制文件不在本机（`data/recordings/` 为空，按设计不入库） |
| `parity binary not produced` | 4 | Rust parity CLI 未构建（依赖 cargo，本机已手动构建可解） |
| `reorder report binary not produced` | 1 | 同上 |
| `execution report binary not produced` | 1 | 同上 |
| `risk report binary not produced` | 1 | 同上 |
| `recorded data or cargo unavailable` | 1 | 需真实录制数据 |

> ⚠️ **这 8 个 skip 与 ADR-0004 决策 8 的精神有冲突。**
> 那条决策明确要求「找不到 cargo 的 parity 测试必须失败，不能 skip」——
> 因为「跳过看起来像两边一致，实际上从未比较过」。
> 当前实现里 `_cargo_binary()` 能找到 cargo（`~/.cargo/bin/cargo` 兜底生效），
> 但后续 **build 失败时仍然 `pytest.skip`**（`test_parity.py:309`、`:392`），
> 这条路径会重演 PP-4 的失效模式。**这是一个待修的口子。**

### 2.4 Rust 测试计数（静态核对）

`grep -r "#\[test\]" core/src/ | wc -l` → **221**，与知识库记录的 221 一致。

**但这是静态计数，不是执行结果。** 本机 `cargo test` 未跑通，
Rust 测试的实际通过状态**未经本轮验证** —— 部署服务器上最近一次
（commit `6351563`）的记录是 178 通过。本轮新增的策略引擎与会计模块
（`strategy.rs` 6 + `ffi_strategy.rs` 3 + `accounting.rs` 6 + `ffi_accounting.rs` 4
= 19 个）的**实际执行结果尚未在任何环境确认**。

> **这是本报告最重要的一条待办**：策略引擎刚落地，
> 它的 Rust 单元测试（19 个）还没在任何机器上跑过。

### 2.5 故障注入

```bash
./target/release/fault_report    # 合成 fixture 基线
```

```
scenario                      detected  silent_err    recovery_ns  final_state
passed 10/10, silent errors 0, undetected 0
```

✅ **10/10 通过，0 静默错误，0 未检测，退出码 0。**

---

## 3. 本轮新发现的缺陷：FFI-1

### 3.1 现象

用策略运行时喂一个**畸形数量**（`"1.7000000000000002"`，16 位小数，
超出 1e-8 标度的 8 位），核心正确拒绝了它，但**错误消息带着垃圾字节**：

```
applying the diff failed: a 'b' quantity could not be read(�^��4�44r+
```

### 3.2 复现与量化

同一段代码、同一个输入，连跑 12 次：

| 结果 | 次数 |
|---|---:|
| 消息干净 | 4 / 12 |
| 消息尾部多出 1 个 NUL 或垃圾字节 | 8 / 12 |

**不确定性本身就是线索** —— 格式错误不会时好时坏，
**越界读才会**。

### 3.3 根因

`core/src/ffi.rs:746-754`：

```rust
pub extern "C" fn lh_last_error() -> *const c_char {
    LAST_ERROR.with(|slot| {
        let message = slot.borrow();
        if message.is_empty() {
            return std::ptr::null();
        }
        message.as_ptr() as *const c_char   // ← Rust String 没有结尾 NUL
    })
}
```

`py/lianghua/core_ffi.py:225`：

```python
lib.lh_last_error.restype = ctypes.c_char_p
```

**Rust 的 `String` 不保证结尾有 NUL**，而 `ctypes.c_char_p` 会**一直扫到
第一个零字节**才停。那个零字节不在消息里 —— 它在堆上的别处。
于是：

- 消息被正确读出（后面紧挨着 NUL）→ 看起来正常
- 后面不是 NUL → **继续往堆里扫**，读出任意字节

这是**无界的越界读**，不只是"消息多了几个字符"。

### 3.4 影响面

| 项 | 说明 |
|---|---|
| 触发路径 | **每一次** FFI 错误上报 |
| 后果 | 错误消息可能包含堆上的任意字节；理论上可越过堆分配边界 |
| 涉及调用点 | `core_ffi.py` 的 `_raise_on_error`（第 469 行）与 `CoreAccounting.apply_fill`（第 1037 行） |
| 静默性 | **高** —— 消息仍然"像一条错误消息"，不会被当成成功 |

### 3.5 为什么既有测试没抓到

FFI 测试断言的是**错误码**和**是否抛异常**，不是**消息文本**。
一个只检查「抛异常了」的测试，看不出异常里的文本是错的。

> **这正是本项目反复遇到的那一类**：
> 「缺失的检查比错误的检查更危险 —— 错误的检查至少会让某个测试失败，
> 缺失的检查永远不会失败。」
> 这里的缺失是：**没有任何测试断言过错误消息的内容**。

### 3.6 修法方向

**核心必须返回 NUL 结尾的字符串，或者边界必须带上长度。**

推荐后者，因为**它与边界已有的规则一致**：输出用
**JSON 缓冲区 + 显式长度**（`LhBuffer { data, len }`），
而不是裸指针指向 Rust 拥有的内存。
现在的 `lh_last_error` 是整个边界里**唯一**破例的返回方式 ——
它应该和其他输出统一。

> ABI 版本需要考虑：`lh_last_error` 的签名若改变，
> `EXPECTED_ABI_VERSION` 必须递增，否则**过期共享库不会被发现**。
> 这一点边界规则里已经写明（ADR-0005「ABI 版本必须校验」）。

### 3.7 状态

**未修复。** 本轮只做了定位与量化，未改动代码。

---

## 4. 策略引擎：当前状态

### 4.1 已实现并验证

| 能力 | 证据 |
|---|---|
| 策略只拿到只读快照 | `test_the_strategy_is_handed_a_snapshot_and_nothing_else` |
| **物理上**够不到未来数据 | `test_a_strategy_cannot_reach_the_future`（作弊策略拿不到未来价） |
| 成交发生在决策**之后一帧** | `test_a_fill_happens_after_the_decision_not_before` |
| 失效簿上的意图被丢弃 | `test_an_intent_on_a_book_that_is_not_tradable_is_dropped` |
| 风控不可绕过 | `test_the_risk_gate_cannot_be_bypassed` |
| 确定性 | `test_the_same_recording_gives_the_same_report` |
| 控制用例 | `always_buy` 必成交、`never_trade` 必不成交 |

### 4.2 真实数据结果（部署服务器，真实币安录制）

| 策略 | 决策 | 意图 | 成交 | 未成交 | 持仓 | 策略耗时 p50 |
|---|---:|---:|---:|---:|---:|---:|
| `always_buy`（控制） | 38 | 38 | 36 | 0 | 36 BTC | 13.9 µs |
| `never_trade`（控制） | 38 | 0 | 0 | 0 | 0 | 7.8 µs |
| `market_maker` | 38 | 37 | 2 | 34 | -2 BTC | 14.0 µs |
| `momentum` | 38 | 11 | 11 | 0 | 9 BTC | 9.0 µs |

**这些数字说明框架，不说明策略盈利。** 样本量只有 37 帧 ——
**p99.9 没有意义**（37 个样本的 p99.9 就是最大值）。

### 4.3 本轮的一个附带发现：核心拒绝畸形数量是对的

喂 `"1.7000000000000002"` 时核心报「数量读不出来」并**拒绝了**整个增量。
查 `core/src/scale.rs:95-99`：超过标度位数的小数**一律拒绝，不截断**。

**这是正确的防御行为**，与 SC-1（`"0E-8"` → 8 BTC）修的是同一类问题：
畸形数字必须是错误，从畸形字符串里读出**另一个数**比拒绝它更糟。

> 附带说明：这个发现是本轮 FFI-1 审计的**副产品** —— 没有 FFI-1，
> 就没有这条畸形输入，也就看不到核心的这条防护是对的。

---

## 5. 明确的缺口

| # | 缺口 | 优先级 | 状态 |
|---|---|---|---|
| 1 | **FFI-1：`lh_last_error` 越界读** | **P0** | ✅ **已修并复验**（2026-11-20） |
| 2 | 策略引擎 + 会计的 **19 个 Rust 测试从未在任何环境执行过** | **P0** | ❌ **仍未验证 —— 必须上服务器** |
| 3 | parity 测试 build 失败 / 二进制缺失时仍 `skip`（重演 PP-4 模式） | P0 | 🟡 **修了一半**：二进制缺失已改 `fail`；**build 失败仍 skip** |
| 4 | 本机 `cargo test` 跑不通（缺 `dlltool` + `as.exe`） | P1 | 环境缺口（原因已定位） |
| 5 | 3 个 Python skip 依赖真实录制数据（`data/recordings/` 不入库） | P1 | **合法 skip**，待服务器验证 |
| 6 | 执行网关本身**尚未暴露**给 Python（下单、超时、对账） | P1 | 未做 |
| 7 | 跨语言错误传递仍是**字符串**，不是结构化错误码枚举 | P2 | 未做 |
| 8 | Prometheus / Grafana 未接入 | P2 | 未做 |
| 9 | 跨端点一致性验证（ADR-0003 风险 R1） | P1 | 未做 |
| 10 | 合规意见与交易所准入 | — | **仍未取得** |

---

## 6. 下一步（按优先级）

1. **在部署服务器跑一次完整 `cargo test`**，确认 221 个 Rust 测试
   （特别是策略引擎与会计的 19 个）实际通过。
   **这是当前唯一挡在"P1 可以收口"前面的东西。**
2. **把 parity 测试的 build 失败从 `skip` 改成 `fail`** ——
   二进制缺失那条已改（§0.1），build 失败那条还剩，会重演 PP-4 模式。
3. **补 S7**：真实数据回测报告 + 周报（§4.2 的数字来自部署服务器，
   需要用最新代码重跑一次）。
4. **执行网关暴露给 Python**（缺口 6）—— 让策略能真正下单，
   而不只是产出意图。

---

## 7. 与此前报告的关系

本报告**不覆盖**也不修改 Baseline V1 的任何性能指标，
也**不修改** W48 故障注入报告的 10/10 结论。
本报告新增的是：**策略引擎的落地状态**、**本机可复现的构建/测试路径**，
以及 **FFI 错误路径上的一个新缺陷**。

2026-11-20 复核新增：**FFI-1 的独立复验**、**Windows `.exe` 路径缺陷**
（6 个 parity 测试曾从未真正比对）、以及本机可复现的构建/测试命令。
