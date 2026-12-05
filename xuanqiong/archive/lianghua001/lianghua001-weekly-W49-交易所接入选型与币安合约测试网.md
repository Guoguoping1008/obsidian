---
title: 交易所接入选型实测与币安合约测试网落地
status: final
date: 2026-12-04
owners: [xuanqiong]
scope: venue-selection
---

# 交易所接入选型实测与币安合约测试网落地

- **报告日期**：2026-12-04
- **项目阶段**：P2 · 交易所接入
- **报告状态**：✅ 含实测数据；代码在部署服务器跑通，**缺一次真实凭证往返**
- **相关代码**：`py/lianghua/gate_feed.py`、`py/lianghua/gate_recorder.py`、
  `py/lianghua/binance_sign.py`、`py/lianghua/binance_trading.py`、
  `py/lianghua/binance_check.py`
- **相关 ADR**：`docs/adr/ADR-0006-exchange-venue-selection.md`（新增，并更正 ADR-0003）
- **相关提交**：`fb6ef87`、`2d32dfe`、`0cfab09`、`50ec2a2`、`83aab37`

> **重要边界**：本轮全部为**公开行情 + 测试网**。**没有任何真实账户、真实下单、真实资金。**
> 交易通道的验证止于**验签层**（币安返回 `-2015`，即签名已通过、只差凭证）。

---

## 0. 一页纸摘要

| 项 | 上一轮状态 | **本轮实测状态** | 判定 |
|---|---|---|---|
| 交易所选型 | 币安主域 451，交易无路径 | **币安 U本位合约测试网验签层通** | 🟢 **找到交易通道** |
| 行情源数量 | 1（币安 `*.binance.vision`） | **2（币安 + Gate.io）** | 🟢 |
| Gate 行情录制 | 未实现 | **578 帧 / 0 gap / 0 discard / 簿 live** | 🟢 |
| 核心改动 | — | **零改动**（Gate 数据走同一套帧格式） | 🟢 |
| ADR-0003 的 451 归因 | 「IP 归属地受限辖区」 | **推翻**：是 `b. Eligibility` 资格策略 | 🟡 已更正 |
| Python 测试 | 198 passed / 3 skipped | **307 passed / 3 skipped** | 🟢 |
| GitHub 推送 | 13 提交未推 | **已推，树一致，未推 0** | 🟢 |

**本轮最重要的一句话**：**币安主域的 451 与服务器是否在海外无关。**
服务器**已经是**美国 IP（Santa Clara, CA, AS132203），主域仍 451，
响应体明说是 `b. Eligibility`（服务条款资格）。**换机器解不开。**

---

## 1. 交易所选型：实测，不是推测

### 1.1 判读标准（本轮的核心）

| 状态码 | 含义 | 能否下单 |
|---|---|---|
| **200** | 端点存在，返回数据 | 公共数据可用 |
| **400 / 401** | **端点存在并处理了请求**，只差凭证或参数 | ✅ **通道可用** |
| **403** | 地域/风控门（请求没到业务逻辑） | ❌ |
| **451** | 平台自身的资格策略拒绝 | ❌ |
| **404** | 路径不对（不代表端点不可达） | 需换路径再测 |

> **400/401 与 403/451 的区别是全部判断的支点**：
> 前者说明「请求已到达业务逻辑并被处理」，后者说明「请求在到达业务逻辑之前就被拒了」。
> 前者只差凭证，后者换机器也未必能用。

### 1.2 币安全域名族实测（部署服务器）

| 域名 | 用途 | 状态 |
|---|---|---|
| `data-api.binance.vision` | 现货行情 REST | **200** ✓ |
| `data-stream.binance.vision` | 现货行情 WS | **101** ✓ |
| `api.binance.com` / `api1`-`api4` | 现货主域 | 451 |
| `sapi.binance.com` | 钱包 | 451 |
| `dapi.binance.com` | 币本位合约 | 451 |
| `fapi.binance.com` | U本位合约主域 | 451 |
| `testnet.binance.vision` | 现货测试网 | **451** ❌ |
| `demo-api.binance.com` | 新 Demo 现货 | **451** ❌ |
| `demo-fapi.binance.com` | 新 Demo 合约 | **451** ❌ |
| **`testnet.binancefuture.com`** | **U本位合约测试网（旧址）** | **200** ✓ |

**反直觉但关键**：币安已把合约测试网迁到 Demo Trading，
**新地址 451，旧地址反而通**。所以地址必须是配置项，不能硬编码。

### 1.3 交易通道的证据链

```
GET  /fapi/v1/time              200  {"serverTime":1796392799341}
GET  /fapi/v1/depth             200  真实合约深度 lastUpdateId=494453105952
POST /fapi/v1/order/test        401  {"code":-2015,"msg":"Invalid API-key, IP, or permissions for action"}
POST /fapi/v1/order             401  {"code":-2015,...}
GET  /fapi/v1/openOrders        401  {"code":-2015,...}
GET  /fapi/v1/userTrades        401  {"code":-2015,...}
```

**`-2015` 为什么是决定性证据**：币安签名失败返回 `-1022`，
`-2015` 是**签名校验通过之后**才给的错误。
所以链路已穿透 WAF、已通过 HMAC-SHA256 验签，**只差真实 key**。

**时钟校验**：服务器时钟与本地偏移 **15-25ms**，远小于 `recvWindow` 5000ms，
签名不会因时钟漂移被拒（`-1021`）。

### 1.4 其他交易所

| 交易所 | 公共行情 | 交易端点 | 状态 |
|---|---|---|---|
| OKX | 200 | `/api/v5/trade/order` | **401** `50103` |
| Gate.io | 200 | `/api/v4/spot/orders` | **400** `MISSING_REQUIRED_HEADER` |
| Gate TestNet | 200 | 同上 | **400** |
| Bitget V2 | 200 | `/api/v2/spot/trade/place-order` | **400** `40006 Invalid ACCESS_KEY` |
| Bybit | — | — | **403**（CloudFront 按国家封禁） |

**已废弃的路径**（避免重踩）：
- Bitget **V1**：`{"code":"30032","msg":"The V1 API has been decommissioned."}`
- OKX **WS 8443**：`{"event":"notice","code":"64010","msg":"WebSocket port 8443 will be retired soon."}`
- OKX 交易 REST 主域是 `openapi.okx.com`，**不是** `www.okx.com`

### 1.5 币安 MCP 的可达性

| 端点 | 状态 | 说明 |
|---|---|---|
| `agent.binance.com/mcp/agentic` | **401** | 走 CloudFront（`65.8.180.x`, `x-amz-cf-pop: SFO53-P9`），**不受主域 451 影响** |
| `accounts.binance.com/oauth-agentic/register` | **202** | `x-amzn-waf-action: challenge` ← **AWS WAF 人机验证** |
| `accounts.binance.com/agentic-oauth/authorize` | **202** | 同样 challenge |

**结论**：MCP 授权**必须由人在桌面浏览器完成**，服务器侧只能消费已授权 token。
且 MCP 的产品定位是「AI 逐笔确认交易」，与本项目「量化系统自动下单」**方向相反**。
**不接 MCP。**

---

## 2. 第二行情源：Gate.io

### 2.1 协议差异（本轮的技术核心）

| | 币安 | Gate.io |
|---|---|---|
| 推送内容 | **增量**（只发变化的档位） | **全量快照**（每次发全部 20 档） |
| 序列号 | `U`/`u`（区间） | `lastUpdateId`（单值） |
| 档位字段 | `b`/`a` | `bids`/`asks` |
| 价格/数量 | 字符串 | 字符串 ✓ 相同 |

**适配策略**：把 Gate 的全量快照**转成增量 diff**。
原因：项目帧格式承载的是 diff，而两件事依赖它——
订单簿检查序列连续性（gap 意味着簿不可交易），
以及簿**不每帧重建**（freshness 语义得以延续）。
若把 Gate 快照写成 snapshot，每帧重建簿 → 序列锚点每次归零 → **gap 永远检测不到**。

**删除的档位**必须以数量 0 表达（项目里移除的统一表达方式）；
**未变化的档位**不进 diff（重复未变档位就不是 diff）。

**序列区间是推导的**：Gate 只给单值，所以区间取 `上一个 id + 1 → 当前 id`。
它必须连续，否则缺口检查永远不触发——这是推导区间的意义。

### 2.2 订阅协议（三个参数，顺序有讲究）

```json
{"channel":"spot.order_book","event":"subscribe",
 "payload":["BTC_USDT","20","100ms"]}
```

顺序是 **币种 → 档位限制 → 频率**。频率放第二位会被拒：
`{"error":{"code":2,"message":"incorrect level provided: 100ms"}}`。

**订阅失败是「成功的帧」**：带 `error` 对象 + `"result":{"status":"fail"}`。
只看传输层的录制器会以为订阅成功，然后等永远不来的数据。
所以录制器**等待应答并检查**。

### 2.3 Symbol 映射：拒绝猜

`BTCUSDT` **没有数字可切**，`ETHBTC` 的数字属于哪边也不确定。
所以维护报价资产表，在**最后一次**出现处切分（base 也可能长得像 quote）。
**匹配不到就报错**——猜出来的 symbol 会订阅一个永不推送的频道，
而且**失败是静默的**：连接还在，录出来是空文件。

### 2.4 实测：Gate 录制与回放

**录制**（部署服务器，45 秒）：

| 指标 | 结果 |
|---|---|
| 帧数 | 578（1 snapshot + 577 diff） |
| 序列连续性 | **0 gaps** ✓ |
| 重复序列 | **0** ✓ |
| 平均每帧变化档位 | bids 8.21 / asks 5.24 |

**回放**（走 Rust 核心）：

```
frames read       : 578
snapshots applied : 1
diffs applied     : 577
diffs discarded   : 0
sequence gaps     : 0
duplicates        : 0
parse errors      : 0
final book state  : live
best bid / ask    : 50990.3 / 50990.4
spread            : 0.1
```

**核心零改动**——这是「一套帧格式」的价值所在。

---

## 3. 币安合约测试网客户端

### 3.1 签名

```
HMAC_SHA256(secret, "symbol=BTCUSDT&side=BUY&type=MARKET&quantity=0.001&timestamp=...&recvWindow=5000")
```

签名放在 query 的 `signature` 参数，key 放在 `X-MBX-APIKEY` 头。
**签名串就是发送串**——所以客户端只构造一次，签完即发。
`urlencode` 是双方共用的编码方式。

**`-1022` 与 `-2015` 分开保存**：前者签名错，后者签名已过、key 被拒。
两者对应的修复动作完全不同。

### 3.2 金额用 Decimal

数量是币数，step size 是十进制分数。用二进制浮点四舍五入，
订单会落到网格外，被 `-1013` 拒。

格式化**展开指数但保留 scale**：
`Decimal("51990.30")` 保持 `"51990.30"`（不是 `"51990.3"`）。
两者数值相同，但 scale 不是装饰——价格必须落在**由小数位定义的** tick 网格上。

### 3.3 测试网缺失的端点（真实限制）

```
/fapi/v1/account        404 {"code":-5000}
/fapi/v1/balance        404 {"code":-5000}
/fapi/v1/positionRisk   404 {"code":-5000}
/fapi/v1/allOrders      404 {"code":-5000}
```

GET 和 POST **都被拒**。404 消息写着「Method GET is invalid」，
读起来像动词错了，但两种动词都拒——**端点根本没部署**。

两个直接后果：
1. `supports_endpoint()` 必须**按端点自己的方法探测**
   （测试网对「无此路径」和「方法不对」返回**同一个码**，
   用 GET 探 `/fapi/v1/order/test` 会误报为不存在）；
2. **对账无法查余额**。所以 `reconcile()` 显式返回
   `balances_checked: False` 和原因说明，
   而不是返回空列表（空列表读起来像「余额是零」）。

答案按 **host** 记忆——端点是否存在是主机属性，不是调用属性。

### 3.4 行情与交易来自不同主机

合约测试网的 **WS 不响应握手**：TLS 正常（`TLS_AES_128_GCM_SHA256`），
但 `/ws/btcusdt@depth`、`/ws/`、`/stream?streams=` 三个路径都不回 HTTP 状态行。

`data-stream.binance.vision` 的现货 WS **完全正常**（101 + 真实 `depthUpdate` 帧）。

**落地形态**：**行情用现货镜像，交易用合约测试网**。
两者是同一个 BTC 市场，用来验证执行链路正合适。

### 3.5 端到端检查实测（占位 key）

```
[PASS] credentials are present  from the environment
[PASS] the clock is close enough  16ms
[PASS] the market is readable  bid=51686.00 ask=51686.50
[PASS] the trading rules are readable  {'tick_size': '0.10', 'step_size': '0.0001', 'min_qty': '0.0001', 'min_notional': '50'}
[FAIL] the account can be read  the testnet does not deploy /fapi/v1/account; the reconciliation below runs against the order and the fills
[FAIL] a signed order passes the venue's checks  HTTP 401 -2015 Invalid API-key, IP, or permissions for action
```

检查**停在正确的地方**：没有假装下过没下的单；
账户那一步说清**为什么**失败，而不是把限制藏在 PASS 后面。

**没有 `--live` 开关**：主域 451，而且一个能被误指向实盘的检查脚本，
迟早会被误指向实盘。

---

## 4. 本机（大陆网络）对照

| 端点 | 结果 |
|---|---|
| `accounts.binance.com` | DNS 污染到 `99.84.152.x`，TLS 握手失败（exit 35） |
| `data-api.binance.vision` | **同样失败**（exit 35） |

**本机连不上任何币安域名**（DNS 污染）。
录制与交易**必须在海外服务器**执行——与「后续服务器部署到海外」方向一致。

---

## 5. ADR 更正

### 5.1 ADR-0003 的归因被推翻

ADR-0003 写的是「451 说明该 IP 归属地被币安判定为受限辖区」。

**那个归因没有证据支持。** 本轮实测证明：服务器**已经是海外 IP**，主域**依然 451**，
换 `User-Agent` 也是 451，响应体明说是 **`b. Eligibility`（服务条款资格）**。

限制的判据是**账号/主体资格**，不是 IP 地理——**换一台海外机器也解不开**。

ADR-0003 已加更正段，并指出其决定 2 的假设
（「当且仅当部署地点变更且重测得到 200 时启用主域」）**不成立**：
部署地点**已经是海外**，且重测**不是 200**。

同时补了一条 ADR-0003 未预见的反例：**`agent.binance.com` 走 CloudFront，
不受主域 451 影响**——451 是主域的策略，不是币安全站的能力边界。

### 5.2 ADR-0006 的排序修正

| | 排序 |
|---|---|
| 追加实测前 | Gate.io（首选）→ OKX → Bitget → 币安（仅行情）→ Bybit（排除） |
| **追加实测后** | **币安 U本位合约测试网（首选）→ Gate.io → OKX → Bitget → Bybit（排除）** |

币安排最前，是因为它与本项目已在用的 `*.binance.vision` 行情源**同属一家**——
账户与风控模型只有一套，不用同时理解两家的规则。

Gate 从「第一个交易对」降为第二个，但**作为第二行情源的价值反而更高**。

---

## 6. 状态与阻塞

### 6.1 已完成

- [x] 交易所选型实测（5 家 + 币安全域名族）
- [x] ADR-0006 新增，ADR-0003 更正
- [x] Gate.io 行情源（适配器 + 录制器 + 21 个测试）
- [x] Gate 录制实测 + 核心回放验证（0 gap / 簿 live）
- [x] 币安合约测试网客户端（签名 + 交易 + 对账 + 端点探测）
- [x] 币安端到端检查脚本（实测停在正确的位置）
- [x] 307 个 Python 测试通过
- [x] GitHub 推送（27 提交，树一致，未推 0）
- [x] 本地 bundle 备份重建（含当前 HEAD）

### 6.2 唯一的人工步骤（阻塞项）

**需要一个币安 U本位合约测试网的 API key。**

- 生成位置：`testnet.binancefuture.com` 登录后的 API Key 区（旧址，可达）
- 格式要求：key 需 64 字符（否则返回 `-2014` 而非 `-2015`）
- 环境变量：`BINANCE_FUTURES_TESTNET_KEY` / `BINANCE_FUTURES_TESTNET_SECRET`
- **可选**：`BINANCE_FUTURES_TESTNET_BASE`（默认 `https://testnet.binancefuture.com`）

拿到后可一次跑通：
`签名下单 → 成交 → 撤单 → 对账 → 成交明细`

### 6.3 已知限制（不掩盖）

| 限制 | 影响 | 说明 |
|---|---|---|
| 测试网无 `account`/`balance`/`positionRisk` | **无法查余额与持仓** | 对账只能对订单与成交明细 |
| 合约测试网 WS 不响应 | 行情须用现货镜像 | 两者是同一 BTC 市场 |
| 测试网是独立市场 | 价格与实盘不同 | 本项目已实测：同期 BTC 51487 vs 实盘 50990 |
| 测试网可能被重置 | 订单与成交记录可能消失 | 币安对现货测试网约每月重置 |

### 6.4 合规红线（未变）

**交易所准入是业务问题，不是技术问题。**
本轮所有实测只证明「网络可达、端点存在、签名可验」，
**不证明中国大陆主体可以在该所开户**。

接入真实交易 API 需要业务主体、业务模式、部署地域、服务对象与
交易所准入的**法律合规核验与授权**。
**在此之前，只推进测试网与行情接入，不推进任何真实资金路径。**

---

## 7. 下一步

| 优先级 | 事项 | 说明 |
|---|---|---|
| **P0** | 取得合约测试网 key | 唯一的阻塞，一次人工操作 |
| **P0** | 跑通「下单→成交→撤单→对账」 | 拿到 key 后一次跑完 |
| P1 | 跨交易所订单簿微观结构对比 | 币安现货 vs Gate 现货，指标待定义（价差分布/深度衰减/消息速率） |
| P1 | OKX 行情源适配 | 第三行情源；WS 必须 443，REST 用 `openapi.okx.com` |
| P2 | 逐所适配并验证增量对齐 | 各所序列语义不同，不能假设形状相似即行为一致 |

---

## 附：实测命令与环境

- 服务器：`49.51.51.52`（`AS132203`，Santa Clara, California, US）
- 项目目录：`/home/ubuntu/lianghua001`
- 客户端：`curl` + Python `ssl` 裸 socket（WS 握手）
- 记录文件：`data/recordings/BTCUSDT_gate_test.jsonl`（578 行）
- Rust 核心：`.so` 经 C ABI 供 Python 调用（**本轮零改动**）
