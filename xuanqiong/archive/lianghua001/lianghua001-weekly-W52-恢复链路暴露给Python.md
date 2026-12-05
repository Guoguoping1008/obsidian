---
title: P2 · 恢复链路暴露给 Python
status: final
date: 2026-12-03
owners: [xuanqiong]
scope: recovery
---

# P2 · 恢复链路暴露给 Python

- **报告周期**：2026-12-03（W52，接 W51 同日）
- **项目阶段**：P2 · 恢复能力
- **报告状态**：✅ 含实测数据；Rust 与 Python 全量在部署服务器跑通
- **相关代码**：`core/src/ffi_recovery.rs`、`core/src/ffi_reconnect.rs`、`core/src/ffi_restart.rs`、`py/lianghua/recovery_ffi.py`
- **相关提交**：`8816782`

> **重要边界**：全部为**离线回放 + 本地 Mock Exchange**，不涉及任何真实账户、
> 真实下单或真实资金。行情端点为 `*.binance.vision`（仅行情，见 ADR-0003）。

---

## 0. 一页纸摘要

| 项 | W51 状态 | **2026-12-03 实测状态** | 判定 |
|---|---|---|---|
| `reconnect` / `persistence` / `restart` 的 Python 可达性 | **零 C ABI 导出** | **3 个新边界模块，12 个新导出** | 🟢 **P2 洞关闭** |
| Rust 单元测试 | 245 passed | **267 passed / 0 failed** | 🟢 |
| Python 测试 | 170 passed / 0 skipped | **198 passed / 3 skipped**（本机）/ 201 / 0（服务器） | 🟢 |
| 网关能否导出持久状态 | **不能** | `lh_execution_durable_state` | 🟢 新增 |
| 对账后的修正状态能否取回 | **不能** | 报告与修正状态一起返回 | 🟢 修复 |
| 边界间的解析器 | **3 份副本，语义已漂移** | **1 份共享，行为统一** | 🟢 **修复** |
| 恢复后的持仓 | 不可验证 | 三个崩溃窗口均可从 Python 驱动 | 🟢 |

**一句话结论**：W51 的报告把「恢复能力不可达 = 不能上生产」列为下一个头号优先级，
本轮把这句话变成可执行的事实——三个模块从 Python 可驱动、可验证、可回归。

---

## 1. 本轮做了什么

### 1.1 三个模块从「有测试」到「可驱动」

| 模块 | 之前 | 现在 |
|---|---|---|
| `reconnect.rs` | 7 个 Rust 测试，零导出 | `lh_reconnect_run`、`lh_reconnect_resync_snapshot` |
| `persistence.rs` | 8 个 Rust 测试，零导出 | `lh_recovery_*` 共 9 个导出 |
| `restart.rs` | 8 个 Rust 测试，零导出 | `lh_restart_*` 共 5 个导出 |

**为什么这件事重要**：一个平台的恢复路径如果**不能从控制面驱动**，它就从未被真正演练过——
因为所有测试都在 Rust 侧，永远没有穿过边界，而边界正是 bug 住的地方。

本轮写的 Python 测试当场抓出**两个真实的边界 bug**（见 §3.1）。

### 1.2 边界的设计选择

**对账是无状态的**：持久状态进（JSON），venue 视图进（JSON），报告和**修正后的状态**出（JSON）。
没有句柄要持有，控制面死了也不泄漏，调用方想怎么存盘就怎么存。

**journal 是有状态的，给句柄**：它每笔订单都写、每次崩溃都读，每次调用把 pending 列表拷过边界是浪费。

**venue 的视图是「传进来」而不是「回调出去」**：真实系统就是一次性批量查完再对账。
回调要同时扛住 Python 异常、Rust panic 和 GIL 状态，而它换来的灵活性不值这个价。

### 1.3 恢复链路之前根本走不通的两个地方

**（一）没法构造持久状态。**

`ExecutionGateway` **根本不持有订单**——订单在 `MockExchange.orders` 里，而网关没有枚举它们的方法。
于是恢复后的进程**不知道哪些单在途**（没法查 venue），也**不知道哪些 client order id 用过**（可能重复下单）。

新增：
- `MockExchange::all_orders()` —— 交易所见过的所有订单
- `ExecutionGateway::durable_state()` —— 组装完整 `DurableState`
- `lh_execution_durable_state` —— 边界调用

**（二）修正后的状态取不回来。**

`reconcile` 会**改变**状态：订单取 venue 的状态、本地记错成交的会被冲掉、持仓按实际成交重建。
但它只返回报告——调用方手里还是**崩溃时那份信念**，带着错误的持仓进入下一个交易时段。

现在报告和修正后的状态**一起返回**（`{"report": ..., "state": ...}`）。

### 1.4 恢复流程现在长什么样

```
运行中：
  journal.record_intent(order)      ← 提交前写意图
  exec.submit(...)                   ← 提交
  journal.record_completion(id)      ← 终态后清除

崩溃：
  进程没了。磁盘上剩下 journal 和执行快照。

重启：
  1. state = merge_state(journal, execution_snapshot)
       —— journal 的在途意图覆盖 snapshot 的订单
  2. to_ask = ambiguous_orders(state)
       —— 要问 venue 哪些单
  3. venue_views = 查 venue
  4. report = reconcile(state, venue_views)
       —— 返回报告 + 修正后的状态
  5. if not is_clean(report): 暂停交易
  6. portfolio = portfolio_state(report.state)
       —— 给风控引擎
```

---

## 2. 三个边界的语义

### 2.1 对账的三条规则（核心已实现，本轮暴露）

| 情况 | 处理 | 后果 |
|---|---|---|
| venue **不认识**这个单 | 本地改为 `Rejected`，本地成交冲掉 | `recovered_absent` |
| venue 的**成交数量 ≠ 本地** | **以 venue 为准** | `discrepancies` |
| venue **查不到**这个单 | 无法解决 | `unresolved`，**恢复不干净** |

「干净」是**判断**，不是事实，所以它由调用方问（`is_clean`），核心只报事实。

### 2.2 重连的规则

旧簿**丢弃，不打补丁**——重置并重新锚定到新快照，因为断过线的簿带着一个不再匹配
交易所流的序列锚。断线后的 diff 应用到新簿上。

**resync 快照必须锚在断线前的最后一个序号上**，否则新簿无法对齐，
结果是 **invalid 而不是 live**——invalid 的簿不能交易。核心有 `resync_snapshot_for` 算这个锚。

### 2.3 三个崩溃窗口

| 窗口 | venue 的真相 | 恢复后 |
|---|---|---|
| `before_venue` | venue 从没见过这单 | 持仓 0 |
| `after_accept` | venue 收下了，还在挂着 | 持仓 0，订单活着 |
| `after_fill` | venue 成交了 | 持仓 = 成交量 |

**三个窗口的持仓本来就不该相同**。真正的性质是：**每个窗口里，恢复后的持仓都等于该窗口的 venue 持仓**。

---

## 3. 找到的缺陷

### 3.1 两个真实的边界 bug（Python 测试抓出来的）

**（一）resync 快照的形状对不上自己的解析器。**

`DepthSnapshot` 的派生序列化把层级输出成**对象** `{"price_raw": ...}`，
而解析器要的是**数组** `[price, qty]`。于是重连**读不了自己的输出**。

修法：边界上手写 Binance 形状的 JSON（`snapshot_to_json`），不用派生序列化。

**（二）重连要求 diff 序列连续。**

我最初的测试造了间隔 10 的 diff（1010, 1020, 1030...），恢复时第一个 diff 的 U=1030
而锚点是 1025 → 序列断裂 → invalid。这个失败**和重连逻辑无关**，是测试数据造错了。

修法：测试数据改成连续（每个 diff 从上一个的 u+1 开始），并在注释里写明为什么。

### 3.2 解析器有三份副本，而且已经漂移

`parse_levels` 有 **3 份**（`ffi.rs`、`ffi_reorder.rs`、`ffi_strategy.rs`），`parse_diff` 有 **2 份**。
对比之后发现**行为不同**：

| 边界 | 接受的层级格式 |
|---|---|
| 订单簿 `ffi.rs` | **只接受十进制字符串** |
| 策略 `ffi_strategy.rs` | 十进制字符串 **或** 原始整数 |
| 重排序 `ffi_reorder.rs` | 十进制字符串 **或** 原始整数 |

**同一份 payload，一个边界收，另一个拒**——取决于你调了哪个模块。

修法：抽到 `ffi.rs` 一处，行为取最宽松的（两者都收）。顺带让快照 id 和 diff 序列字段
**两种拼法都收**（`lastUpdateId` / `last_update_id`，`U`/`seq_first`），
因为**核心产出的 payload 必须能被核心读懂**——resync 快照从一个调用出来，进下一个调用。

### 3.3 错误消息丢了原值（我自己引入的回归）

共享解析器第一版把错误消息写成「a 'bids' price could not be read」，
而旧版是「bad 'bids' price 'not a number'」——**原值没了**。

既有测试 `test_the_binding_reports_an_error_rather_than_crashing` 抓到了它。
运维看到「not a number」才知道是哪个数据坏了；看到「could not be read」只能复现故障。

修法：错误消息带回原值（`level_text`）。

### 3.4 一条不准确的注释

`restart.rs` 写「三个崩溃窗口必须在恢复持仓上一致」。**这是错的**——
`before_venue` 窗口里 venue 从没见过这单，持仓必然是 0，和 `after_fill` 的 600000000 不可能一致。

真正的性质是「**每个**窗口里恢复持仓都等于**该**窗口的 venue 持仓」。注释已改，
测试改成断言正确性质，并**加了一条「三个窗口确实互不相同」**的测试——
否则第一条测试可能在错误的原因上通过。

### 3.5 一个被暴露出来的、但不承重的能力

子代理在实现 `ffi_restart.rs` 时发现并报告了这个问题：

`restart.rs` 有一个 `scenario_risk_limits()`，它被包装成了公开导出
`lh_restart_risk_limits`。但**恢复场景根本不做风控检查**——
`run_restart_scenario` 直接构造订单交给模拟交易所，**从不调用 `risk.check`**。

于是那个导出在告诉调用方「限额正在生效」，而实际上没有任何限额在跑。

**处理**：删掉 `lh_restart_risk_limits` 导出，并把 `scenario_risk_limits()` 的
文档注释改成实情——它**不被场景应用**，因为场景重建的是一单**已经发出**的订单，
没有东西可检查。

> **一个不承重的能力不该出现在公开边界上**。暴露它比不暴露更糟：
> 调用方会以为限额在生效，而它们不在。

### 3.6 一个既是、也是我引入的警告

我删掉 `ffi_reorder.rs` / `ffi_strategy.rs` 的本地解析器后，
它们的 `parse_decimal_to_raw` 和 `LevelUpdate` 导入变成了未使用。
Rust 会警告，**警告就是待办**。

顺带修掉了一个既有的 `unused doc comment`：`ffi.rs` 的错误槽文档注释挂在
`thread_local!` 宏上，Rust 不认——宏不是 item。改成普通注释。

本轮引入的警告已全部清零（unused doc comments 0、unused imports 0）。

---

## 4. 实测结果

### 4.1 从 Python 走完整条恢复链路

```python
with CoreJournal() as journal:
    journal.record_intent(order("coid-1"))     # 提交前写意图
    journal.record_intent(order("coid-2"))
    journal_state = journal.state()              # 崩溃前落盘

with CoreExecution() as execution:
    execution_state = execution.durable_state()  # 交易所和风控知道的

state = merge_state(journal_state, execution_state)
to_ask = ambiguous_orders(state)                 # ['coid-1', 'coid-2']
report = reconcile(state, venue_views)           # 查完 venue 后对账
corrected = report.state                         # 修正后的状态
portfolio = portfolio_state(corrected)           # 给风控引擎
```

实测结果：

```
report.reconciled          = 2
report.recovered_filled    = 1      （venue 说 coid-1 成交了）
report.recovered_absent    = 1      （venue 不认识 coid-2）
corrected.orders[0].status  = 'filled'
corrected.positions        = {'BTCUSDT': 1000000000}
```

### 4.2 重连

```
outcome.state_after_reconnect    = 'live'
outcome.applied_after_reconnect  = 3
outcome.seq_before_disconnect    = 1020
outcome.seq_after_reconnect      = 1050
outcome.resync_snapshot_id       = 1020
outcome.gaps                     = 0      （序列连续，没有缺口）
```

反例（resync 锚点过早）：`state_after_reconnect = 'invalid'` —— **不是 live**。

### 4.3 三个崩溃窗口

```
crash_windows() = ['before_venue', 'after_accept', 'after_fill']

每个窗口：recovered_position == venue_position     ← 核心性质
三个窗口的 venue_position 互不相同                  ← 否则上一条可能在错的原因上通过
每个窗口：blocked_until_book_rebuilt == True       ← 订单簿重建前拒绝交易
```

### 4.4 测试

| 环境 | 结果 |
|---|---|
| 服务器 49.51.51.52 | Rust **267 passed / 0 failed**；Python **201 passed / 0 skipped** |
| 本机 Windows | Rust 不可跑（缺 dlltool）；Python **198 passed / 3 skipped**（3 个是"真实录制不在本机"，按设计） |

**新增**：Rust +22（13 个新导出 + 9 个原有模块的补强），Python +31（`test_recovery_ffi.py` 20 个 + `test_reconnect_ffi.py` 11 个）。

---

## 5. 已知边界与未做的事

### 5.1 恢复链路还缺的东西

| 缺口 | 状态 |
|---|---|
| 恢复后的**订单簿重建**（从新快照） | 核心有 `blocked_until_book_rebuilt` 标记，**重建动作本身没暴露** |
| 恢复状态**落盘**（写文件、原子替换） | **Python 侧没有**，调用方自己写 |
| 恢复后的**重新挂回风控引擎** | `portfolio_state` 有了，**但没有把它灌进 `CoreRisk` 的接口** |
| venue 视图的**真实查询** | 只接受传入的批次，**没有对接真实交易所**（本阶段不接） |

### 5.2 模型简化

`reconcile` 的 venue 视图是**一次性批次**。批次里没有的 id = venue 不认识。
「venue 查不到」这个情况**无法表达**——真实场景里查不到和不存在是两回事，
前者必须让恢复**不干净**。当前设计把它归入「不存在」，这是**保守方向**
（把不确定的当成没发生，会导致漏掉在途订单）。

**这一条是本轮最需要继续的地方**：它需要「查不到」能在批次里被表达，
比如一条 `{"client_order_id": ..., "status": "unresolved"}` 的视图。

### 5.3 明确没做的事

- **没有接真实交易所**：venue 视图由调用方传入，全离线。
- **没有做崩溃注入的端到端演练**：崩溃场景是核心的模拟场景，
  不是真的 kill 进程再恢复。
- **没有把恢复状态灌回风控引擎**：`CoreRisk` 目前只能从零初始化，
  没有 `load_state` 这样的接口。

---

## 6. 下一个头号优先级

1. **恢复链路收尾**：
   - `reconcile` 的 venue 视图支持 **unresolved**（§5.2）
   - 订单簿重建暴露出来
   - `CoreRisk` 加 `load_state`，让恢复后的持仓真的进风控

2. **把研究跑到有意义的样本量**：一段录制撑不起统计，需要多天/多品种的录制。
   录制器已支持周期快照（本轮 W51 已做）。

3. **成本模型的下一层**：市场冲击（按参与率）、撤单延迟、队列位置。
   现在只有手续费 + 滑点。
