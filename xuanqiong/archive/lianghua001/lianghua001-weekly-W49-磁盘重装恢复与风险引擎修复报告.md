---
type: weekly-report
project: LiangHua001
owner: 玄穹 CEO (orchestrator)
period: 2026-11-24 ~ 2026-12-01 (W49 · ISO W49)
generated: 2026-12-01
status: v1
tags: [weekly-report, lianghua001, disk-reformat-recovery, rust-toolchain-restore, risk-engine-on-fill, parity-fail-not-skip, server-verified]
---

# LiangHua001 周报 · W49(2026-11-24 ~ 2026-12-01)

> 本期不是常规功能周。**11-27 全量工作区被压缩迁移，11-29 之后本机磁盘重装**，
> `E:/workspace` 整个消失，Rust 工具链、Python venv、构建产物全部蒸发。
> 本期做的是**恢复**，以及在恢复过程中**又抓到并修掉两个真实缺陷**。

---

## 0. 一页纸 TL;DR

| 项 | W50 状态 | **本期实测(2026-12-01)** | 判定 |
|---|---|---|---|
| **工作区** | 正常 | 🔴🔴🔴 **磁盘重装,`E:/workspace` 被清空,全部仓库消失** | 已恢复 |
| **Git 历史** | 36 commit 未推 GitHub | 🟢 **50 commit 全部从 `N:` bundle 恢复**,`git bundle verify` 11/11 VALID | 已恢复 |
| **Rust 工具链** | 本机可用 | 🔴 **`.rustup/toolchains/*/lib/rustlib/` 为空**(std 库未进备份)→ 已重装 | 已恢复 |
| **Python venv** | 本机可用 | 🔴 **`.venv/` 随仓库一起蒸发** → 已用 uv 重建 | 已恢复 |
| **Rust 测试** | 232 passed | **233 passed / 0 failed**(服务器实测,+1 条新回归测试) | 🟢 |
| **Python 测试** | 117 passed | **117 passed / 0 skipped**(服务器实测,真实录制在场) | 🟢 |
| **故障注入** | 10/10 | **10/10,0 静默错误,0 未检测**(真实录制) | 🟢 |
| **源码一致性** | 87 文件 sha256 一致 | 🟢 **67/67 文件一致,0 真实漂移**(本地↔服务器双向) | 🟢 |
| **P0 缺陷 1** | parity build 失败仍 `skip` | 🟢 **已修**:6 处 build 失败路径 `skip`→`fail` | 已关闭 |
| **P0 缺陷 2**(本期新发现) | 未知 | 🟢 **已修**:风险引擎在回测路径收不到 fill → 日亏熔断器**永不触发** | 已关闭 |
| **GitHub 推送** | 36 commit 未推 | 🔴 **38 commit 未推**,无 token / 无 ssh key / 无 credential helper | **仍阻塞** |

**一句话**:工作区没了但**历史没丢**(bundle 兜住了 50 个 commit,含上期两个修复);
重建工具链后服务器实测 **233 Rust + 117 Python 全绿**;
而恢复过程本身又暴露了一个更严重的缺陷 —— **回测路径里,风险引擎的日亏熔断器是失效的**。

---

## 1. 恢复:11-27 磁盘迁移 + 11-29 磁盘重装

### 1.1 发生了什么

| 时间 | 事件 | 后果 |
|---|---|---|
| 11-27 | 全量工作区压缩成 41 个 zip(50.1 GB)迁离 `E:` | `E:/workspace` 清空 |
| 11-28 | 11 个仓库导出成 git bundle(39 MB)放 `N:/workspace-backup/git-bundles/` | **未推送提交的唯一保险** |
| 11-28 | 写 `N:/RESTORE-ALL.md` 恢复指南 | 记录了「C:/D:/E: 都会被格式化」 |
| 11-29 后 | 本机磁盘重装 | Rust 工具链 / venv / target/ / 录制全部蒸发 |

`N:/RESTORE-ALL.md` 明确写着:**F: 和 G: 不在格式化范围内**。这次恢复正是靠它。

### 1.2 恢复结果(逐项实测)

**A. Git 历史 —— 11 个 bundle 全部 `git bundle verify` 通过**

| bundle | verify | clone 出工作树 | commit 数 | head |
|---|---|---|---|---|
| LiangHua001.bundle | ✅ VALID | ✅ | 50 | `6b6caed` |
| market-backend.bundle | ✅ VALID | ✅ | 1053 | `c02308f` |
| nongshi.bundle | ✅ VALID | ✅ | 319 | `1dce47b` |
| siliao.bundle | ✅ VALID | ✅ | 330 | `c3a9b75` |
| laonian.bundle | ✅ VALID | ✅ | 25 | `d507e6c` |
| geo.bundle | ✅ VALID | ✅ | 5 | `c52ea03` |
| home-config.bundle | ✅ VALID | ✅ | 10 | `2ad9d70` |
| geo-sleuth-src.bundle | ✅ VALID | ⚠️ 薄 bundle → zip 兜底 | 1 | `9a29a51` |
| opencode-hermes-multiagent.bundle | ✅ VALID | ⚠️ 薄 bundle → zip 兜底 | 1 | `d005643` |
| superpowers-zh.bundle | ✅ VALID | ⚠️ 薄 bundle → zip 兜底 | 1 | `2daf57c` |
| agency-agents-zh.bundle | ✅ VALID | ⚠️ 无 zip → 从 `N:/workspace/` 直拷 | 1 | `972452c` |

> 「薄 bundle」不是数据损坏:这 3 个仓库**本来就只有 1 个 commit**(vendored 工具/素材树,
> 不是开发仓库),bundle 只带 HEAD 不带 parent,所以 `git clone` 会报
> `Could not read <sha>`。用 zip 里的完整 `.git` 兜底后正常。
> **教训:`git bundle verify` 说 VALID,不等于 clone 一定成功 —— 浅仓库要单独验。**

**B. 无 git 的目录(from zip)**

| 目录 | 来源 | 文件数 |
|---|---|---|
| `upwork` | `N:/workspace/upwork.zip` | 617 |
| `uumit` | `N:/workspace/uumit.zip` | 35,670 |

**C. 5 条 Hermes 注册项目 —— primary_path 全部复活**

```
lianghua001      E:\workspace\LiangHua001   ✅ 50 commits
phoenix-site     E:\workspace\geo            ✅ 5 commits
laonian          E:\workspace\laonian       ✅ 25 commits
upwork-opc       E:\workspace\upwork        ✅ (无 git)
uumit-recon      E:\workspace\uumit         ✅ (无 git)
```

### 1.3 工具链恢复(比想象的麻烦)

| 项 | 问题 | 处置 |
|---|---|---|
| `.cargo/` | 备份里 `bin/` 只有 `rustup.exe`,**没有 `rustc.exe` / `cargo.exe` shim** | 从 toolchain 的 `bin/` 拷出 |
| `.rustup/toolchains/*/lib/rustlib/` | **两个 toolchain 的 rustlib 全空** —— std 库没进备份 | `rustup toolchain install` 重装拉取 |
| `rustup` 报 `missing manifest` | 备份是部分拷贝,manifest 缺失 | 卸载重装 → manifest 恢复 |
| `rustc` 找不到(即使 shim 在) | cargo 需要 toolchain 目录在 PATH | user PATH 加了 `~/.rustup/toolchains/stable-x86_64-pc-windows-gnu/bin` |
| `.venv/` | 随仓库蒸发 | `uv venv .venv --python 3.12` + `uv pip install -e ".[dev]"` |

> **备份的教训**:这次备份保住了**代码**,没保住**工具链**。
> `.rustup/toolchains/*/lib/rustlib/` 是 Rust 的 std 库所在,体积大、又被 `.gitignore` 排除,
> 手工 `cp` 备份极易漏掉 —— 而它恰恰是**离线重建不了**的部分(需要联网拉)。
> 下一版恢复脚本必须显式校验 `rustlib/<target>/lib/*.rlib` 非空,不能只看 `rustc --version` 通过。

---

## 2. 缺陷修复 1:parity 测试的 build 失败路径(`skip` → `fail`)

### 2.1 问题

W50 修了一半:二进制**缺失**那条已改 `fail`,但**构建失败**那条仍是 `skip`:

```python
if build.returncode != 0:
    pytest.skip(f"rust parity binary unavailable: {build.stderr[-500:]}")
```

在 parity 测试里,`skip` 读起来就是「两边实现一致」,而真相是**一次都没比对过**。
6 处同样的写法:`parity` × 3、`reorder_report`、`execution_report`、`risk_report`。

### 2.2 修复

全部改为 `pytest.fail`,并把 cargo 的原始错误带出来:

```python
if build.returncode != 0:
    pytest.fail(
        "the Rust parity binary failed to build, so the two "
        f"implementations were never compared. A skip here would look "
        f"like they agree.\n{build.stderr[-1500:]}"
    )
```

**边界要分清**:`cargo` 整个不存在 = 环境问题,保留 `skipif` 标记;
`cargo` 在但编译不过 = **被测代码的缺陷**,必须响。

### 2.3 验证(不是"应该会 fail",是实测 fail 了)

把构建目标改成一个不存在的名字,跑同一个测试:

```
E   Failed: the Rust parity binary failed to build, so the two implementations
    were never compared. A skip here would look like they agree.
E   error: no bin target named `definitely_not_a_binary_xyz` in default-run packages
E   help: available bin targets:
E       core_probe  exec_bench  execution_report  fault_report
E       parity  reorder_debug  reorder_report  risk_report
```

同一探针在修复前会报 green。

**修复后 parity 套件**:13 passed / 2 skipped(仅剩的 skip 是「录制不在本机」,合法)。

---

## 3. 缺陷修复 2(本期新发现):回测路径里风险引擎收不到 fill

### 3.1 问题

`StrategyRuntime` 持有**两份组合状态**:

| 副本 | 归属 | 谁写 | 谁读 |
|---|---|---|---|
| `Accounting` | runtime 自己 | `apply_fill()` | 报告的 position / pnl / fees |
| `PreTradeRisk.state` | 风险引擎内部 | —— | **日亏熔断器** |

而 runtime 只写了第一份:

```rust
let fee = self.accounting.apply_fill(&Fill { ... });   // 写 Accounting
// ← 这里没有告诉 risk 引擎
```

风险引擎的 `daily_pnl_raw` 因此**整轮保持 0**,而熔断器读的就是它:

```rust
if self.state.daily_pnl_raw <= -self.limits.max_daily_loss_raw {
    return RiskDecision::Reject(RiskReason::CircuitBreaker);
}
```

**后果**:回测路径里,一个每笔都亏钱的策略可以**一直交易下去**,熔断器永远不响,
报告里全是风控从未反对过的成交。
网关路径(`ExecutionGateway::apply_fill`)是调用了 `risk.on_fill()` 的 —— 所以这个洞只在回测路径。

> **这正是没人测的那种跑法**。盈利的回测没人怀疑,亏损的回测才暴露熔断器。
> 和 W49 的「缺失的检查比错误的检查更危险」是同一个病根:
> 缺失的检查**永远不会失败**,于是没人知道它缺了。

### 3.2 修复

照抄 `ExecutionGateway::apply_fill` 的做法,两条路径不会在「fill 怎么到达风控」上漂移:

```rust
self.risk.on_fill(&self.symbol, intent.side, intent.qty_raw, price);
```

### 3.3 验证

新回归测试 `a_losing_run_trips_the_circuit_breaker_in_the_risk_engine`:
以 ask 买入、再以 bid 卖出,故意亏掉一个价差。

**修复前**(实测):

```
the risk engine did not see the loss: its daily_pnl_raw is 0
while the runtime's is -200000000
```

**修复后**:233 passed / 0 failed。

测试还额外断言两份组合状态的 position 一致(防同一个洞以「状态漂移」的形式复现)。

---

## 4. 服务器实测(2026-12-01,恢复后)

环境:`49.51.51.52` · Ubuntu 24.04.4 · 2 vCPU AMD EPYC 9754 · 3.6 GB RAM · rustc 1.100.0 · `--release` thin LTO

### 4.1 测试

```
=== RUST ===
test result: ok. 233 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 0.01s

=== PYTHON ===
117 passed in 0.45s
```

> Python 侧 **0 skipped** —— 真实录制 `data/recordings/BTCUSDT_baseline.jsonl` 在服务器上,
> 本机测是 3 skipped(录制按设计不入库)。两个数字都对,差别是环境,不是缺陷。

### 4.2 故障注入(真实录制,10 个场景)

```
recording: data/recordings/BTCUSDT_baseline.jsonl (37 diffs, snapshot 102755036898)
scenario                      detected  silent_err  recovery_ns  final_state
gap_blocks_trading                 YES          NO              -      Invalid
gap_recovers_after_resync          YES          NO    34000374724         Live
duplicate_is_deduplicated          YES          NO              -         Live
duplicate_counted_after_invalid     YES          NO              -      Invalid
out_of_order_is_reordered          YES          NO              -         Live
latency_spike_ages_the_book_out    YES          NO              -        Stale
submit_timeout_requires_reconciliation YES       NO              -         Live
partial_fill_then_cancel           YES          NO              -         Live
disconnect_reconnects              YES          NO     1000067804         Live
service_restart_recovers           YES          NO              -         Live

passed 10/10, silent errors 0, undetected 0
```

关键观察:
- `submit_timeout_requires_reconciliation` —— 超时后**先对账**再谈重试,状态 Found
- `service_restart_recovers` —— 重启后 `position venue 600000000 vs recovered 600000000`、`fees 41 vs 41`,**仓位和手续费分毫不差**
- `latency_spike_ages_the_book_out` —— 999 ms 间隔 + 4999 ms 尖刺 → `order rejected by risk: StaleMarketData`

### 4.3 重录更长真实行情(原缺口 #2)

原录制只有 **38 帧**(11-13),p99.9 没有统计意义。本期在服务器重录 **180 秒**:

```
[recorder] wrote {'snapshot': 1, 'diff': 177, 'trade': 0, 'other': 0, 'errors': 0, 'discarded': 0}
```

回放校验(**结构上完全干净**):

```
frames read       : 178
snapshots applied : 1
diffs applied     : 177
diffs discarded   : 0
sequence gaps     : 0
duplicates        : 0
parse errors      : 0
final book state  : stale
```

> `final book state: stale` 是**正确**的:录制结束后时间在走,簿按新鲜度规则老化了 —— 新鲜度规则在工作。
> `discarded: 0` 说明快照前的陈旧 diff 一个都没有(缺陷 6 的修正在真实数据上成立)。

**故障注入在新录制上同样 10/10,0 静默错误,0 未检测。**

**重测执行延迟 —— 短样本的尾延迟是悲观的**

| 阶段 | 38 帧 p99.9 | **178 帧 p99.9** | 变化 |
|---|---:|---:|---:|
| `execution.gateway_to_mock_ack` | 32.63 µs | **16.60 µs** | **-49%** |
| `execution.risk_to_gateway` | 32.94 µs | **21.81 µs** | **-34%** |
| `execution.fill_to_position` | 0.56 µs | 0.50 µs | -11% |
| `execution.mock_fill_to_report` | 0.56 µs | 0.50 µs | -11% |
| `execution.signal_to_risk` | 0.72 µs | 0.74 µs | +3% |

各阶段 p50 / p99:

| 阶段 | p50 | p95 | p99 | p99.9 | 样本 | errors |
|---|---:|---:|---:|---:|---:|---:|
| `execution.signal_to_risk` | 0.169 µs | 0.23 µs | 0.269 µs | 0.741 µs | 500 | 0 |
| `execution.risk_to_gateway` | 0.97 µs | 13.92 µs | 14.75 µs | 21.81 µs | 450 | 50 |
| `execution.gateway_to_mock_ack` | 0.79 µs | 11.0 µs | 13.75 µs | 16.60 µs | 450 | 0 |
| `execution.fill_to_position` | 0.0 µs | 0.17 µs | 0.21 µs | 0.499 µs | 450 | 0 |

> **那 50 个 errors 是被风控拒绝的订单**(原因 `MaxOrderQty`)。基准故意提交超大订单量,
> 拒绝**单独计数且不进入延迟分布** —— 这是设计,不是失败。
>
> **结论**:之前引用的 p99.9 数字**偏悲观**。38 帧样本里一次 GC 或调度抖动就能占住尾部分位;
> 178 帧下尾延迟几乎减半。**引用延迟请用新样本的数字。**
> 这也说明「样本太短」不只是「统计意义不足」,而是**会给出错误的结论**。

### 4.4 源码一致性(本地 ↔ 服务器)

先按 per-file sha256 比对,发现 39 个文件 hash 不同 —— **但全部是 CRLF↔LF**:
Windows checkout 是 CRLF,服务器是 LF,归一化后 39 个全部吻合,**真实内容漂移 0**。

顺带发现并清理了服务器上的 **4 个陈旧文件**(git 里已删、同步脚本只加不删导致残留):
`py/lianghua/{reorder,reorder_scenario,risk,risk_scenarios}.py`
—— 全部无人 import,是 Rust 化时删掉的旧 Python 实现。

清理后复测:

```
local=67 server=67
only local : []
only server: []
byte-identical        : 28
identical after LF norm: 39   (CRLF checkout artifact)
REAL content drift    : 0 []
VERDICT: server source == local source = True
```

### 4.5 跨端点一致性验证(ADR-0003 R1)

**工具**:`scripts/verify_cross_endpoint_consistency.py`(已入库,9 条测试)
取两个端点同一 symbol 的 depth 快照,比较 `lastUpdateId`、买一/卖一(容差 1 bps)、两侧档位数。

**刻意不比较 websocket 流** —— 两条独立 WS 连接并不同步,`lastUpdateId` 的差异只反映
两次 connect 之间的行情推进量,拿它判定一致性没有意义。R1 要的是快照比较。

**实测结果:UNVERIFIED(不是 PASS)**

| vantage point | `api.binance.com` | `data-api.binance.vision` |
|---|---|---|
| 部署服务器 `49.51.51.52` | **HTTP 451**(受限辖区) | HTTP 200 |
| 本机 | 连接被重置 | HTTP 200 |

补充实测:`api1/2/3/4.binance.com` **全部 451** —— 是**辖区限制**,不是 DNS 或单域名问题。

> **R1 目前仍未证实,不是已通过。** 镜像域可用只说明镜像域可用;
> 它与主域同源这一点,**在当前可用网络里无法验证**。
> 脚本在主域不可达时返回 `UNVERIFIED_PRIMARY_UNREACHABLE` 且**退出码 1**,不伪装成 PASS。

**判定逻辑本身已验证**:两个端点都指向镜像域自比 →

```
VERDICT: PASS
price in tolerance: True
lastUpdateId delta: 915
```

`lastUpdateId` 差 915 符合预期(两次请求不同时)。**这证明工具能 PASS、能 FAIL、
不会把「无法比较」当成「一致」。** 测试也集中在这条性质上:主域不可达 / 镜像不可达 /
两者都不可达 → 各自 UNVERIFIED + 退出码 1;两者不一致 → FAIL;只有真的一致才 PASS + 退出码 0。

**收口条件**:在能访问主域的网络上执行
`python scripts/verify_cross_endpoint_consistency.py --symbol BTCUSDT`。

### 4.6 本机工具链恢复与双环境一致性

Rust 工具链的 std 库和 rustc 组件在备份里是空的,只能联网重拉
(`rustup toolchain install stable-x86_64-pc-windows-gnu --profile minimal`,
rustc 组件 104 MB,本机带宽约 42 KB/s,下了 40 分钟)。

装好后本机:

| 项 | 结果 |
|---|---|
| `cargo build --release --features c-abi` | **exit 0,25.00s** → `lianghua_core.dll` 1,853,273 字节 |
| `cargo test --release --features c-abi --lib`（仓库原样） | ❌ exit 101 —— `dlltool.exe: CreateProcess` |
| `cargo test --release --features c-abi --lib`（scratch 副本） | **233 passed / 0 failed** |
| 本机 Python 全量 | **123 passed / 3 skipped**(10:29) |
| 本机 parity | **13 passed / 2 skipped** |

> 仓库原样跑不了 `cargo test` 的原因比"缺 as.exe"更具体:
> `self-contained/dlltool.exe` 在 PATH 里了,但它 spawn 自己的 helper(`as.exe`)失败 →
> `CreateProcess`。链是 criterion → windows-sys → dlltool + as,**as.exe 不在树里**。
> **绕法是 scratch 副本**(不动仓库,`core/Cargo.toml` 一个字节不碰)。

**两台机器现在对 Rust 套件的结论一致:服务器 233,本机 233。**
Python 数量不同是合理的:服务器 126(有真实录制),本机 123(录制按设计不入库)。

---

## 5. 明确的缺口

| # | 缺口 | 优先级 | 状态 |
|---|---|---|---|
| 1 | **38 个 commit 未推 GitHub** —— 无 token、无 ssh key、无 credential helper;`git fetch` 直接 `could not read Username` | **P0** | 🔴 **阻塞,需你提供凭据** |
| 2 | 真实录制只有 **37 diff 帧**(11-13 录制)→ p99.9 无统计意义 | P1 | 🟢 **已重录:178 帧 / 177 diffs,0 缺口 0 重复 0 解析错误;并据此重测延迟(见 §4.3)** |
| 3 | 本机 Rust 构建仍不可用(`rustup toolchain install` 仍在下载 std 库) | P1 | 🟢 **已解决**:rustc 1.100.1,`cargo build` exit 0(25s);本机 Rust **233 全绿** + Python **123 passed** |
| 4 | 跨端点一致性验证(ADR-0003 风险 R1) | P1 | 🟡 **工具已就绪 + 9 条测试;实测 UNVERIFIED(主域 451,无法验证)** —— 见 §4.5 |
| 5 | Prometheus / Grafana 未接入 | P2 | ⬜ 未做 |
| 6 | 跨语言错误传递仍是字符串,非结构化错误码枚举 | P2 | ⬜ 未做 |
| 7 | 合规意见与交易所准入 | — | ⬜ 未取得 —— 行情可用 ≠ 账户准入可用 |
| 8 | 部署 IP 属币安受限辖区 → 接交易接口前必须重评部署地点 | — | 🟡 风险已登记 |

**#1 是唯一的硬阻塞**:38 个 commit 只存在于 `N:` 的 bundle 和这台机器上。
bundle 是本地备份,不是远端;机器再坏一次就全没了。

---

## 6. 下一个周期(W50)

**头号:拿到 GitHub 凭据,把 38 个 commit 推上去。**
理由:这是唯一一个「不做就可能不可逆」的缺口 —— 其余都是能力缺口,这个是**存在性缺口**。

并行(都是纯执行动作):
1. 本机 `rustup` 下载完成后,跑一次本地 `cargo test` + `pytest`,补齐本机侧证据
2. 服务器重录更长真实行情(目标 ≥ 10⁴ diff 帧),让 p99.9 有统计意义
3. 重录后重跑基准,看 JSON 解析占比是否仍然压倒订单簿(是否该迁 SBE)

**不要做**
- 不要在没有合规意见前碰任何真实交易接口
- 不要把 `N:` 的 bundle 当远端 —— 它和被备份的机器在同一块盘上

---

## 7. 本期附:一份可复用的恢复检查清单

磁盘重装类事故的恢复顺序(本次实测走通):

1. **先找恢复指南**:`N:/RESTORE-ALL.md` 优先于任何记忆
2. **验 bundle**:`git bundle verify` 必须在 git repo 内跑;浅仓库还要额外试 `clone`
3. **克隆优先于解压**:bundle 保住未推送提交,zip 只保工作树
4. **工具链单独验**:不能只看 `rustc --version` 通过 —— 要确认 `rustlib/<target>/lib/*.rlib` 非空
5. **重建 venv**:`uv venv` + `uv pip install -e ".[dev]"`
6. **sha256 双向对账**:本地 ↔ 服务器,且要**按 LF 归一化**再比,否则 CRLF 会伪装成 39 个文件不一致
7. **顺手清陈旧文件**:只加不删的同步脚本会留下已删代码的残影

---

> 生成:2026-12-01 · 玄穹 CEO(编排者)
> 恢复后新增:parity build-failure `fail` 化;回测路径风险引擎 fill 路由修复
> 实测锚点:服务器 233 Rust + 117 Python + 故障注入 10/10;本地 ↔ 服务器 67/67 源码一致
