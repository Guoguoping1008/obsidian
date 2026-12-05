---
type: weekly-report
project: LiangHua001
owner: 玄穹 CEO (orchestrator)
period: 2026-12-01 ~ 2026-12-07 (W53)
generated: 2026-12-05
status: v1
tags: [weekly-report, lianghua001, ffi-panic-guard, e2e-check-honesty, venue-recheck, testnet-credentials]
---

# LiangHua001 周报 · W53(2026-12-01 ~ 2026-12-07)

> 本期两件事：**修掉两个真实缺陷**（都在边界上），**重新核实交易所通道的现状**。
>
> 数字全部来自 2026-12-05 在部署服务器 `49.51.51.52` 的实测输出。
> 没有实测到的项一律写「未测量」，不写估计值。

---

## 0. 一页纸 TL;DR

| 项 | W52 状态 | **本期实测(2026-12-05)** | 判定 |
|---|---|---|---|
| Rust 测试 | 267 passed | 🟢 **272 passed / 0 failed**（+5 条新增守卫测试） | 已推进 |
| Python 测试（服务器） | 310 passed | 🟢 **322 passed / 0 skipped**（+12 条 e2e 检查测试） | 已推进 |
| Python 测试（本机） | — | 🟡 **319 passed / 3 skipped**（3 个 skip = 录制不在本机，按设计） | 正常差异 |
| 故障注入 | 10/10，exit 0 | 🟢 **exit 0**，无退化 | 保持 |
| FFI panic 保护 | 部分导出有 | 🔴 → 🟢 **76 个导出 72 个受保护**，4 个按设计豁免 | **本期修复** |
| 副本漂移 | 5 份 `guarded` 各写各的 | 🔴 → 🟢 **合并为一份**（行为差异一并合并） | **本期修复** |
| e2e 检查的 settle 步骤 | 无条件报 PASS | 🔴 → 🟢 **按实际状态报告** | **本期修复** |
| 交易所通道 | 记为「唯一可用 testnet」 | 🟡 **仍然可用，但技能记录里「未部署」的判断已过时** | 已更正 |
| 真实下单 | 未执行 | ⬜ **未执行 —— 缺 testnet 凭证** | 阻塞 |

---

## 1. 缺陷修复 1：panic 不得穿过 FFI 边界

### 现象

M4 独立审核（只读取证）报 FAIL：**84 个 `extern "C"` 导出里 46 个没有 `catch_unwind` 保护**，
其中 6 个会调用核心或解析外部输入，包含下单路径 `lh_execution_submit`。

我用自己的脚本重算（用括号配对取函数体，不用 awk 的 `^}` 判定），得出口径一致：
**39 个无保护，其中 17 个直接操作核心状态**。数字差异来自 M4 的 awk 误判，它自己也在报告里重算并说明了。

### 根因不是疏忽，是结构性的

```rust
fn guarded<F: FnOnce() -> c_int>(f: F) -> c_int { ... }
```

守卫**返回 `c_int`**。于是：

- 返回 `c_int` 的导出 → 能包
- 返回 `LhBuffer`（缓冲区）的导出 → **用不了这个守卫**
- 返回 `i64` / `bool`（值）的导出 → **也用不了**

那 27 个导出不是"忘了包"，是**根本没有可用的包装器**。

### 修法

按返回类型分三份守卫，全部放在 `core/src/ffi.rs`：

```rust
pub(crate) fn guarded<F: FnOnce() -> c_int>(f: F) -> c_int
pub(crate) fn guarded_buffer<F: FnOnce() -> LhBuffer>(f: F) -> LhBuffer
pub(crate) fn guarded_value<T: Default, F: FnOnce() -> T>(f: F) -> T
```

**4 个按设计豁免**（不是漏包）：

| 导出 | 为什么不能包 |
|---|---|
| `lh_last_error` | 它读错误槽；包了会把要返回的那条消息清掉 |
| `lh_last_error_code` | 同上 |
| `lh_restart_last_error_code` | 同上 |
| `lh_abi_version` | 返回常量 |

### 副本漂移 —— 比缺守卫更隐蔽的问题

`guarded` 在 **5 个 ffi 文件里各有一份拷贝**，而且**行为已经漂移**：
`ffi.rs` 那份在成功后清错误槽，其余 4 份不清。
→ 同一个调用「有没有留下旧消息」取决于它写在哪个文件里。

合并为一份时**必须连行为差异一起合并**，不是只删重复代码。

### 「空结果」不等于「成功」

守卫第一版写成「返回空缓冲区 → 说明成功 → 清错误槽」。**两个既有测试当场抓住**：

调用方传了畸形输入 → 得到空缓冲区 **+ 一条说明为什么的消息**，
而守卫把那条消息当陈旧消息清掉了 → 调用方只剩一个空结果，**没有任何解释**。

改为：**只有错误码仍是 `Ok` 才清槽**。

```rust
if last_error_code() == CoreErrorCode::Ok { clear_error(); }
```

> 通用判据：**「结果为空」和「没有失败」不是同义词。**
> 用错误码判断，不要用返回值形状判断。

### 「改坏就红」实测

被守卫保护的导出**当下没有能触发 panic 的输入**（核心里没有除法 / unwrap / panic! / 越界索引），
所以一个悄悄不再 catch 的守卫**不会让任何测试变红**。

因此新增 5 条**直接测守卫本身**的测试，并做了破坏性验证：

```
把 guarded_buffer 的 catch_unwind 去掉
  → test result: FAILED. 271 passed; 1 failed
    ffi::tests::a_panic_in_a_buffer_export_is_caught_and_reported ... FAILED
还原
  → test result: ok. 272 passed; 0 failed
```

**改坏就红才算数。**

---

## 2. 缺陷修复 2：检查步骤不能为没发生的事报 PASS

### 现象

M4 审核报的第 2 条产品缺陷：e2e 交易检查里有一步叫 `the order settles`，
**无条件报 PASS**。

### 为什么这是个真问题

订单是**挂在市场外面**的（`_price_away_from`，故意不穿价差），本就不该成交。
`wait_for_order` 超时**返回最后看到的状态**而不是抛异常，
所以「还在 working」作为一个**普通返回值**到达了步骤 —— 步骤却说它已成交。

`reconcile()` 后面确实兜住了同一个状态（所以整个检查仍会失败），
但**那一行本身是读者会照着行动的假话**。「订单已成交」正是有人会据此行动的那句话。

### 顺带发现：这份脚本原本零测试

`binance_check.py` 走完整条交易路径，但路径需要凭证，所以**它的每一步都没被任何测试执行过**。
报告本身在跑，但没人验证过报告。

用假交易所（fake venue）补了 **12 条测试**。假交易所不能证明币安是否部署了某个端点，
但能证明**报告自己的逻辑**是对的。

破坏性验证同样做了：

```
放回无条件 PASS
  → 2 failed, 10 passed
    test_an_order_that_is_still_working_is_not_reported_as_settled ... FAILED
    test_a_partially_filled_order_is_not_reported_as_settled ... FAILED
还原
  → 12 passed
```

并且有**对照组**：成交的单子仍要报 PASS，整个检查仍要能 come out OK。
**一个永远失败的检查不是检查。**

---

## 3. 交易所通道复核：技能记录已过时

### 现象

技能里记着「币安合约测试网未部署 `/fapi/v1/account` 与 `/fapi/v1/balance`」，
以及「WS 握手不响应」。本期复核发现**部分判断需要更正**。

### 2026-12-05 实测（部署服务器，`https://testnet.binancefuture.com`，**无 `/api` 前缀**）

| 端点 | HTTP | 响应 | 判读 |
|---|---|---|---|
| `fapi/v1/time` | **200** | `{"serverTime":1796482382490}` | ✅ 活的 |
| `fapi/v1/ping` | **200** | `{}` | ✅ |
| `fapi/v1/exchangeInfo` | **200** | 完整交易所信息（含 `futuresType: U_MARGINED`） | ✅ **比记录的强** |
| `fapi/v1/ticker/price?symbol=BTCUSDT` | **200** | `{"price":"43075.60",...}` | ✅ 真实价格 |
| `fapi/v1/openOrders` | **401** | `{"code":-2014,"msg":"API-key format invalid."}` | ✅ **端点存在，只差合法 key** |
| `fapi/v1/depth?symbol=BTCUSDT&limit=3` | 400 | `{"code":-4021,"msg":"3 is not valid depth limit"}` | ✅ 端点存在（参数非法） |
| `fapi/v1/account` | 404 | `{"code":-5000,"msg":"Path ... is invalid"}` | ❌ 确实未部署 |

**`-2014`（key 格式无效）与 `-2015`（key 被拒）的区别**是本期最重要的读数：
`-2014` 说明**请求已经到达业务逻辑并被处理**，只要给一个合法格式的 key 就能通；
`-2015` 才是 key 本身有问题。

### 一个容易踩的路径坑

| 路径 | 结果 |
|---|---|
| `https://testnet.binancefuture.com/fapi/v1/time` | **200** |
| `https://testnet.binancefuture.com/api/fapi/v1/time` | **301** → 跳到 `demo.binance.com` 网页界面 |

带 `/api` 前缀会 301 到 demo 站的**网页**（返回 202 反爬页），不是 API。
代码里的 `BINANCE_FUTURES_TESTNET_BASE = "https://testnet.binancefuture.com"` **不带 `/api`，是对的**。

### 主域与镜像对照（同期实测）

| 域名 | 结果 |
|---|---|
| `api.binance.com/fapi/v1/*` | **451**（平台资格策略，非 IP 问题 —— ADR-0006 已更正 ADR-0003 的归因） |
| `demo-fapi.binance.com/fapi/v1/time` | **451** |
| `testnet.binance.vision/api/v3/time` | **451** |
| `data-api.binance.vision/api/v3/time` | 200（现货镜像仍可用） |

---

## 4. 性能实测（服务器，synthetic 负载）

`exec_bench`，1000 笔订单提交打在 501 帧重放录制上：

| stage | p50 (µs) | p99 (µs) | p99.9 (µs) | max (µs) | n | errors |
|---|---:|---:|---:|---:|---:|---:|
| `execution.signal_to_risk` | 0.230 | 0.339 | 0.960 | 0.960 | 1000 | 0 |
| `execution.risk_to_gateway` | 1.040 | 5.379 | **65.888** | 65.888 | 900 | 100 |
| `execution.gateway_to_mock_ack` | 0.859 | 4.230 | 9.040 | 9.040 | 900 | 0 |
| `execution.fill_to_position` | 0.000 | 0.230 | 0.870 | 0.870 | 900 | 0 |
| `execution.mock_fill_to_report` | 0.000 | 0.230 | 0.870 | 0.870 | 900 | 0 |

**样本自洽**：1000 笔提交 → 100 笔被风控拒（`MaxOrderQty`）→ 900 笔进网关。

**`risk_to_gateway` 的 p99.9 = 65.888 µs 必须带上下文读**：
这个 stage 的样本里**混着 100 次被拒的单子**（errors=100）。
拒绝路径要走完整的 `RiskDecision::Reject` 分支并记录一次 bench error，
与放行路径不是同一条代码路径。所以这个 p99.9 **不是单一路径的尾延迟**，
不能直接和「热路径 p99 < 1ms」的工程目标比 —— 它是**混合分布**。
把混合分布当成单路径指标报出去，本身就是一次错误的口径。

**热路径实测**（criterion，`cargo bench --features c-abi`）：

| 基准 | time |
|---|---|
| `order_book/apply_diff_1_level` | 48.17 – 48.45 ns |
| `market_data/parse_depth_diff_20x20` | 11.77 – 11.87 µs |
| `order_book/quote_top20` | 85.92 – 87.27 ns |

---

## 5. 明确的缺口

| # | 缺口 | 优先级 | 状态 |
|---|---|---|---|
| 1 | **真实下单未执行** —— 缺 `BINANCE_FUTURES_TESTNET_KEY` / `SECRET`，端点已实测可达（`-2014`） | **P0** | 🔴 **阻塞，需 CEO 提供凭证** |
| 2 | `risk_to_gateway` 的 p99.9 是混合分布（100 次拒绝混入），**没有单路径尾延迟基线** | P1 | 🟡 本期首次量化，未拆开 |
| 3 | `market_data/parse_depth_diff_20x20` 11.8 µs 是热路径最大成本（比订单簿贵 ~200×），**SBE 迁移的触发条件仍未成立** | P1 | 🟢 已记录，暂不动 |
| 4 | 币安 **WS** 行情通道本期**未测**（只测了 REST） | P1 | ⬜ 未测量 |
| 5 | 接收延迟 / 策略计算延迟 **未测量**（无真实行情流下的端到端数字） | P2 | ⬜ 未测量 |

> **未测量的项不写数字。** 上表第 4、5 项在本期报告里保持空白，
> 不因为「上次有数据」或「理论上应该差不多」而填一个估计值。

---

## 6. 下一步（W54）

1. **拿到 testnet 凭证**，跑一次真实下单闭环 —— 这是当前唯一的 P0，且技术上已无阻碍（端点已实测可达）。
2. **拆开 `risk_to_gateway` 的尾延迟**：把放行路径与拒绝路径分别统计，给出单路径 p99.9。
3. **补测 WS 行情通道**，确认 `data-stream.binance.vision` 的深度流在服务器上仍可用。
4. **把 `liquidation` / 强平路径接进风控**（本期复核时发现该模块仍缺失）。

---

## 附：本期提交

```
1af8f88 fix: a step must not report PASS for something that did not happen
1d2d35d fix: a panic must not cross the FFI boundary
5e17c8c docs: the week's report, on the venue that turned out to be reachable
83aab37 feat: the end-to-end trading check, pointed at the futures testnet
50ec2a2 feat: the Binance futures testnet is reachable, so the trading adapter points at Binance
fb6ef87 docs: ADR-0006, the venue selection measured rather than assumed
0f3ba83 fix: a capability that does not carry weight should not be on the boundary
8816782 feat: the recovery path is reachable from Python
dfc2ec6 feat: the research needs a recording it can actually split
dd34d85 fix: the maker was charged the taker's fee, and the sync ate the recording
02b9c62 feat: structured error codes on the C ABI boundary
```

> W53 覆盖 **2026-12-01 ~ 2026-12-07**，但本期提交集中在 12-03 ~ 12-05。
> 12-01 ~ 12-02 的工作已记在 W51 / W52 两份报告里，本期不重复计入。
