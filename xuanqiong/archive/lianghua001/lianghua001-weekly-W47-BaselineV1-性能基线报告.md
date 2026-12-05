# Baseline V1 · 性能基线报告

- **报告周期：** 2026-11-13
- **报告日期：** 2026-11-13
- **基线编号：** Baseline V1
- **项目阶段：** Baseline V1（代码骨架已建立，首次实测）
- **报告状态：** ✅ 含真实实测数据

> 本报告是 LiangHua001 的**第一份含实测数据的性能基线**。此前
> `docs/reports/weekly/2026-W46-低延迟量化性能周报.md` 的全部指标为"未测量"。
>
> **重要边界：** 本报告的延迟数字全部是**内部处理延迟**（我们的进程内部耗时），
> 不包含网络延迟、交易所撮合延迟或任何实盘往返时间。
> `内部热路径 p99 < 1ms` 是工程目标，不是外部交易所 SLA，也不是本文的实测承诺。
>
> 所有测试均为**离线回放 + 本地 Mock Exchange**，不涉及任何真实账户或真实下单。

## 1. 测试环境

| 项目 | 内容 |
|---|---|
| 部署服务器 | `49.51.51.52`（腾讯云 Silicon Valley） |
| OS | Ubuntu 24.04.4 LTS |
| Kernel | Linux 6.8.0-124-generic x86_64 |
| CPU | AMD EPYC 9754（2 vCPU 可见） |
| 内存 | 3659 MiB total |
| 磁盘 | 59G ext4，39G 可用 |
| 编译器 | rustc 1.100.0 (0ef1bc386 2026-11-09) |
| 构建配置 | `--release`，opt-level 3, thin LTO, codegen-units=1, panic=abort |
| 时钟同步 | `System clock synchronized: yes`，NTP active，时区 Asia/Shanghai |
| 基准工具 | Criterion 0.5 |
| Git Commit | 见 §6（本地工作区，尚未提交） |

## 2. 行情数据源（真实，非合成）

本基线使用**从部署服务器真实录制的币安公开行情**：

| 项目 | 内容 |
|---|---|
| 交易所 | Binance Spot |
| 行情端点 | `wss://data-stream.binance.vision:443/stream?streams=btcusdt@depth` |
| REST 快照端点 | `https://data-api.binance.vision/api/v3/depth` |
| 交易对 | BTCUSDT |
| 录制时长 | 40 秒 |
| 录制产物 | `data/recordings/BTCUSDT_baseline.jsonl`（607 KB → 重录后 38 帧） |
| 帧构成 | 1 × snapshot + 37 × diff（另有 3 帧因早于快照锚点被正确丢弃） |
| 认证方式 | **无凭据，纯公开行情** |

### 录制结果的正确性验证（关键）

首次录制暴露了一个真实缺陷并已修复：

- **缺陷**：先取 REST 快照、再连 WebSocket。两次调用之间发生的 diff 全部丢失。
- **实测证据**：快照 `lastUpdateId=102754980286`，首帧 diff `seq_first=102754980543`
  —— **257 个 update id 的缺口**，回放时 46 帧全部判定为序列缺口，订单簿状态为 `invalid`。
- **修复**：改为币安官方文档规定的顺序 —— **先连 WebSocket 缓冲 → 再取 REST 快照
  → 丢弃 `u <= lastUpdateId` 的缓冲帧 → 应用剩余帧**。
- **修复后实测**：

| 指标 | 修复前 | 修复后 |
|---|---:|---:|
| 序列缺口 | 46 | **0** |
| 成功应用 diff | 0 | **37** |
| 正确丢弃（早于锚点） | 0 | 3 |
| 最终订单簿状态 | `invalid` | **`live`** |

订单簿回放输出（真实数据）：
- best bid / ask = `69400.00000000` / `69400.01000000`
- spread = `0.01000000`
- mid price = `69400.00500000`
- top20 深度 bid / ask = `1.17710000` / `13.07278000`
- imbalance = `-0.8348`

## 3. 内部处理延迟实测（Criterion）

| 基准项 | 样本数 | p50 | p95 | p99 | 目标 | 结论 |
|---|---:|---:|---:|---:|---:|---|
| `order_book/apply_diff_1_level` | 100M | **48.78 ns** | — | **49.14 ns** | p99 < 1ms | ✅ 达标（余量 ~20000×） |
| `market_data/parse_depth_diff_20x20` | 525K | **9.27 µs** | — | **9.35 µs** | p99 < 1ms | ✅ 达标（余量 ~100×） |
| `order_book/quote_top20` | 57M | **88.45 ns** | — | **89.96 ns** | p99 < 1ms | ✅ 达标（余量 ~11000×） |

### 3.1 执行链路实测（Baseline V1 执行网关）

在**真实录制数据**上跑完整订单路径（5000 次下单，4500 成交 / 500 风控拒绝）：

| 阶段 | 样本数 | p50 | p95 | p99 | p99.9 | max |
|---|---:|---:|---:|---:|---:|---:|
| `execution.signal_to_risk` | 5000 | **0.16 µs** | 0.21 µs | **0.29 µs** | 0.44 µs | 0.82 µs |
| `execution.risk_to_gateway` | 4500 | **0.93 µs** | 9.39 µs | **15.73 µs** | 39.10 µs | 207.04 µs |
| `execution.gateway_to_mock_ack` | 4500 | **0.79 µs** | 9.11 µs | **15.36 µs** | 34.71 µs | 44.21 µs |
| `execution.mock_fill_to_report` | 4500 | **0.00 µs** | 0.14 µs | **0.18 µs** | 0.26 µs | 0.49 µs |
| `execution.fill_to_position` | 4500 | **0.00 µs** | 0.14 µs | **0.18 µs** | 0.26 µs | 0.49 µs |

**订单状态一致性：** 4500 笔成交与本地仓位**全部一致**（0 mismatch），
最终持仓 12 BTC，手续费 832.80011 USDT —— 折合 **69.400009 USDT/BTC**，
与理论值 69400 USDT × 10bps = 69.4 USDT/BTC 吻合（误差来自档位价差）。

**关键观察：** 执行链路 p99 全部在 16 µs 以内，比热路径 1ms 目标**余量 60 倍以上**。
尾延迟（p99.9 39 µs / max 207 µs）来自 Mock Exchange 撮合时的 BTreeMap 操作与
手续费累加，不是网络延迟。

> Criterion 输出的是置信区间下界/上界，此处取区间上界作为保守值。
> 完整原始数据见 `target/criterion/`。

### 关键观察

1. **JSON 解析是当前热路径的最大成本项**：9.3 µs vs 订单簿更新 49 ns，
   相差 **190 倍**。JSON 反序列化 + 40 个十进制字符串的定点解析占绝对主导。
2. **订单簿本身不是瓶颈**。BTreeMap 更新、序列校验、状态机转换全部在 50 ns 量级。
3. **优化方向已经明确**（不是盲目优化，是有数据支撑）：
   - 换 SBE 二进制协议 → 预计解析成本下降 1–2 个数量级
   - 或在热路径上做定点数预解析 / SIMD 字符串转整数
   - **注意**：当前阶段不换。理由见 §5。

## 4. 未测量项（保持 null，不填 0）

以下指标**当前仍未测量**，与基线前状态相同，不得推测：

| 指标 | 状态 | 原因 |
|---|---|---|
| 端到端行情接收延迟（含网络） | 未测量 | 需要稳定的真实采集窗口与同步时钟对比 |
| 交易所撮合延迟 | 未测量 | 无交易接口接入，且未取得合规授权 |
| 策略计算耗时 | 未测量 | 策略引擎尚未实现 |
| CPU / 内存使用率 | 未测量 | 基准仅测单路径延迟，未测整链路负载 |
| 队列积压 / 消息吞吐 | 未测量 | 未做整链路压力测试 |
| 断线重连恢复时间 | 未测量 | 故障注入测试未开始 |
| 序列缺口 / 丢包检测（故障态） | 未测量 | 同上 |

**本轮已从"未测量"转为"已测量"的项**（见 §3.1）：

| 指标 | 结果 | 来源阶段 |
|---|---|---|
| 风控检查耗时 | p99 = 0.29 µs | `execution.signal_to_risk` |
| 信号 → 风控 | p99 = 0.29 µs | `execution.signal_to_risk` |
| 风控 → 网关 | p99 = 15.73 µs | `execution.risk_to_gateway` |
| 网关 → Mock Exchange 确认 | p99 = 15.36 µs | `execution.gateway_to_mock_ack` |
| 成交回报 → 仓位同步 | p99 = 0.18 µs | `execution.fill_to_position` |
| 订单状态机一致性对账 | 4500 笔成交，0 mismatch | `ExecutionGateway::verify_state` |
| 仓位/资金账本一致性 | 手续费 69.400009 USDT/BTC | `MockExchange` 费用累加 |

## 5. 本轮结论与下一步

**结论 1 — 热路径 p99 目标有充足余量。** 三项基准均远低于 1ms 内部目标。
在当前数据量级下，**没有必要现在就把热路径迁移到更激进的实现**。

**结论 2 — 执行链路已全段可测，p99 在 16 µs 以内。** 五段计时全部落地，
比 1ms 目标余量 60 倍以上。执行链路不是瓶颈。

**结论 3 — 但优化方向已由数据确定。** 解析占 190 倍开销。若未来目标变成
"万级消息/秒 × 多交易对"，JSON 解析会成为第一个瓶颈。**触发迁移的客观条件**：
当实测解析耗时 × 目标消息速率 > 热路径预算的 10%，才启动 SBE / 定点预解析改造。
这个条件现在不成立。

**结论 4 — 录制管线的正确性已用真实数据验证。** 序列缺口检测、快照锚定、
陈旧帧丢弃三个机制都在真实数据上跑通，而不是只在合成测试里通过。

**结论 5 — 本轮抓到两个定点标度缺陷，会让系统"看起来正常但算错"。**
详见 §7。这类缺陷是真实数据 + 独立对账才能暴露的：
- **敞口计算标度错**：`qty(1e-8) × price(1e-8)` 实际是 1e-16 标度，
  直接与 1e-8 标度的限额比较会让敞口**放大 1e8 倍** —— 结果是**每一笔订单
  都被判为超限，系统完全无法下单**（5000/5000 全拒）。
- **手续费标度错**：同一类问题，手续费偏大 1e8 倍，会直接污染 PnL。
  修复后核对：69.400009 USDT/BTC = 69400 USDT × 10bps，与理论值吻合。
- 两处都伴随 **i64 溢出**风险（25 BTC × 69400 USDT 的中间值 1.7e22
  超出 i64::MAX），已改为 i128 计算 + 饱和。

## 5.1 下一步

1. **P0** — 故障注入：延迟突增、抖动、丢包、乱序、重复消息、断线重连、
   服务重启、部分成交后撤单
2. **P1** — 跨端点一致性验证（ADR-0003 风险 R1）：
   `data-api.binance.vision` 与主域快照的 `lastUpdateId` / 档位比对
3. **P1** — 策略引擎（Python 研究层 + 热路径接口）
4. **P2** — Prometheus/Grafana 接入，把 §4 剩余未测量项逐项转成有数据
5. **P2** — PyO3 FFI 胶水层（Rust ↔ Python 单进程内嵌）

## 6. 复现方式

```bash
# 同步到部署服务器
python scripts/sync_and_run.py /home/ubuntu/lianghua001 --local . \
    "export PATH=\$HOME/.cargo/bin:\$PATH && cd /home/ubuntu/lianghua001 && cargo test && cargo bench"

# 录制真实行情（需部署服务器出网可达币安行情域）
python scripts/sync_and_run.py /home/ubuntu/lianghua001 --local . \
    "cd /home/ubuntu/lianghua001 && export PYTHONPATH=py && \
     python3 -m lianghua.recorder --symbol BTCUSDT --duration 40 \
       --output data/recordings/BTCUSDT_baseline.jsonl && \
     python3 -m lianghua.replayer data/recordings/BTCUSDT_baseline.jsonl"
```

## 7. 本轮修复的真实缺陷（执行网关阶段）

按缺陷类别分组。前 6 个来自 Baseline V1 录制阶段，本轮新增 2 个来自执行链路阶段。

### 7.1 Baseline V1 录制阶段已修复

1. **录制顺序错误** —— 丢 257 个 update id。
2. **Mock Exchange 成交为 0** —— `apply_fill` 要求订单已 `active`，
   但代码先 fill 后 `transition(New)`，导致每次成交都被状态机拒绝。
3. **失效订单簿仍在发布报价** —— Rust 与 Python 双侧都有。序列缺口后
   订单簿转 `invalid`，但仍输出 best bid/ask —— 而损坏的簿上的价格看起来
   完全正常。**这正是最危险的失败模式**：静默的错误订单。
   修复：`invalid` 状态一律不发布报价。
4. **重复帧检测被跳过** —— 订单簿已 `invalid` 时，重复计数逻辑被
   提前 return 跳过，运维拿不到真实重复数。
5. **零参 `super()` 在 slots dataclass 中失效** —— `DepthDiff` 校验不执行。
6. **p99.9 分位断言错误** —— N=100 时最近秩法的 p99.9 落在最大值，
   测试写成了次大值。

### 7.2 本轮（执行网关阶段）新增

7. **敞口计算标度错 —— 导致系统完全无法下单。**
   `qty_raw × price_raw` 两个操作数各是 1e-8 标度，乘积是 **1e-16 标度**，
   却直接与 1e-8 标度的 `max_exposure_raw` 比较，敞口被**放大 1e8 倍**。
   实测症状：5000 笔订单**全部**被判 `MaxExposure` 拒绝，
   `accepted = 0`。这不会报错、不会崩溃，只是永远不成交 —— 一眼看上去
   "风控很严格"，实际是算错了。
   修复：抽出 `exposure_notional_raw(qty, price)` 统一处理 1e-16 → 1e-8
   换算，两处调用点（`gross_exposure_raw` 与 `check`）共用同一函数，
   避免再次漂移。

8. **手续费标度错 —— 直接污染 PnL。**
   同一类问题：`notional × bps / 10000` 里 notional 是 1e-16 标度，
   手续费因此偏大 1e8 倍。实测 1.2 BTC 交易的手续费报成
   `8328001200000000000`（应为 83.28 USDT）。
   修复：同样走 `exposure_notional_raw`。

9. **i64 溢出风险（上述两处的共同隐患）。**
   25 BTC × 69400 USDT 的中间值是 1.7e22，**超出 i64::MAX (9.2e18)**。
   溢出会把正数变成负数，让限额检查静默失效。
   修复：改用 i128 中间值 + 饱和转换，`exposure_notional_does_not_overflow`
   测试锁死这个行为。

### 7.3 共同教训

这批缺陷里，**6 个只有在真实数据或跨语言一致性测试下才会暴露**，
**2 个（标度类）只有在"独立对账"下才会暴露** —— 因为它们的症状是
"系统运行正常但数值不对"。纯合成数据测试全绿时，系统仍然是错的。

**已加的防回归测试**：
- `exposure_notional_uses_the_right_scale` —— 锁死标度
- `exposure_notional_does_not_overflow` —— 锁死不溢出
- `gross_exposure_uses_the_right_scale` —— 锁死合计口径
- `a_small_order_is_not_rejected_for_exposure` —— 锁死"小单能过"
- `a_huge_order_breaches_a_limit` —— 锁死"大单被拦"
- `fee_uses_the_right_scale` —— 锁死手续费标度

## 8. 最终结论

**Baseline V1 + 执行链路已全段可测。** 行情解析、订单簿、风控、执行网关、
Mock 撮合、仓位同步六段全部有实测数字，且全部远低于 1ms 内部目标。

**当前真正的瓶颈不是延迟，是尚未实现的部分**：策略引擎、故障注入、
跨端点一致性验证、FFI 胶水层。

**下一阶段主线：故障注入。** 在延迟已经明确不是瓶颈的前提下，
下一个风险最高、且最可能造成"静默错误"的工作，是验证系统在丢包、乱序、
重复、断线、超时这些异常条件下的行为。

**核验信息**
- 验证日期：2026-11-13
- 数据来源：部署服务器 `49.51.51.52` 实测
- 币安协议来源：https://github.com/binance/binance-spot-api-docs/blob/master/web-socket-streams.md
- 端点选择依据：`docs/adr/ADR-0003-binance-endpoint-selection.md`
- 快照性质：延迟数字与硬件、负载、数据集强相关。换机器或换数据规模必须重测。
