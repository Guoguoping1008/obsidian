# 2026-W50 · 交易所选型实测与第二行情源

> 周期：2026-12-01 ~ 2026-12-04
> 分支：`main`
> 提交：`82abfda` ADR-0006 · `e68fefc` 第二行情源 · `d500366` 交易适配器

---

## 一、本轮结论

**币安交易 API 在当前部署位置不可用，且换机器也解不开。**

这是本轮最有价值的一条结论，而且它推翻了我们自己的旧判断。

| 事实 | 证据 |
|---|---|
| 部署服务器**已经是美国 IP** | `AS132203 Tencent Building`，`Santa Clara, California, US` |
| `api.binance.com` 依然 **451** | 响应体明说 `according to 'b. Eligibility' in https://www.binance.com/en/terms` |
| 换 `User-Agent` 无效 | Chrome UA / binance-connector UA 均 451 |
| 全部备用域名同样 451 | `api1/2/3/4.binance.com`、`api-gcp.binance.com`、WS `:9443` |
| FIX 端口不通 | `api.binance.com:9000` TCP 连接失败 |

**限制的判据是「账号/主体资格」，不是 IP 地理。**

ADR-0003 把 451 归因为「该 IP 归属地被币安判定为受限辖区」——**那个归因没有证据支持**，
现已更正。连带的后果是：ADR-0003 决定 2 里「当且仅当部署地点变更且重测得到 200 时启用主域」
的假设**不成立**，因为部署地点**已经是海外**且重测**不是 200**。

---

## 二、交易所选型实测

### 判读标准（本轮的核心）

| 状态码 | 含义 | 能否下单 |
|---|---|---|
| **200** | 端点存在且返回数据 | 公共数据可用 |
| **400 / 401** | **端点存在并处理了请求，只差凭证或参数** | ✅ **通道可用** |
| **403** | 地域/风控门（请求未进入业务逻辑） | ❌ |
| **451** | 平台自身的资格策略拒绝 | ❌ |
| **000** | TLS/TCP 层失败 | ❌ |

**401/400 与 403/451 的区别是本轮最重要的判读**：前者说明「请求已到达业务逻辑并被处理」，
后者说明「请求在到达业务逻辑之前就被拒了」。前者只要凭证就能用，后者换机器也未必能用。

### 实测矩阵

| 交易所 | 公共行情 | 交易端点 | 状态 | 响应体 |
|---|---|---|---|---|
| 币安 `*.binance.com` | 200（仅镜像域） | `/api/v3/ping` | **451** | `b. Eligibility` |
| 币安 `agent.binance.com`（MCP） | 401，OAuth 活着 | — | 可达 | 见下 |
| **OKX** `openapi.okx.com` | 200 | `/api/v5/trade/order` | **401** | `code 50103`，缺 `OK-ACCESS-KEY` |
| **Gate.io** `api.gateio.ws` | 200 | `/api/v4/spot/orders` | **400** | `MISSING_REQUIRED_HEADER: Timestamp` |
| **Gate.io TestNet** | 200 | `/api/v4/spot/orders` | **400** | 同上 |
| **Bitget** `api.bitget.com` | 200 | `/api/v2/spot/trade/place-order` | **400** | `code 40006 Invalid ACCESS_KEY` |
| Bybit `api.bybit.com` | **403** | 403 | **403** | CloudFront 按国家封禁 |

**三个交易所的交易通道是活的**（401/400），其中 **Gate.io 提供 TestNet**，不需要真实资金。

### 币安 MCP：可达但不可用

| 端点 | 状态 | 说明 |
|---|---|---|
| `agent.binance.com/mcp/agentic` | **401** | 走 CloudFront，**不受主域 451 影响** |
| `accounts.binance.com/oauth-agentic/register` | **202** | `x-amzn-waf-action: challenge` |
| `accounts.binance.com/agentic-oauth/authorize` | **202** | 同样 challenge |

MCP 的 OAuth 元数据完整（`S256`、PKCE、`token_endpoint_auth_methods_supported: ["none"]`），
但授权端点被 **AWS WAF 人机验证**拦截，浏览器 UA 与 `Origin` **也过不了**——挑战基于
**IP 信誉**（数据中心 IP 触发），不是 UA。

**结论**：MCP 授权**必须由人在桌面浏览器完成**，服务器侧只能消费已授权的 token。
且 MCP 的产品定位是「AI 逐笔确认交易」，与本项目「量化系统自动下单」目标**相反**。

### 已废弃路径（记录以免重踩）

- Bitget **V1**：`{"code":"30032","msg":"The V1 API has been decommissioned."}`
- OKX **WS 8443**：握手成功但返回 `{"event":"notice","code":"64010","msg":"WebSocket port 8443 will be retired soon. Please migrate to port 443."}`
- OKX REST 交易主域是 **`openapi.okx.com`**，不是 `www.okx.com`

### 本机（大陆网络）对照

`accounts.binance.com` 与 `data-api.binance.vision` 均 **DNS 污染 + TLS 握手失败（exit 35）**。
本机连不上任何币安域名，录制与交易**必须在海外服务器**执行。

---

## 三、第二行情源：Gate.io

### Gate 推全量快照，不推增量

```json
{"channel":"spot.order_book","event":"update","result":{
  "t":1796376701606,"lastUpdateId":42292858371,"s":"BTC_USDT",
  "bids":[["50809.3","0.424657"],...],
  "asks":[["50809.4","0.0361"],...]}}
```

订阅参数是**三个**：`["BTC_USDT","20","100ms"]` = 币种、**档位限制**、频率。
顺序不对会被服务端点名拒绝：

- 少一个参数 → `number of arguments not equal to 3`
- 频率放第二位 → `incorrect level provided: 100ms`

### 为什么快照要转成增量

本项目的帧格式承载的是**增量**，两件事依赖它：订单簿**检查序列连续性**（缺口则簿不可交易），
以及订单簿**不在每帧重建**（freshness 与状态得以延续）。

若把 Gate 快照直接写成 snapshot，每帧都会重建簿、序列锚点每帧归零，
**缺口将永远无法被检测**。所以快照与上一份快照**比对后转成增量**。

Gate 只发布单个 `lastUpdateId`、没有区间，因此区间是**派生的**：
`上一份 id + 1` 到 `当前 id`。这个区间**必须连续**，否则缺口检查每帧都触发、簿永远不可交易。
派生这一事实被如实记录，而不是假装交易所发布了区间。

### 核心零改动

Gate 录制经现有回放器回放，**Rust 核心一行未改**：

```
snapshots applied : 1
diffs applied     : 577
diffs discarded   : 0
sequence gaps     : 0
duplicates        : 0
parse errors      : 0
final book state  : live
best bid / ask    : 50990.3 / 50990.4
```

### 两个录制器，不是一个带开关的录制器

币安录制器的流程是币安的流程：先开 socket、缓冲增量、拉 REST 快照、丢掉快照已覆盖的增量、
要求首个增量桥接锚点——**每一步都因为币安发增量而存在**。Gate 无增量可缓冲，也无锚点可桥。

因此两者独立，只共享 WebSocket 客户端、时钟和帧格式。
在一个共享流程中间插开关，会得到一个对其中一方是错的流程。

### Symbol 切分

`BTCUSDT` → `BTC_USDT`。切分**无法从 symbol 本身推出**：`BTCUSDT` 没有数字可切，
`ETHBTC` 中间的数字不属于任何一侧。故列出报价资产，在**最后一次**出现处切分。

不匹配任何已知报价资产的 symbol **拒绝**而非猜测——猜错的订阅不产生数据，
且**失败是静默的**：连接保持打开，录制文件为空。

---

## 四、跨交易所微观结构对比

同策略、同数据形态，各自在本所数据上测量：

| 指标 | Binance | Gate | 比值 |
|---|---|---|---|
| 帧数 | 8949 | 578 | |
| 时长 (s) | 898.9 | 59.5 | |
| **消息率 (Hz)** | **9.96** | **9.72** | **1.02** |
| 中位更新间隔 (ms) | 100 | 102 | |
| **中位价差** | **0.01** | **0.10** | **0.10** |
| 最大价差 | 29.25 | 3.60 | |
| imbalance | −0.335 | 0.3914 | |
| 策略成交 | 1859 | 29 | |
| 成交率 | **20.8%** | **5.0%** | |
| 策略净 PnL | −87947.98 | −1221.65 | 72.0 |

**两个发现，第二个才是重点。**

**消息率基本一致**（9.96 vs 9.72，差 2%）——两段录制**口径可比**，跨源对比是公平的。

**Gate 的价差是币安的 10 倍**（0.10 vs 0.01）。这是真实的市场微观结构差异，
并直接体现在策略上：做市策略在币安上成交了 20.8% 的意图，在 Gate 上只有 5.0%。

**在单一数据源上拟合出来的参数，换个交易所行为就明显不同。**

这正是引入第二数据源的理由，也是项目在只有一个数据源时**无法提出**的理由。

---

## 五、交易适配器（Gate TestNet）

### 签名

```
METHOD + "\n" + Request URL + "\n" + Query String
         + "\n" + HexEncode(SHA512(payload)) + "\n" + Timestamp
SIGN = HexEncode(HMAC_SHA512(secret, signature_string))
```

三个易错点，已由测试钉死：

1. **Request URL 含 `/api/v4` 前缀**——Gate 官方示例签的是 `/api/v4/futures/orders`。
   第一版签的是 `/spot/accounts`，所有请求回来都是 `401 INVALID_KEY`，**与错误的 key 完全一样**。
2. **Query String 不做 URL 编码**，参数顺序即 URL 中的顺序。
3. **空 body 不是空字符串**，是空字符串的 SHA512（Gate 文档明确给出该值）。

签名覆盖的 query string 与 body，与**实际发出的完全相同**、顺序相同。

### 环境是参数，且安全的那边是默认

TestNet 是默认；实盘必须显式 `--live`，因为两者的差别是「失误要不要赔钱」。

TestNet 凭证在实盘凭证上**无效**，反之亦然，所以环境是**凭证的一部分**，
而不是某个地方会被换掉的 URL——凭证无法被意外指向错误交易所。

### 为什么用假服务器测

签名测试跑在一个**按 Gate 的方式验签**的本地 HTTP 服务上：它从**实际收到的** method、path、
query、body 重新推导 HMAC 并比对。只检查「请求发出去了」的测试，会在签名完全写错时依然通过。

### 对真实 TestNet 的验证

用**故意伪造的 key** 打真实 TestNet：

```
status=401 label=INVALID_KEY message=Invalid key provided
```

是 `INVALID_KEY` 而**不是** `INVALID_SIGN`——这就是**格式被接受并解析**的证据，
只差一个有效 key。POST 同样如此，说明 body 确实参与了签名。

TestNet 是**独立市场**：`BTC_USDT last = 51487.3`（同期实盘 50990），
在模拟盘上测出的结论**不能**直接搬到实盘数据。

### 检查流程

读账户 → 读盘口 → 在**远离市价**处挂限价单 → 等结算 → 若仍在挂则撤单 → **对账**。

限价单**故意远离市价**：本检查考的是**机制**——签名对不对、单能不能落、能不能读回来、
能不能对账——机制检查不该依赖行情走动。穿价也能测成交路径，但那是**看行情脸色**的测试。

对账检查：订单存在且已终态、方向与价格如所请求、**成交数量 + 剩余数量 == 请求数量**。
**不**检查余额是否等于本地账本——本模块没有账本；它检查的是余额**能被读出**，
而这恰好证明了凭证可用。

### 不做什么

**不提现、不转账。** 未实现，也没有启用它们的理由。
能动钱的交易适配器和不能动钱的交易适配器是两种东西，
交易适配器里的一个错误应该损失**仓位**，而不是**余额**。

---

## 六、测试与质量

| 项 | 本轮前 | 本轮后 |
|---|---|---|
| Python 测试 | 230 passed / 3 skipped | **273 passed / 3 skipped**（+43） |
| Rust 测试 | 244 passed | 未改动 |
| Rust 核心改动 | — | **0 行** |

新增测试文件：

- `tests/test_gate_feed.py`（21）— 订阅参数顺序、symbol 切分、增量转换（含删档位）
- `tests/test_gate_sign.py`（18）— 签名格式，钉死 Gate 官方示例
- `tests/test_gate_trading.py`（18）— 假服务器验签、下单/撤单/对账
- `tests/test_gate_check.py`（7）— 限价单落点
- `tests/test_venue_compare.py`（14）— 单位与比值

### 本轮修掉的真实缺陷

| 缺陷 | 性质 | 发现方式 |
|---|---|---|
| `gate_symbol` 用数字切分，`BTCUSDT` 切不出来 | **产品缺陷** | 单元测试失败 |
| 签名路径漏了 `/api/v4` 前缀 | **产品缺陷** | 假服务器验签失败 |
| `Decimal.abs()` 不存在 | **产品缺陷** | LSP 诊断 |
| `venue_compare` 从 diff 帧重建最优价会丢档位 | **产品缺陷** | 对比输出 `best ask = None` |
| `Decimal` 与 `float` 比较 | **测试缺陷** | 单元测试失败 |
| 对账检查传入状态而非最新状态 | **测试缺陷** | 单元测试失败 |

---

## 七、未决与下一步

### 卡在人工的一步

**Gate TestNet 的 API key 必须在浏览器「Demo Trading」页面创建，没有 API 可自动生成。**

签名、传输、订单流程、对账都已完成，并已对**说 Gate 协议的服务器**验证过
（假服务器 + 真实 TestNet 的 401 判据）。缺的是**一次成功的往返**，需要有效 key。

凭证从环境变量读，不回显：

```bash
GATE_KEY=... GATE_SECRET=... python3 -m lianghua.gate_check
```

### 之后的顺序

1. **拿到 TestNet key** → 跑通 `gate_check` 全部 6 步 → 补一份实测报告
2. **OKX 行情源**（第二/第三数据源）→ 三源对比
3. **跨交易所订单簿微观结构指标**（价差分布、深度衰减、消息速率）——第一版在两个数据源齐了之后做
4. **策略在 Gate 数据上重新调参** → 验证「参数是否只在原数据源上有效」这个假设

### 未核验的（业务侧，非技术侧）

- Gate / OKX / Bitget 对**中国大陆主体**的准入与 KYC 政策——本轮只证明「端点可达、门在那里」，
  **不证明**该主体能开户
- 合规红线未变：接入交易 API 仍需业务主体、业务模式、部署地域、服务对象与交易所准入的
  法律合规核验与授权。ADR-0006 不构成任何合规结论
- 币安 451 的资格政策可能随账号状态变化，**部署位置变更后必须重测**
