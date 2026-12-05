---
title: 玄穹项目总览 · Project Index
type: project-index
company: xuanqiong
owner: 玄穹 CEO (orchestrator)
created: 2026-11-23
tags: [xuanqiong, project-index, 玄穹自有业务线]
---

# 玄穹项目总览

> **本文档定位**:玄穹 CEO 视角的**单一事实源**——玄穹 profile 名下所有项目的清单、状态、阻塞与下一步。
> 口径:项目 = 一条有独立代码仓库或独立决策线的业务线。**跨公司受托任务**单列在 §3,归属不在玄穹。
> 同步关系:Hermes `projects.db` 与本文档 §1/§2 一一对应(2026-11-23 起)。
> 证据规则:状态里的每个数字都必须能从仓库/看板/vault 里复现;查不到就写"未测量",不写 0。

**导航**:[[项目总览]] · [[玄穹]] · [[玄穹 CEO]] · [[玄穹独立站]] · [[LiangHua001]] · [[玄穹 specialists 清单]]
**落账**:`launches/delivery-ledger.md`(交付物落账索引)· [[SEO]] · [[GEO]] · [[独立站建站]]

---

## 0. 一页纸 TL;DR

| 项 | W44 状态 | **W45/当前实测(2026-11-23)** | 判定 |
|---|---|---|---|
| 项目数(玄穹自有) | 4 | **5**(新增 LiangHua001) | 🟢 |
| 项目数(Hermes 已登记) | 0 | **5**(`projects.db` 5 行,已验证落库) | 🟢 |
| 营收 | ¥0(第 10 周) | **¥0(第 11 周)** | 🔴 唯一未被翻案项 |
| 玄穹自有仓库 Phoenix | 0 commit | **0 commit / 0 构建 / 0 部署**;连续第 3 周停滞 | 🔴 |
| 乐龄 laonian | 不存在 | **从 0 到有**:7 决策全拍 + T1/T2 代码 + 报价单 | 🔴🔴🔴 最大增量 |
| **LiangHua001** | 不在项目表 | **已登记为玄穹项目**;45 commit,232 Rust 测试 + 117 Python 全绿,10/10 故障场景,**执行网关已接入 C ABI**;P1 收口 | 🟢 |
| Upwork 出海 | 弹药备齐 | **弹药到位,投递未启动**(11-03 后 5 天零动作) | 🟡 |
| W44 头号「拿齐 3 个授权」 | 提了 4 件 | **0 件落地** | 🔴 P0 连续 2 周未达成 |
| Specialist 业务调用 | 0 次 | **0 次**(连续 3 周) | 🔴 |

**一句话**:项目盘子从 4 变 5、LiangHua001 是唯一一条**有真实技术产出且可验证**的线;但 Phoenix 仍是一具停放 33 天的尸体,营收仍为 0。

---

## 1. 玄穹自有业务线(6 条:5 条已登记 Hermes 项目库 + P-07 jiandu 待登记)

> Hermes 项目 ID / slug 见 `hermes project list`。全部 `archived=0`,`primary_path` 已设。

### P-01 · LiangHua001 ⭐ 归此 profile

| 项 | 值 |
|---|---|
| Hermes 项目 | `p_71d5dc00` / slug `lianghua001` |
| 仓库 | `E:\workspace\LiangHua001`(主分支 `main`,remote `github.com/Guoguoping1008/LiangHua001`) |
| 定位 | 低延迟量化研究与模拟交易平台 —— Rust 核心 + Python 控制面,Python 经 C ABI 调核心 |
| 业务边界 | **只对接币安公开行情**(`*.binance.vision`,见 ADR-0003);离线回放 + 本地 Mock Exchange;**不涉及真实账户/真实下单/真实资金** |
| 归口决定 | 2026-11-23 —— CEO 明确「lianghua001 项目也归到此 profile 下」,此前已由 xuanqiong 持有 decision memo + 2 个 profile skill,但**未进项目库**,本轮补登 |
| 阶段 | **P1 收口 · P2 起手**(2026-11-23 执行网关接入 C ABI) |
| 提交量 | **48 commit**(2026-11-13 → 11-23),其中 **33 个未推 GitHub**(环境无凭据) |

**技术栈与规模**

```
core/     Rust crate lianghua_core —— 延迟敏感热路径
  scale.rs        定点标度(1e-8)
  market_data.rs  币安 Spot 行情解析(纯函数)
  order_book.rs   本地订单簿 + Binance diff-depth 序列校验
  order.rs        订单状态机 + Client Order ID
  risk.rs         预交易风控(强制闸门)
  mock_exchange.rs 本地 Mock Exchange(确定性撮合)
  execution.rs    执行网关(强制风控 + 超时先对账)
  fault.rs        故障注入器(核心零污染)
  reorder.rs      F2 乱序缓冲重排
  virtual_clock.rs D5 虚拟时钟(超时预算与场所延迟分离)
  persistence.rs  持久化状态 + 与交易所对账
  restart.rs / reconnect.rs  F6 服务重启 / F5 断线重连
  strategy.rs     策略运行时(结构上防止未来数据)
  ffi*.rs         6 条 C ABI 边界(订单簿/风控/乱序/会计/策略/**执行**)
  accounting.rs   会计规则(手续费/仓位/盈亏)
py/lianghua/  Python 控制面:core_ffi.py / execution_ffi.py / baseline.py / backtest.py / recorder.py / replayer.py / stats.py
```

**实测状态(2026-11-23 部署服务器全量复核)**

| 验证项 | 结果 | 证据 |
|---|---|---|
| **Rust 单元测试** | **232 passed / 0 failed** | 部署服务器 `cargo test --release --features c-abi`;本机 scratch crate 独立复验同样 232 全绿 |
| **Python 测试** | **117 passed / 0 skipped** | 部署服务器(有真实录制);本机 114 passed / 3 skipped |
| **故障注入(真实录制)** | **10/10,0 静默错误,0 未检测** | `fault_report --recording`,exit 0 |
| 故障注入(合成 fixture) | 10/10,exit 0 | |
| 构建 | `cargo build --release --features c-abi` exit 0,45.15s | `nm -D` 确认 13 个 `lh_execution_*` 全在 .so |
| 同步复核 | **87 相同 / 0 不同 / 0 远端缺失** | `scripts/lh_diff.py` 逐文件 sha256 |
| 基准回归 | apply_diff **47.79~49.36ns**(基线 48.78ns) | 未回归;首次跑的 56.75ns 是冷启动 artifact,两次复跑纠正 |
| clippy | 0 error,新模块 0 warning | |

> **P0 闸门关闭**:W49 遗留的 19 个 Rust 测试(策略引擎 9 + 会计 10)**此前从未在任何环境执行过**,现已在服务器上真的跑过。

**本轮新增:执行网关接入 C ABI**

W49 报告的缺口 6 —— 「执行网关本身尚未暴露给 Python」—— 已关闭。
新增 `core/src/ffi_execution.rs`(13 个导出)+ `py/lianghua/execution_ffi.py`。

三条不可破的约束:

| # | 约束 | 为什么 |
|---|---|---|
| 1 | **风控闸门不可绕过** | 唯一入口 `lh_execution_submit` 调核心自己的 submit;**没有** "submit without risk" 入口,也**不把风控引擎交给调用方** —— 检查顺序是契约 |
| 2 | **簿必须是簿** | 接的是订单簿句柄,不是"状态 + 中间价";核心从书本身读有效性与中间价,传状态等于把判断搬回调用方 |
| 3 | **超时不是拒绝** | `Timeout` 是独立 outcome,对账是独立调用;折叠进"拒绝"会让调用方盲目重投,而那笔订单可能已在交易所 |

**一个必须挡住的旁路**:核心风控的可交易性检查在 `if let Some(book)` 里面 ——
**传 `None` 会跳过这个检查**。既有调用方全传 `Some(&book)`,但这条边界是
第一个能传 `None` 的调用方,所以**边界拒绝空簿**。

> **通用教训:新加的边界是既有代码碰不到的新路径,新路径必须是安全的那条。**

**实测性能基线(2026-11-13,服务器 49.51.51.52,EPYC 9754 2vCPU)**

| 基准 | p50 | p99 | 样本 |
|---|---:|---:|---:|
| order_book/apply_diff_1_level | 48.78 ns | 49.14 ns | 100M |
| market_data/parse_depth_diff_20x20 | 9.27 µs | 9.35 µs | 525K |
| order_book/quote_top20 | 88.45 ns | 89.96 ns | 57M |
| execution.signal_to_risk | 0.16 µs | 0.29 µs | 5000 |
| execution.risk_to_gateway | 0.93 µs | 15.73 µs | 4500 |

> **结论**:JSON 解析是热路径最大成本(比订单簿贵 ~190×),**暂不迁 SBE** —— 触发条件(`解析耗时 × 目标消息速率 > 热路径预算 10%`)当前不成立。
> 内部热路径 p99 < 1ms 目标余量充足。**这是工程目标,不是交易所 API 承诺,也不是已实现盈利。**

**架构决策(ADR)**

| ADR | 主题 | 状态 |
|---|---|---|
| ADR-0003 | 币安端点选择(vision 域,主域 451 属辖区限制非封禁) | Accepted |
| ADR-0004 | 故障注入策略(10 场景,双基线) | Accepted |
| ADR-0005 | Python 调 Rust 核心(C ABI,ABI 版本必须校验) | Accepted |
| ADR-0006 | 交易所接入选型实测(币安/OKX/Gate/Bitget/Bybit) | Accepted |

**周报轨迹**:`W46 低延迟量化性能周报` → `W47 BaselineV1 性能基线` → `W48 P0-B 故障注入与恢复验证` → `W49 P1 策略引擎与 FFI 边界验证` → `W50 执行网关接入与服务器实测验证` → `W51 真实行情长录制与多策略参数研究` → `W52 恢复链路暴露给 Python` → **`W53 两个边界缺陷修复 + 通道复核`**

> 周报正文:`docs/reports/weekly/`(活文档)/ `xuanqiong/archive/lianghua001/`(2026-12-05 快照,13 份)。
> ADR-0006 的归因更正了 ADR-0003:451 是平台资格策略,不是 IP 辖区问题。

**已抓出并修复的真实缺陷(值得单独看 —— 全部是"缺失的检查"型)**

> **W53 新增两条**(2026-12-05):
> 8. **panic 可穿过 FFI 边界** —— 守卫 `guarded` 返回 `c_int`,所以返回 `LhBuffer`/`i64`
>    的导出**根本用不了它**,27 个导出(含下单路径 `lh_execution_submit`)无 `catch_unwind` 保护。
>    修法:守卫按返回类型分三份(`guarded`/`guarded_buffer`/`guarded_value`),
>    **76 个导出 72 个受保护**,4 个按设计豁免(3 个读错误槽,包了会把要返回的消息清掉;1 个返回常量)。
>    附带发现:`guarded` 曾在 5 个文件各有一份且**行为已漂移**(ffi.rs 那份清错误槽、其余不清)→ 合并为一份。
> 9. **e2e 检查的 settle 步骤无条件报 PASS** —— 订单挂在市场外本就不该成交,
>    `wait_for_order` 超时**返回最后状态**而非抛异常,于是「还在 working」被报成「已成交」。
>    后面 `reconcile` 兜住了整体结果,但**那一行是读者会照着行动的假话**。

1. **FFI-1 越界读**:`lh_last_error()` 返回 Rust `String::as_ptr()`,**String 无尾部 NUL**,Python `c_char_p` 一直扫到堆里的 0 字节 → 无界越界读。症状:单跑通过、全量跑随机失败(8/12 次消息带垃圾字节)。修法:`set_error` 存消息时补 NUL。ABI 签名不变。
2. **Windows `.exe` 后缀致 6 个 parity 测试静默 skip**:`target/release/parity` 在 Windows 上是 `parity.exe` → 找不到 → `pytest.skip` → **报告全绿,实际一次都没比对过**。修法:`_rust_binary()` helper + 找不到时 `pytest.fail()` 而非 skip。
3. **市价单不按方向取价**:`match_pending()` 买卖都用 `best_ask` → **每一笔市价卖单被抽走整个价差**。限价单分支一直是对的所以没被发现 —— 市价单匹配根本没有测试。修法:`Buy → best_ask`,`Sell → best_bid`,并给两个方向各加断言。
4. **定点标度错 1e8 倍**:`qty_raw × price_raw` 是 1e-16 标度,直接跟 1e-8 比 → 敞口检查静默失效(5000 笔全拒,accepted=0)。修法:统一走 `risk::exposure_notional_raw()`。
5. **i64 溢出**:25 BTC × 69400 = 1.7e22 > i64::MAX → 溢出把正数变负 → **限额检查静默失效**。修法:i128 + 饱和。
6. **录制顺序错**:先取 REST 快照再连 WS → 丢 257 个 update id → 46 帧全判缺口、簿 `invalid`。修法:按币安官方顺序(连 WS 缓冲 → 取快照 → 丢 `u <= lastUpdateId` → 应用剩余)。

> **共同教训**:6 个缺陷里 4 个只有在真实数据或跨语言一致性测试下才暴露。**纯合成数据测试全绿时,系统仍然是错的。**
> **缺失的检查比错误的检查更危险** —— 错误的检查至少会让某个测试失败,缺失的检查永远不会失败。

**当前缺口(按优先级)**

| # | 缺口 | 优先级 | 状态 |
|---|---|---|---|
| 1 | 策略引擎 + 会计的 19 个 Rust 测试需在服务器跑一次完整 `cargo test` 确认 | **P0** | ❌ 本机已跑通 223(含新增),**服务器端未复验** |
| 2 | parity 测试 build 失败路径仍 `skip`(应 `fail`) | P0 | 🟡 二进制缺失那条已改 fail,build 失败那条仍 skip |
| 3 | 执行网关本身尚未暴露给 Python(下单/超时/对账) | P1 | 未做 |
| 4 | 跨语言错误传递仍是字符串,非结构化错误码枚举 | P2 | 未做 |
| 5 | Prometheus / Grafana 未接入 | P2 | 未做 |
| 6 | 跨端点一致性验证(ADR-0003 风险 R1) | P1 | 未做 |
| 7 | 合规意见与交易所准入 | — | **仍未取得** |
| 8 | 部署 IP 被币安判定为受限辖区 → **若接交易接口,部署地点本身必须重新评估** | — | 风险已登记 |

**凭证纪律**:服务器密码只走环境变量 `LH_SSH_PASSWORD`,不入库、不入日志、不入报告。

**相关文档**
- 决策 memo:`launches/lianghua001-baseline-v1-decision-memo.md`(4 张决策卡 + Baseline V1 实测 + 遗留风险)
- Profile skill:`lianghua001-dev-environment`(构建/压测环境铁律)、`trading-system-safety-invariants`(通用安全不变量)

---

### P-02 · Phoenix 独立站 🔴 停滞第 3 周

| 项 | 值 |
|---|---|
| Hermes 项目 | `p_03635411` / slug `phoenix-site` |
| 仓库 | `E:\workspace\geo`(Astro) |
| 定位 | 玄穹主营独立站 + SEO/GEO 双轨增长 |
| **当前状态** | **0 commit / 0 构建 / 0 部署**;`git remote -v` **为空**;`dist/` 仍是 **2026-10-07 16:44** 产物;`phoenix.xuanqiong.com` **DNS 不解析** |

**历史已交付(W43,可复现)**
- `astro check` **0 errors**;`dist/` **32 页**
- `llms.txt` 4452B / `llms-full.txt` 3659B / `mcp-actions.json` 4707B / `robots.txt` 629B / `sitemap-index.xml` 235B 全齐
- JSON-LD `sameAs` **四平台 handle 一致**(GEO 基础已打好)

**阻塞(全需 CEO 拍板/给凭证,不可绕过)**
1. **域名** —— `phoenix.xuanqiong.com` DNS 不解析
2. **部署目标 + token** —— `git remote` 为空,**禁止凭空造 remote**
3. **gddevllin GEO 报告报价** —— 已连续 **11 周未发**(纯发送动作,不需要任何凭证,却一直没做)

**相关文档**:`launches/phoenix-launch-plan.md`、`phoenix-seo.md`、`phoenix-seo-decision-memo.md`、`phoenix-site-status.md`

---

### P-03 · 乐龄 laonian 🔴🔴🔴 玄穹自有最大增量

| 项 | 值 |
|---|---|
| Hermes 项目 | `p_8ea026ca` / slug `laonian` |
| 仓库 | `E:\workspace\laonian` |
| 定位 | MCN 账号保全业务线 —— **轻客户端 + MDM 分发通道** |
| 当前阶段 | 已过需求 → 决策 → 代码 → 报价,四段闭环跑通 |

**W45 产出(2026-11-06 → 11-08)**
- 11-06 17:26 建仓(25 commit / 84 文件)
- 11-07 MCN 账号保全台账 + 报价单
- 11-08 **决策卡 v2 拍板** + T1/T2 代码交付 + D4 选型报告

**7 项决策(全部拍板)**

| # | 决策项 | 拍板结果 |
|---|---|---|
| D1 | 是否立项 | ✅ A 有条件立项 —— 先做 A1 客户访谈 |
| D2 | P0 投入范围与预算 | ✅ A 轻客户端 + MDM 分发通道(4-6 人日) |
| D3 | 定价方案 | ✅ A 14 天试用 / 8 折年付 / 实施费首年全免 |
| D4 | 是否承接终端深度管控 | ✅ **D 路线不做** —— 小米 2025-12-30 移除 Bootloader 解锁申请入口,root 在**采购层面**就已死 |
| **D5** | 试点客户来源 | ⏳ **待 CEO 指定客户 —— 唯一仍阻塞项** |
| D6 | 私有化部署是否进 V1.0 | ✅ 不做,但预留 MDM 对接接口 |
| D7 | 工作机管控深度 | ✅ P0 做 A(采集)+ P1 做 B(管控),C 应急,D 不做 |

**决策质量**:D4 之所以当天落定,是因为**调研报告先于拍板完成** —— 小米移除解锁入口 / Shizuku 在 Android 12 免 root 自启被 gate / `maven.rikkat.dev` 全球 NXDOMAIN,三条都是**可验证事实**而非判断题。**这是目前唯一一处「CEO 拍板 + 事实先行」没有冲突的决策。**

**待办**:D5 试点客户指定 → A1 客户访谈 → 报价单落地。

---

### P-04 · Upwork 出海变现 🟡 弹药到位,投递未启动

| 项 | 值 |
|---|---|
| Hermes 项目 | `p_af6f98c0` / slug `upwork-opc` |
| 仓库 | `E:\workspace\upwork` |
| 主体决策 | **Freelancer 不改 Agency**(资料页路径) |
| 定位 | **AI Orchestrator,非 AI Engineer** |
| 定价 | L0 $150 / L1 $900 / L2 $2,500 |

**已完成**
- 账号建立(guoguoping@gmail.com),资料页 **16 项完成**
- **W-8BEN 提交并改对**:地址→个人居住地 / Line 6a TIN→本人 18 位身份证号 / Line 8 DOB→MM-DD-YYYY(写 YYYY-MM-DD 是最常见退表原因)
- 岗位 2 提案终稿 **845 词,13 项核对全 PASS**
- 10 份战略/弹药/提案文档

**未动**:11-03 之后 **5 天零动作** —— 弹药齐了,投递没启动。

**方法论**:`skill xuanqiong-career-assets-ammunition`(references/overseas-freelance-platform.md = 平台机制 + 选赛道 + 竞价池 + 税务收款闸门 + 主体路径)

---

### P-05 · uumit 市场侦察 🟢 持续(红狐执行)

| 项 | 值 |
|---|---|
| Hermes 项目 | `p_d7e70976` / slug `uumit-recon` |
| 仓库 | `E:\workspace\uumit` |
| 执行方 | 红狐 honghu(玄穹跨公司线) |
| 最近报告 | `RECON_LATEST_20261024_cron67.md`(2026-10-24) |

**实测结果**:在架 20 条 → 过门 5 条 → **真需求 1 条**;账户 320 UT 零变化;连续 6 轮零申请零提现。

**honghu board 任务**:侦察兵 7 天复盘(done)/ 试接 1 单(blocked)/ 补账号资料(blocked)/ 回查旧 B 烂摊子(done)

---

### P-07 · jiandu 自律监督官 🟡 结构待改造(2026-12-05 新增)

| 项 | 值 |
|---|---|
| Hermes 项目 | **未登记**(待拍板后补登 `projects.db`) |
| 仓库 | `E:\workspace\jiandu`(main,remote `github.com/Guoguoping1008/jiandu`,commit `62200d5`,私有) |
| 定位 | 押金对赌型「自律监督」虚拟服务,国内平台直销(闲鱼/小红书/微信);源手册 51 页 PDF |
| 主体 | **玄穹云坊科技有限公司**(2026-12-04 确认:已注册 + 已开公户 + 有开发能力) |
| 阶段 | 可行性已评完,**结构改造未启动**;10 人小样本未跑 |
| 决策 memo | `launches/jiandu-自律监督官-decision-memo.md` |

**一句话**:需求真实、价格带吻合(6.6 元/天 vs 竞品 6–10 元/天)、交付可自动化;但手册收益表用错退款口径(宣称毛利 12,935,复算 6,786–10,089)、工时低估 27%(100 人 62 小时/月而非 45)、50% 准备金在全勤率 50% 时即破线;合规风险在「押金对赌」结构而非文案。**建议混合结构(陪伴 99 为主 + 挑战 ≤30%):毛利只差 35 元,押金池降 70%。**

**P0(不改不能启动)**:①收益模型换阶梯退款口径 ②准备金率提到 70%–80% 或专户隔离 ③收入重心移到服务费 ④企业商户号收款,不做微信私收押金 ⑤打卡验证升级(截图+随机视频抽查+第三方 App 数据)⑥协议删「概不退还」式表述 ⑦10 人小样本实测全勤率 ⑧律师专项确认赌博认定与吸收公众资金边界。

**止损线**:样本全勤率 >50% → 切混合结构;退款率 >60% → 停售挑战款;单期押金池 >2 万元 → 停招;押金余额/应退覆盖率 <100% → 停收新押金。

**证据**:所有数字由代码按手册自身条款复算,外部数据均记 URL(见决策 memo §13)。状态里查不到的写「未测量」,不写 0。

---

## 2. 无代码仓库的知识型项目(1 条)

### P-06 · 《深入理解 AI-Agent》学习落地 🟢 已闭环

| 项 | 值 |
|---|---|
| 仓库 | 无 —— 纯 vault 资产,位于 `library/深入理解AI-Agent-设计原理与工程实践/` |
| 内容 | 10 章学习笔记 + 11 张概念卡 + 原文全文(**34 个 .md**) |
| 核心概念 | Harness 工程 / 上下文工程 / Agent 状态栏 / Agent 评估四环节 |
| 决策 memo | `launches/ai-agent-book-学习落地-decision-memo.md` —— 5 项 go/no-go + 90 天序列 |

> 该项目无 Git 仓库,故未进 Hermes 项目库(项目库要求 primary_path 为实体目录)。**已在此登记,保持口径完整。**

---

## 3. 跨公司受托任务(归属不在玄穹,单列)

| # | 任务 | Kanban ID | 委托方 | 执行方 | 状态 |
|---|---|---|---|---|---|
| C-1 | 为玄穹独立站设计 RAG 知识库架构(顾问任务) | `t_aaf76b60` | 玄穹 | 青芒 qingmang | ✅ done |
| C-2 | 独立站 SEO + GEO 双轨,从 0 到 1 | `t_4e0b58da` | 玄穹 | 玄穹 | ✅ done |
| C-3 | SEO/GEO 增长方案 | `t_3cd32cbd` | 玄穹 | 玄穹 | ✅ done |
| C-4 | Swarm:Phoenix Launch Plan(4 家 profile 并行出方案) | `t_696a4510` | 玄穹 | 玄穹 | ✅ done |
| C-5 | Synthesize swarm outputs | `t_a5673598` | 玄穹 | 玄穹:orchestrator | ✅ done |
| C-6 | Verify swarm outputs | `t_847af454` | 玄穹 | 青芒:orchestrator | ✅ done |
| C-7 | 优化玄穹独立站首页 LCP 性能(测试任务) | `t_0fec9e2a` | 玄穹 | 玄穹 | ✅ done |
| C-8 | uumit 市场只读侦察 | 见 P-05 | 玄穹 | 红狐 honghu | 🟢 持续 |
| C-9 | Phoenix 后端 + 监控 | `t_7b83deef` | 玄穹 | 农丰源 nongfengyuan | ✅ done |
| C-10 | 小程序端落地 | `t_1143961b` | 玄穹 | 农事 nongshi | ✅ done |

> 这些任务已在各公司 vault 的 `kanban/` 落库。**玄穹作为委托方,不在此收交付物所有权。**

---

## 4. 看板状态(2026-11-23 实测)

| Board | 任务总数 | 玄穹相关 | 备注 |
|---|---:|---|---|
| `default` | 25 | 5 条 assignee=xuanqiong(全 done) | 另 15 条 EPIC 无 assignee(归档)、5 条归青芒/农丰源/农事 |
| `honghu-uumit` | 4 | 0 | 2 done / 2 blocked |
| `nongshitong-v2` | 122 | 0 | 全部 done,但 **assignee 全 NULL** → 落库时全 SKIP(源数据孤儿,非错误) |

**玄穹 vault `kanban/`**:9 个笔记,全部 `done-` 前缀。
**kanban-sync-pull 机制**:553 completed + 67 failed(失败集中在 11-05 ~ 11-08,**需查因**);玄穹新下达任务 0。

---

## 5. 当前阻塞与未决(跨项目汇总)

| # | 事项 | 归属项目 | 状态 |
|---|---|---|---|
| B-1 | **D5 试点客户指定** | 乐龄 | 🔴 唯一阻塞业务推进的动作,需 CEO |
| B-2 | **域名 + 部署目标 + token** | Phoenix | 🔴 缺 remote 就无法上线,需 CEO |
| B-3 | **gddevllin GEO 报价连续 11 周未发** | Phoenix | 🔴 纯发送动作,不需要任何凭证 —— 最不该卡的一项 |
| B-4 | 玄穹自有 decision-memo v1.2 / v1.3 未签 | 全局 | 🟡 累计 64 天 |
| B-5 | 5 个 P1/TD 累计逾期 | 全局 | 🔴 已恶化至 55~57 天 |
| B-6 | 服务器上 Rust 测试未复验 | LiangHua001 | 🟢 **已关闭**(2026-11-23,232 全绿) |
| B-7 | 交易所合规意见与准入 | LiangHua001 | 🔴 未取得 —— 行情可用 ≠ 账户准入可用 |
| B-8 | 部署 IP 属受限辖区 | LiangHua001 | 🔴 接交易接口前必须重评部署地点 |
| B-12 | **LiangHua001 33 个 commit 未推 GitHub** | LiangHua001 | 🔴 环境无 GitHub 凭据,`git push` 需交互式输入 —— 需 CEO 提供 token |
| B-13 | 执行网关未接入 `backtest.py` | LiangHua001 | 🟡 策略意图还没真正走风控+撮合+对账 |
| B-14 | parity 测试 build 失败路径仍 `skip` | LiangHua001 | 🟡 修了一半(缺失二进制那条已改 `fail`) |
| B-9 | ADR-004(DDD 重构)状态仍 "Proposed" | 青芒(跨公司) | 🔴 代码已上生产,决策未转 Accepted |
| B-10 | siliao 全部 66 commit 署名 nongshi-cto 但决策者写 qingmang | 跨公司 | 🔴 署名与决策者不一致,需二选一 |
| B-11 | `nongfengyuan/YLyxCloud` 未 push | 农丰源(跨公司) | 🔴 生产仓 CI 从未真跑是系统性风险 |

---

## 6. 下一步建议(按一个时期一个头号优先级)

**头号:Phoenix 域名 + 部署目标 + token —— 一次性解掉 B-2/B-3,让独立站从"停放 33 天的尸体"变成有 commit 的活项目。**
理由:它是玄穹**主营业务**(建站 + SEO/GEO),所有其他项目都是支线;且 `dist/` 里已经有能上线的产物,缺的只是"让它能上线"这一个动作。

**并行(不改头号,但都是纯执行动作)**
1. 乐龄 **D5 指定试点客户** → A1 客户访谈
2. LiangHua001 **服务器跑一次完整 `cargo test`** → 223 全绿复核
3. **发出 gddevllin GEO 报价**(11 周了,一个邮件的事)
4. Upwork **投递岗位 2 提案**(弹药齐了,只差按下发送)

**不要做**
- 不要给 Phoenix 凭空造 remote
- 不要在没有合规意见前碰任何真实交易接口
- 不要为让 lint 过而重排无关文件(LiangHua001 的 ruff 现有 47 个既有错误,红了不代表是你改坏的)

---

## 7. 维护规则

1. **状态必须可复现**:每个数字都能从仓库/看板/vault 里查到。查不到写"未测量",不写 0。
2. **项目归属唯一**:一条项目只能属一家公司。跨公司受托任务进 §3,不进 §1/§2。
3. **Hermes 项目库与本文档同步**:新增/归档项目时,两边同时改(`hermes project create/archive` + 改本文档)。
4. **周报只引用本文档 + `launches/delivery-ledger.md`**:索引里没有的,要么补登,要么不写。
5. **坏消息传播快于好消息**:停滞、逾期、营收 0 这类事实要写在最前面,不要埋在后面。

---

> 创建:2026-11-23 · 玄穹 CEO(编排者)
> 变更:建立时同时把 LiangHua001 从"散落在 launches/ 的决策 memo"升级为**玄穹自有业务线 P-01**,并在 Hermes `projects.db` 补登全部 5 条自有项目(此前该表为空)。
> 变更:2026-12-05 新增 **P-07 jiandu 自律监督官**(决策 memo:`launches/jiandu-自律监督官-decision-memo.md`);**尚未登记进 Hermes 项目库**,待 CEO 拍板结构改造后补登。
