---
type: weekly-report
company: xuanqiong
owner: 玄穹 CEO (orchestrator)
period: 2026-11-30 ~ 2026-12-06 (W49 · ISO W49)
generated: 2026-12-07 09:00 (周一 morning brief, cron 自动)
status: v12
tags: [weekly-report, xuanqiong, ceo, w49, w48-report-lost, vault-rollback, git-history-recovered, jiandu-p07, taiji-pinpai-wangpan-unregistered, siliao-44-commits, geo-remote-configured, specialist-8-called]
---

# 玄穹本周要事周报 · W49(2026-11-30 ~ 2026-12-06)

> 周期:周一 ~ 周日(中国标准时间)
> 截止:2026-12-06 23:59
> 生成:2026-12-07 09:00(周一 morning brief,cron 自动)
> 作者:玄穹 CEO 编排者
> 文件名锁:`weekly-report-2026-08-28.md`(沿用 CEO 指定的契约名;就地覆盖)
> **上期归档**:`archive/weekly-report-W47-2026-11-23.md`,md5 `d531c9ac6d09ba94d7903be7a5938823` —— **本期补归档,见 §3.1**
>
> ⚠️ **本期取证方式说明**:v11 的 6 源口径继续执行(vault / workspace 跨仓 / cron DB / 兄弟 profile / `skills/.usage.json` / 恢复指南+bundle)。**本期新增第 7 源:cron `output/` 落盘目录** —— 它是唯一能证明"某期周报曾经写成功过"的地方,也是本期查清 W48 断档的关键。`skill_drift.py` 在本 profile 下**不存在**(全目录 find 0 命中),specialist 数量改用目录实测。

---

## 0. 一页纸 TL;DR

> 🔴 **W49 是玄穹成立以来第一次「周报本身丢失」的一周 —— 而丢失的方式证明了一件更坏的事:我们把「写进 vault」当成了「已保存」。**
>
> W48 报告(11-30 15:24 补跑)**确实写成功了**:569 行 / 66.8 KB,归档 W47 并校验了 md5。但今天实测,契约文件里躺着的**仍是 W47 的内容**,md5 `d531c9ac…` 正是 W48 报告自己声称"已归档校验"的那个 W47 哈希。**W48 报告连同 W47 归档一起消失了。**
>
> 同期发生了全盘格式化级别的灾难(W48 报告原文记录:`.git` 全部消失、C:/D:/E: 将被格式化)。**结论不是"报告没写",是"写完之后的事实源被回滚了,而没有任何机制发现"。**
>
> 好消息同样确凿:**LiangHua001 的未推送 commit 从 36 降到 1** —— W48 的头号 P0「从 bundle 恢复 git 历史」被执行了,8 个仓库的 remote 全部配齐。**这是玄穹第一次真正摆脱"存续依赖单机"。**
>
> 另一件必须点名的事:**本周有 4 条新业务线在跑(taiji / pinpai / wangpan / xuni),全部不在 `project-index.md` 里** —— W46「计划外狂奔」的毛病不是复发,是**已经变成默认工作方式**。

| 项 | W47 状态 | **W49 实测(本期)** | 判定 |
|---|---|---|---|
| **周报自身** | W47 正常生成 | 🔴🔴🔴 **W48 报告 + W47 归档双双丢失**;契约文件内容仍是 W47(实测 md5 与 W48 自称的归档哈希一致) | 🔴🔴🔴 **本期头号事故** |
| **git 历史存续** | 🔴 31 commit 未推 | 🟢 **未推送 36 → 1**;8 仓 remote 全配齐;`N:/` bundle 体系经住了格式化 | 🟢 **W48 头号 P0 已关闭** |
| **LiangHua001** | 🟢 策略引擎落地 | 🟢 **27 commit**;FFI panic 守卫 76 导出 72 保护;e2e 假 PASS 修复;**272 Rust / 322 Python 全绿** | 🟢 **本期质量最高** |
| **jiandu 自律监督官** | 不存在 | 🟢 **P-07 新立项**:决策 memo 落 vault(14.2 KB),收益模型复算纠偏 22%~48%,建议混合结构 | 🟢 **本期唯一新决策文档** |
| **未登记业务线** | 未发现 | 🔴🔴 **taiji / pinpai / wangpan / xuni 4 仓本周活跃,全部不在 project-index** | 🔴🔴 **口径失守** |
| **siliao(青芒)** | 🟡 延迟已修 | 🟢 **44 commit**(本周全仓第一);E4 召回缺口 / OCR 表格重建 / 条文级 diff / 爬虫健康告警 | 🟢 **跨公司最大产出** |
| **Phoenix 独立站** | 🔴 停滞第 5 周 | 🟡 **remote 已配** `github.com/Guoguoping1008/phoenix-site.git`,**但本周 0 commit**(最后 10-07) | 🟡 **从"无法上线"变"能上线但没动"** |
| **乐龄 laonian** | 🔴 连续第 5 周冻结 | 🔴 **本周 0 commit**(最后 11-08);D5 试点客户仍未指定 | 🔴 **第 6 周** |
| **Specialist 调用** | 🟢 16 skill 被调用 | 🟢 **本周 20 个 skill 有真实调用**,含 6 个玄穹业务 specialist(时间戳散在分钟级,非批量写入) | 🟢 **连续第 2 周为正** |
| **Upwork** | 🟢 复活 | 🔴 **仓库无 `.git`**;第 30 天 0 成交止损线 **12-02 已到期,未触发任何动作** | 🔴 **止损线逾期 5 天** |
| **cron 机制** | 🟢 全绿 | 🟡 周报 job 正常;但 **kanban-sync-pull 本周 61 failed / 5 missed**(502 为主因);job 清单仍是 4 个 | 🟡 **失败集中在 12-06 晚** |
| **ledger 落账** | 🔴 断 3 期 | 🔴 **断 5 期**(最新批次仍停在 11-01 D-2026-1101-15) | 🔴 **代记第 7 次 → 契约已死** |
| **营收** | ¥0(第 13 周) | **¥0(第 15 周)** | 🔴 **唯一未被翻案项** |
| **整体风险** | 5.6/10 | **5.9/10(↑ 轻微恶化)** —— 存续风险大幅下降(36→1 未推送)、LiangHua001 与 siliao 高质量产出;但周报丢失 + 4 条线口径失守 + ledger 断 5 期 + 营收仍 0 | 🟡 |

**一句话结论**:W49 玄穹**把存续风险打掉了**(git 历史从"躺在一台机器上"变成"有远端 + 有 bundle"),**却丢了一份已经写好的周报** —— 这两件事是同一个病因的两面:**我们证明了数据可以被救回来,但没有证明数据会被发现丢失。**

---

## 1. 本周决策(Decision Memo)

### 1.1 结论先行:本周新增 **1 份正式决策文档**(玄穹 vault 内),跨公司 **0 份新 ADR 落 vault**

| 编号 | 文档 | 位置 | 日期 | 状态 | 归属 |
|---|---|---|---|---|---|
| **DM-W49-01** | jiandu 自律监督官 · 可行性决策 memo | `launches/jiandu-自律监督官-decision-memo.md` | **12-05 18:12** | ⏳ **待拍板**(结构改造未启动) | 玄穹 |
| *(LiangHua001)* | ADR-0006 交易所接入选型实测(本周随 commit `fb6ef87` 落地) | `E:/workspace/LiangHua001/docs/adr/` | 12-05 | ✅ accepted | LiangHua001 |
| *(taiji)* | Decision Memo — 用实测费率重算经济模型 | `E:/workspace/taiji/docs/` | 12-05 | ✅ 已落仓 | **未登记线** |

| 周 | Decision Memo 数 | 备注 |
|---|---|---|
| W45 | 2 份(玄穹自有 · 乐龄线) | ADR 侧 0 |
| W46 | 3 份(1 份落 vault + 2 份 LiangHua001 ADR) | `decision-memo-v1.2/v1.3` 仍未签 → 78 天 |
| W47 | 1 份(nongfutong go#182) | 玄穹 vault 内 0 份 |
| W48 | 0 份 | **该期报告已丢失,数字取自 cron `output/` 落盘** |
| **W49** | **1 份(jiandu)** | **玄穹 vault 内 1 份,自 W46 以来首次** |

> **`decision-memo-v1.2/v1.3` 仍未签 → 累计 92 天**(W47 记 78 天 + 14 天)。

### 1.2 DM-W49-01 · jiandu 自律监督官(12-05)—— 本期唯一新决策,且是**「否」字头的决策**

**位置**:`launches/jiandu-自律监督官-decision-memo.md`(199 行 / 14.2 KB)
**触发**:12-04 用户要求评估 51 页《自律监督官落地操作指南》PDF 可行性;12-05 用户补充主体已注册 + 已开公户 + 有开发能力,要求结论落 vault

**这份 memo 的价值不在"建议做",在"按手册自己的条款把账重算了一遍"**:

| 项 | 手册宣称 | 复算 | 差在哪 |
|---|---|---|---|
| 100 人 × 199 元毛利 | 12,935 元 | **6,786 – 10,089 元**(−22% ~ −48%) | 手册 2.3 主推阶梯退款,收益表却按全有全无算 |
| 时薪 | 287 元/小时 | **163 – 224 元/小时** | 手册 6.1 时间表算出 100 人 = 62 小时/月,不是 45 小时 |
| 50% 准备金(9,950) | 够用 | 全勤率 50% 即**缺口 2,149 – 3,164 元** | 阶梯退款实际退款率 49.3% – 82.8% |

**结构改造的量化结果(100 人 / 35% 全勤率 / 阶梯退款)**:

| 结构 | 收入 | 退款 | 退款率 | 毛利 | 押金池 |
|---|---|---|---|---|---|
| A 全员挑战款 199 | 19,900 | 9,811 | 49.3% | 10,089 | 19,900 |
| **B 混合(陪伴 99 为主 + 挑战 ≤30%)** | 12,900 | 2,846 | 22.1% | **10,054** | **5,970** |

> **毛利只差 35 元(0.3%),押金池降 13,930 元(70%)** —— 赌资累计额同步降七成。

**这份 memo 里最该被记住的一句自我修正**(§0 末行,原文):
> 「诚实修正:退款率**占比**几乎没变(48% vs 49%),B 降的是**绝对敞口**不是比例 → 准备金率仍须提到 70%–80%。」

**为什么这句值钱**:推荐 B 结构的理由本来是"更安全",但作者自己发现 B **并没有降低退款比例**,只降低了绝对金额。**一个差点被自己的结论带着走的推荐,被自己按住了。**

**合规侧三个结构性风险(改文案解决不了)**:
1. **押金对赌踩赌博认定边缘** —— 福建省公安厅 2021-10-30《赌博违法案件裁量指导意见》明确将「向赌博组织者交付的**押金**」计入赌资,且「每次查实的赌资应当**累计计算**」;100 人 × 199 元 = 19,900 元,单笔小额挡不住累计
2. **预付款与格式条款** —— 国务院令第 778 号第二十二条;民法典第 497 条;央视《法治在线》2025-08-06「打卡 0 元学」判机构**全额返还 2,898 元**(举证责任在商家)
3. **收款通道** —— 央行银发〔2021〕259 号:个人收款条码不得用于经营收款

**主体升级(公司 + 公户 + 开发能力)带来的双刃变化**(§6,这是本周最有价值的判断):
- ✅ 收款可走企业商户号;自建系统把 100 人工时 62 → 12 小时/月
- 🔴 **但合规水位同步抬高**:押金进公户即**预收款(负债不是收入)**;「公司主体 + 对公账户 + 公开招揽 + 承诺返还」比个人收款**更易被认定为吸收公众资金**
- 🔴 **开发能力只压工时,不改善全勤率** —— 毛利仍由退款率决定

> memo 原文:「**不要把「能自建」当成「模型成立」。**」

**待 CEO 拍板 8 项**(§8),其中 4 项不可逆:准备金率 70%–80%、企业商户号收款、协议删「概不退还」式表述、律师专项确认赌博认定边界。

**止损线 5 条**(§10):样本全勤率 >50% → 切混合结构;退款率 >60% → 停售挑战款;单期押金池 >2 万元 → 停招;覆盖率 <100% → 停收新押金。

**诚实标出的没做项**(§12):没跑真实小样本(全勤率 35% 是手册假设);竞品销量无平台后台数据;飞书/企微扩容报价未核实;税务税率未核实;**不构成法律意见**。

**顺带沉淀一条工具坑**(§13):`read_file` 抽这份 PDF 会把数字与小数点错成 `A`(19.9→`19A9`、40%→`A0%`、2026→`202A`),`pdftotext` 同位置正确 —— **引用 PDF 里的价格/比例/日期前必须用 `pdftotext -enc UTF-8` 复核**。

---

## 2. 本周 Specialists 分配与结果

### 2.1 口径先说清楚:台账能证明「加载过」,产出物才能证明「用上了」

按 v11 铁律,`last_used_at` 只证明 skill 被加载。本期**同时核对了两边**:

| skill | last_used_at(UTC) | use_count | 本周是否有对应产出物 |
|---|---|---|---|
| `xuanqiong-cross-border-digital-product` | 12-05 11:52 | 22 | ✅ taiji 决策 memo(实测费率重算 + 34 个 SKU 复算) |
| `xuanqiong-domestic-digital-product` | 12-05 11:07 | 13 | ✅ jiandu 决策 memo |
| `xuanqiong------`(SEO) | 12-05 11:07 | 6 | ⬜ 未见独立产出 |
| `xuanqiong-orchestrator` | 12-05 09:45 | 128 | ✅ 本周报 + project-index 更新 |
| `lianghua001-dev-environment` | 12-05 09:44 | 37 | ✅ W53 报告(服务器实测) |
| `trading-system-safety-invariants` | 12-05 08:19 | 35 | ✅ FFI panic 守卫 + 空簿拒绝 |
| `xuanqiong-career-assets-ammunition` | 12-04 15:45 | 61 | ⬜ 未见独立产出 |
| `xuanqiong-astro-site-verifier` | 12-01 14:02 | 9 | ⬜ 未见独立产出 |
| `repo-first-publish` | 12-05 11:06 | 9 | ✅ 8 仓 remote 配齐 + push |
| `agent-instruction-file-authoring` | 12-05 11:54 | 12 | ✅ pinpai / wangpan / xuni 的 `AGENTS.md` |
| `html-deliverable-render-check` | 12-05 11:54 | 4 | ✅ pinpai 移动端版式修复 / wangpan WCAG 对比度 |
| `kanban-vault-sync` | 12-07 00:45 | 2266 | ✅ kanban 128 笔记 `synced_at` 刷新 |

**结论:本周 20 个 skill 有真实调用,其中 6 个玄穹业务 specialist + 4 个工程/交付类 skill 有可指认的产出物。**

> **与 W48 的关键区别**:W48 曾自我更正「11-22 那批 5 个 specialist 的 `00:00:00` 时间戳是批量写入,不算证据」。**本期 12-05 那批时间戳是散开的**(11:06 / 11:07 / 11:07 / 11:52 / 11:54),且**逐个能对上产出文件**,不是批量特征。**这是连续第 2 周 specialist 调用为正,且本期证据等级更高。**

### 2.2 specialist 数量:台账与目录再次不一致(实测)

| 口径 | 数字 | 来源 |
|---|---|---|
| vault `index.md` 写的 | **18 个** | 已过期(抄不得) |
| `skills/` live 目录总数 | **28 个** | `ls -d skills/*/ \| wc -l` |
| 其中 `xuanqiong-` 前缀 | **20 个** | `ls -d skills/xuanqiong-*/ \| wc -l` |
| `.usage.json` 台账条目 | **47 条** | 含 omh / quant / workflow 等非 specialist |

> `skill_drift.py` 在本 profile 下 **find 0 命中** —— v11 铁律要求"现场跑 `skill_drift.py`",但该脚本**不存在**。本期改用目录实测。
> **建议下周修 skill**:要么补 `skill_drift.py`,要么把铁律改成"目录实测 + 台账交叉"。

### 2.3 本周真正跑起来的业务线(按 CEO 真实注意力算,不按 vault 算)

| 线 | 本周 commit | 关键产出 | 归属 |
|---|---:|---|---|
| **siliao**(青芒) | **44** | E4 召回缺口(探针改 trigram + RRF 改序位 + 稀有实体档)/ 46_ 表格 8 页按源图重建 / 条文级 diff 读端点 / C5 爬虫健康告警 / **基线写盘加失败守卫(API 挂时不再静默写坏基线)** | 跨公司 |
| **LiangHua001** | **27** | 见 §2.4 | 玄穹 P-01 |
| **taiji** | 10 | 海外太极虚拟产品:105 URL 二创检索 / 34 SKU 价格阶梯独立复算 / 平台维度普查 / Decision Memo 用**实测费率**重算经济模型 | 🔴 **未登记** |
| **wangpan** | 5 | 小红书 + 抖音网盘拉新内容(md+HTML 双份)/ 标签对比度 4.23→5.8(WCAG AA) | 🔴 **未登记** |
| **pinpai** | 4 | 麦田自媒体发布工具分析 / HTML 移动端版式修复 | 🔴 **未登记** |
| **xuni** | 1 | 太极养生海外虚拟产品可行性评估(**无 remote**) | 🔴 **未登记** |
| **jiandu** | 1 | 可行性分析 md+html,commit `62200d5` | 玄穹 P-07 |
| **geo / laonian / upwork / uumit** | **0** | — | 🔴 全停 |

### 2.4 LiangHua001 —— 本期质量最高的一条线(W53 报告实测,服务器 49.51.51.52)

**修掉两个真实缺陷,都在边界上**:

**缺陷 1:panic 可以穿过 FFI 边界**
守卫 `guarded` 返回 `c_int` —— 所以返回 `LhBuffer` / `i64` 的导出**根本用不了它**。27 个导出(含下单路径 `lh_execution_submit`)**无 `catch_unwind` 保护**。这不是"忘了包",是**根本没有可用的包装器**。
修法:按返回类型分三份守卫(`guarded` / `guarded_buffer` / `guarded_value`)→ **76 个导出 72 个受保护**,4 个按设计豁免(3 个读错误槽,包了会把要返回的消息清掉;1 个返回常量)。

**顺带发现比缺守卫更隐蔽的问题**:`guarded` 曾在 **5 个文件各有一份拷贝且行为已漂移**(ffi.rs 那份成功后清错误槽,其余 4 份不清)→ 同一个调用"有没有留下旧消息"取决于它写在哪个文件里。**合并时必须连行为差异一起合并。**

**「空结果」≠「成功」**:守卫第一版写成"返回空缓冲区 → 说明成功 → 清错误槽",两个既有测试当场抓住 —— 调用方传畸形输入得到空缓冲区 **+ 一条说明为什么的消息**,守卫把那条消息当陈旧消息清掉了,调用方只剩空结果、没有任何解释。改为**只有错误码仍是 `Ok` 才清槽**。

**缺陷 2:e2e 检查的 settle 步骤无条件报 PASS**
订单挂在市场外本就不该成交,`wait_for_order` 超时**返回最后状态**而非抛异常 → 「还在 working」被报成「已成交」。后面 `reconcile` 兜住了整体结果,但**那一行是读者会照着行动的假话**。
顺带:这份脚本原本**零测试**(走完整交易路径但需凭证,每一步都没被任何测试执行过 —— 报告在跑,但没人验证过报告)。用假交易所补 **12 条测试**。

**「改坏就红」实测(两处都做了)**:
```
去掉 guarded_buffer 的 catch_unwind → 271 passed; 1 failed  → 还原 → 272 passed
放回无条件 PASS                      → 2 failed, 10 passed   → 还原 → 12 passed
```
> 原文:「**改坏就红才算数。**」「**一个永远失败的检查不是检查。**」

**交易所通道复核 —— 推翻了自己的旧记录**:
| 端点 | HTTP | 判读 |
|---|---|---|
| `fapi/v1/time` / `ping` / `exchangeInfo` / `ticker/price` | **200** | ✅ 活的,**比记录的强** |
| `fapi/v1/openOrders` | 401 `-2014 API-key format invalid` | ✅ **端点存在,只差合法 key** |
| `fapi/v1/account` | 404 `-5000` | ❌ 确实未部署 |

> **`-2014`(key 格式无效)与 `-2015`(key 被拒)的区别是本期最重要的读数** —— `-2014` 说明请求已到达业务逻辑并被处理。
> **路径坑**:`testnet.binancefuture.com/fapi/v1/time` = 200;加 `/api` 前缀 → **301 跳到 demo 网页**。代码里不带 `/api` 是对的。

**实测数字**:272 Rust passed / 0 failed;322 Python passed / 0 skipped(服务器);本机 319 passed / 3 skipped(3 skip = 录制不在本机,按设计);故障注入 exit 0 无退化。

**一处必须点名的口径错误(作者自己抓的)**:`risk_to_gateway` 的 **p99.9 = 65.888 µs 是混合分布** —— 样本里混着 100 次风控拒绝(errors=100),拒绝路径与放行路径不是同一条代码路径。**把混合分布当单路径指标报出去,本身就是一次错误口径。**

**当前唯一 P0**:真实下单未执行 —— 缺 `BINANCE_FUTURES_TESTNET_KEY` / `SECRET`,**端点已实测可达**。技术上无阻碍,只差凭证。

### 2.5 siliao(青芒)—— 本周全仓 commit 第一(44),且抓到一个"静默写坏"的类缺陷

值得单独拎出的 3 条:
- **`fix(eval): 基线写盘加失败守卫 —— API 挂时不再静默写坏基线`**(12-06)—— 与 LiangHua001 的"缺失的检查"同一族:失败被当成成功写进基线
- **`docs(b1): 原件裁决 —— audit/recheck 两份真值表均错,真限量实为 31 条`**(12-06)—— 两份真值表都错,靠第三份裁决
- **`docs(c4): C4 条目改判 —— 推翻「命中率偏低」,真机制是判定门挡住强特征词`**(12-06)—— 归因被推翻

> **这三条的共同形态:一个"看起来对"的结论被实测推翻。** 与 LiangHua001 W53 的 `-2014` vs `-2015`、ADR-0006 更正 ADR-0003 的 451 归因,是同一种工作方式。

---

## 3. 待校准的冲突点

### 3.1 🔴🔴🔴 P0-1:W48 周报连同 W47 归档一起丢失 —— 「写进 vault」不等于「已保存」

**实测证据链**:

| 步骤 | 证据 |
|---|---|
| ① W48 报告确实写成功 | `cron/output/f0f8350baa03/2026-11-30_15-24-52.md` 存在,Response 段写明:「W48 report is written (569 lines, 66.8 KB), W47 is archived with matching md5」 |
| ② 它自称归档的 md5 | `d531c9ac…` |
| ③ 今天契约文件的 md5 | `d531c9ac6d09ba94d7903be7a5938823` ← **与 ② 完全一致** |
| ④ 契约文件 frontmatter | `period: 2026-11-16 ~ 2026-11-22 (W47)` ← **内容是 W47,不是 W48** |
| ⑤ `archive/weekly-report-W47-2026-11-23.md` | **本期执行前不存在**(ls 报 No such file) |

**结论**:11-30 15:24 那次运行**写了 W48 报告 + 归档了 W47**,但此后 vault 发生回滚(同期 W48 报告原文记录了全盘格式化、`.git` 全部消失),**两次写入一起丢失**。今天 vault 里的契约文件是 W47 原文,归档区只有到 W46。

**本期已做的补救**:W47 快照已补归档至 `archive/weekly-report-W47-2026-11-23.md`,md5 双向校验一致(`d531c9ac…`)。**W48 报告本体无法恢复**(不在 vault,不在 output 全文 —— output 只存了 2,125 字符的 Response 摘要,不是 66.8 KB 正文)。

**为什么这是 P0 而不是"补一份就行"**:
1. **W48 的正文永久丢失**,本期只能从 2.1 KB 摘要反推该周结论 —— 这就是"周报"这种交付物的**单点故障**
2. **没有任何机制发现它丢了** —— cron 记录是 `completed`,`delivery_outcome=suppressed`(内容空则不投递),从执行记录看**完全正常**
3. **归档与正文写在同一次运行、同一个 vault** → 同生共死。v11 铁律要求"归档到 archive 并记 md5",但**归档区与正文区在同一个 vault**,格式化/回滚一起没

**根因一句话**:**我们把「写入」当成了「保存」。** 真正的问题是 cron 的 `completed` 状态**只证明 agent 跑完了,不证明产物还在**。

**待 CEO 拍板的修法(3 个选项,不做选择就继续丢)**:

| 选项 | 做法 | 成本 | 缺点 |
|---|---|---|---|
| **A(推荐)** | 周报正文**同时**写 vault + `N:/` 备份区(第 6 源所在盘) | 1 行 `cp` | N: 盘已 **100% 满**(781 MB 可用),需先腾空间 |
| B | cron job 末尾加「回读校验」步骤:写完 `md5sum` + `head -6` 自检,不一致就 `failed` | 改 prompt | 只能发现,不能恢复 |
| C | 归档区迁到 `E:/workspace/xuanqiong-archive/`(独立于 vault) | 改路径 | 仍同机 |

> **我推荐 A + B 一起做**:A 解决"能恢复",B 解决"能发现"。**只做 B 的话,下一次丢的还是找不回来。**
> ⚠️ **前置阻塞**:`N:` 盘 **119G/120G,仅剩 781 MB** —— 备份区已写不进去。这是 W48 灾难的**同源遗留问题**,至今未解。

### 3.2 🔴🔴 P0-2:4 条业务线在跑但不在 project-index —— 口径失守已常态化

| 仓库 | 本周 commit | remote | project-index 登记 |
|---|---:|---|---|
| `taiji` | 10 | ✅ `Guoguoping1008/taiji` | ❌ **无** |
| `wangpan` | 5 | ✅ `Guoguoping1008/wangpan` | ❌ **无** |
| `pinpai` | 4 | ✅ `Guoguoping1008/pinpai` | ❌ **无** |
| `xuni` | 1 | 🔴 **NONE** | ❌ **无** |

**这不是"忘了登记",是三个更硬的问题**:
1. **project-index 的 §0 TL;DR 还写着「项目数 5」「LiangHua001 45 commit」** —— 该文档 12-05 22:57 更新过(加了 P-07),但 §0 的基线表**没重算**,仍是 11-23 快照
2. **taiji 是本周产出最完整的未登记线**(105 URL 检索 + 34 SKU 复算 + 实测费率重算 + Decision Memo),**它的定价结论会直接影响 Upwork 出海线**,但两条线互不知道对方存在
3. **xuni 无 remote** —— 刚经历"存续依赖单机"教训,又新增一个只有工作副本的仓库

**判定**:按 v11 铁律「项目清单 = 4 源交叉」,这 4 仓属于**玄穹自有**(remote 挂在 `Guoguoping1008` 名下,与 LiangHua001/jiandu 同主体),应补登 P-08~P-11。

**待 CEO 拍板**:这 4 条线的定位 —— 是玄穹自有业务线(补登 project-index + `projects.db`),还是探索性副线(单列「探索区」不占业务线计数)?**不拍板,下周报会继续出现"未登记线"这一栏。**

### 3.3 🔴 P0-3:Upwork 第 30 天 0 成交止损线已逾期 5 天,未触发任何动作

- W48 报告(已丢失,据 output 摘要)明确写:「Upwork 的「第 30 天 0 成交」止损线 **12-02 到期**」
- **今天 12-07,逾期 5 天**;`E:/workspace/upwork` **无 `.git`**(无法查 commit 历史),本周 0 文件变更
- `xuanqiong-career-assets-ammunition` 本周 last_used 12-04 15:45(use_count 61),但**未见对应产出物**

**待 CEO 拍板**:止损线到期后怎么办 —— ① 延长观察期(需给新期限与理由)② 冻结该线(停投时间)③ 换赛道(把 taiji 的海外虚拟产品结论接过来)。**「止损线写了但不执行」比「没写止损线」更糟** —— 它让后续所有止损线都失去约束力。

### 3.4 🟡 P1-1:ledger 落账连续断 5 期 —— 契约已死,必须做选择

`launches/delivery-ledger.md` 最新批次仍停在 **11-01(D-2026-1101-15)**,本周新增的 jiandu 决策 memo、LiangHua001 W53、8 仓 remote 配齐**均未登记**。

按 v11 铁律:「代记连续 ≥3 次 = 契约已死,必须做选择:加强制钩子,或承认玄穹不是交付主体并降级契约」。

**当前已代记 7 次**。**待 CEO 二选一**:
- **A 加强制钩子**:每周报生成时强制追加 ledger 批次段(不登记则周报不完整)
- **B 降级契约**:承认 ledger 不是玄穹的交付主体视角,改成「只登记玄穹自有交付物」,跨公司交付物不再代记

> 我倾向 **B** —— 本周 44 个 siliao commit 全是青芒的产出,玄穹替它登记本身就是口径污染。**ledger 应该只记玄穹自己的东西。**

### 3.5 🟡 P1-2:cron 覆盖面与失败率必须分开看

**job 清单(实测 `jobs.json`,4 个,全部 enabled)**:

| job | schedule | 本周 completed | failed | missed |
|---|---|---:|---:|---:|
| `kanban-sync-pull` | `*/15 * * * *` | 267 | **61** | **5** |
| `vault-push` | `7,22,37,52 * * * *` | 138 | 0 | 0 |
| `xuanqiong-weekly` | `0 9 * * 1` | 1(+本期 running) | 0 | 0 |
| `qingmang-weekly` | `0 9 * * 1` | 1(+本期 running) | 0 | 0 |

**kanban-sync-pull 本周失败率 18.2%**(61/333),失败集中在 **12-06 19:00~22:00**,主因 `HTTP 502`。`cron_incidents` 里该 job 的 502 incident 从 11-23 持续到 12-06 22:06 才 `resolved`。

**"missed" 的真实含义**:8 条 missed 记录全是 `missed ×N (collapsed into one catch-up run)`,最大一次 `×95`(11-30 15:10)。**这不是"任务失败",是"调度器停摆后把 N 次合并成 1 次补跑"** —— 看 status 会误判成"只漏了几次"。

**覆盖面**:job 数仍是 4 个,与 W48 一致(W48 记录曾从 6 缩到 3,现已回到 4)。**但 v11 铁律提醒的"路径失效"问题仍需查**:`kanban-sync-pull` 的 prompt 指向 `E:/workspace/home-config/scripts/kanban_sync.py` —— 该目录**本周存在**(12-03 19:28 有修改),路径已恢复。

### 3.6 🟡 P1-3:Phoenix 独立站 —— 从「无法上线」变成「能上线但没动」

| 项 | W47 | **W49 实测** |
|---|---|---|
| `git remote -v` | **空** | ✅ `github.com/Guoguoping1008/phoenix-site.git` |
| 本周 commit | 0 | **0**(最后 10-07 `c52ea03`) |
| `dist/` | 10-07 产物 | 未重测 |

**性质变了**:W47 的阻塞是"缺 remote,禁止凭空造 remote";现在 remote 已配(本周由 `repo-first-publish` 完成),**阻塞项消失,但业务仍未启动**。

**这暴露出一个更尴尬的事实**:此前 5 周我们把 Phoenix 的停滞归因于"缺域名/缺 token/缺 remote",**现在 remote 有了,本周依然是 0 commit** —— 说明**真实阻塞不在凭证,在优先级**。玄穹的主营业务(建站 + SEO/GEO)已经连续 6 周没有推进。

**待 CEO 拍板**:`phoenix.xuanqiong.com` DNS 仍不解析(未重测确认),**域名 + 部署目标**仍需 CEO 给;但**即使给了,本周也没人会去动它** —— 因为本周 20 个 skill 调用里没有一个指向 Phoenix。

### 3.7 🟡 P1-4:数字口径冲突(跨文档,必须一起改)

| # | 冲突 | 位置 A | 位置 B | 判定 |
|---|---|---|---|---|
| C-1 | LiangHua001 测试数 | `entities/LiangHua001.md` 写 **223 Rust + 85 Python** | W53 实测 **272 Rust / 322 Python** | **实体页过期**(12-05 更新过 project-index 却没更新实体页) |
| C-2 | 未推送 commit | `entities/LiangHua001.md` 写 **33 个未推 · P0 阻塞** | 实测 **ahead 1** | **实体页的 P0 已失效但未关闭** |
| C-3 | project-index §0 基线 | 写「项目数 5」「45 commit」 | 实际 7 条线 + 27 commit/周 | **§0 未随 12-05 更新重算** |
| C-4 | specialist 数量 | `index.md` 写 **18 个** | 目录实测 **20 个** `xuanqiong-` 前缀 / 28 个 live | **index.md 过期** |
| C-5 | vault 归档份数 | `entities/LiangHua001.md` 写「W46~W53 共 **15** 份」 | `archive/lianghua001/README.md` 写「共 **14** 份」+ 实测 14 份 md | **实体页多算 1 份** |

> v11 铁律:「同一个基线数字被多份文档引用时,改了其中一份,另一份就成了失真源。」**本周 5 处冲突全部是这一形态。**

---

## 4. 下周优先级建议(W50)

### 头号优先级:**把「写入」变成「保存」—— 周报双写 + 回读校验**

**理由(按 v11 铁律「解锁成本 × 主营业务权重」排,不按当周动静排)**:

1. **它是本周唯一一条"会持续造成不可逆损失"的缺口**。W48 报告 66.8 KB 已永久丢失,且**没有任何机制会在下次发生时报警**。相比之下,乐龄 D5、Phoenix 域名都是"停着",不是"在丢"。
2. **解锁成本极低**:1 行 `cp` + prompt 里加 3 行回读校验。**不需要 CEO 批准、不需要凭证、不需要网络。**
3. **它同时解锁 W48 遗留的头号风险**:`N:` 盘 100% 满(781 MB 可用)正是 W48 灾难的同源问题 —— 备份区写不进去 = 备份体系形同虚设。**腾空间本身就是一个必须做的动作。**

**具体动作(4 条,全部可逆)**:
1. 清理 `N:/` 腾出 ≥5 GB(现仅 781 MB 可用)—— 里面有两个 Ubuntu ISO 共 10.3 GB,是最快的腾挪目标
2. 周报 job prompt 末尾加:`cp` 正文到 `N:/xuanqiong-backup/weekly/` + `md5sum` 双写校验 + `head -6` 回读自检,不一致则报 failed
3. 归档区从 `vault/archive/` 迁到独立位置,不再与正文同生共死
4. **把 cron `completed` 的语义补一句**:completed ≠ 产物仍在,必须有回读校验

**并行(不改头号,但都是纯执行动作)**:
- **给 LiangHua001 testnet 凭证** —— 唯一 P0,端点已实测可达(`-2014`),技术无阻碍
- **拍板 4 条未登记线的定位**(§3.2)→ 补登 project-index + `projects.db`
- **拍板 Upwork 止损线逾期怎么办**(§3.3)→ 5 天了
- **发出 gddevllin GEO 报价** —— 已连续 **15 周**未发,纯发送动作,不需要任何凭证
- **修 5 处数字口径冲突**(§3.7)→ 实体页 2 处 + project-index §0 + index.md

**给 CEO 的 4 件事(按"不做就继续恶化"排序)**:

| # | 事项 | 为什么必须你拍 | 不做的后果 |
|---|---|---|---|
| 1 | **`N:` 盘腾空间**(10.3 GB ISO 可删) | 备份区写不进去 | 下次再丢周报,还是找不回来 |
| 2 | **Upwork 止损线逾期 5 天怎么办** | 三选一:延期 / 冻结 / 换赛道 | 所有止损线失去约束力 |
| 3 | **4 条未登记线(taiji/pinpai/wangpan/xuni)的定位** | 自有业务线 or 探索副线 | 周报继续出现"未登记线",project-index 继续失真 |
| 4 | **ledger 契约二选一**(§3.4) | 钩子 or 降级 | 代记第 8 次,契约彻底失效 |

**不要做**:
- 不要给 `xuni` 凭空造 remote(它现在无 remote —— 按 v11 铁律,缺 upstream 就 halt)
- 不要在没有合规意见前碰任何真实交易接口(LiangHua001 硬边界)
- 不要在 jiandu 的 8 项 P0 拍板前启动结构改造(§1.2)
- 不要为让 lint 过而重排无关文件(LiangHua001 现有 47 个既有 ruff 错误)

---

## 5. 本期没做 / 做不了的(诚实清单)

- **W48 报告正文无法恢复** —— 只有 cron `output/` 里的 2,125 字符摘要,本期 W48 结论均从该摘要反推,标注为「据 output 摘要」
- **`E:/workspace/upwork` 与 `E:/workspace/uumit` 无 `.git`** —— 无法查 commit 历史,本周活动只能按文件 mtime 判 0 变更
- **`N:/workspace-backup/git-bundles/` 本期未复查** —— 未能确认 bundle 是否覆盖本周新增的 4 个仓库
- **`phoenix.xuanqiong.com` DNS 本期未重测** —— 沿用 W47 的"不解析"结论,未验证是否已变
- **LiangHua001 真实下单未执行** —— 缺 testnet 凭证(W53 报告已标 P0)
- **siliao 44 commit 只读了 commit message,未逐个验证代码** —— 跨公司产出,归属不在玄穹
- **兄弟 profile vault(青芒/农丰源/农事/红狐)本期未逐个扫描** —— 仅按 siliao 仓库 commit 计入
- **`execute_code` 在无人值守 cron 下被禁用** —— 本期全部数据处理改用 `terminal` + `python -c`,已逐条核对

---

## 6. 本期取证命令(可复现)

```bash
# W48 断档证据链
md5sum weekly-report-2026-08-28.md                    # d531c9ac…  = W48 自称归档的 W47 哈希
head -6 weekly-report-2026-08-28.md                   # period 仍是 W47
ls archive/weekly-report-W47*                         # 执行前:No such file
cat cron/output/f0f8350baa03/2026-11-30_15-24-52.md   # W48 自称写成功 569 行/66.8KB

# git 存续
for d in LiangHua001 jiandu taiji pinpai wangpan xuni siliao geo laonian; do
  git -C E:/workspace/$d status -sb | head -1; git -C E:/workspace/$d remote -v | head -1; done
# → LiangHua001 ahead 1;xuni remote=NONE

# 本周 commit
git -C E:/workspace/<repo> log --since=2026-11-30 --until="2026-12-07 23:59" --oneline | wc -l

# cron
sqlite3 executions.db "SELECT job_id,status,count(*) FROM executions
  WHERE claimed_at>='2026-11-30' AND claimed_at<'2026-12-08' GROUP BY job_id,status"
# → kanban-sync-pull: 267 completed / 61 failed / 5 missed

# specialist 台账
python -c "import json;d=json.load(open('skills/.usage.json',encoding='utf-8'));\
  [print(v.get('last_used_at'),v.get('use_count'),k) for k,v in sorted(d.items(),\
  key=lambda x:x[1].get('last_used_at') or '',reverse=True)]"
ls -d skills/xuanqiong-*/ | wc -l                       # 20(非 index.md 写的 18)
find . -name "skill_drift.py"                           # 0 命中
```

---

> **本期一句话留档**:W49 玄穹**把 git 历史从"躺在一台机器上"救成了"有远端有 bundle",却丢了一份已经写好的周报** —— 这两件事是同一个病因:**我们证明了数据能救回来,没证明数据丢了会被发现。** 下周头号不是推进业务,是**让"写入"变成"保存"**。
>
> 生成:2026-12-07 09:00 · 玄穹 CEO(编排者) · v12
> 本期补归档:`archive/weekly-report-W47-2026-11-23.md`(md5 `d531c9ac6d09ba94d7903be7a5938823`,双向校验一致)
> **W48 报告本体永久丢失 —— 本期是玄穹第一次出现"已交付物无法追溯"。**

---

## 🔴 知识图谱体检异常(2026-12-13 22:00 · graph-audit cron)

> 报告:`_graph/audit-report.md` · 脚本:`E:/workspace/home-config/scripts/graph_audit.py` · 全 vault 448 节点

| 指标 | 告警阈值 | 实测 | 判定 |
|---|---|---|---|
| 孤立节点 | >10 | **208**(占 46.4%) | 🔴 超阈值 20.8 倍 |
| 死链 | >150 | **367** | 🔴 超阈值 2.4 倍 |
| 跨公司链接 | <80 | **131** | 🟢 正常 |

(报告文件里写的是 209 / 370 / 131 / 449 —— 多出的 1 个节点、1 个孤立、3 条死链是上一版报告自身被当成节点扫进去了,见下方口径提醒。)

**根因只有一个,不是 367 个问题**:220 条死链(60%)指向 3 个不存在的笔记 —— `xuanqiong` 128 · `qingmang` 88 · `honghu` 4。vault 里只有同名目录、没有同名 `.md`,Obsidian 同样解析不了。

**连带效应**:128 张 kanban 卡(玄穹 123 · 青芒 3 · 红狐 2)唯一的出链就是这条文件夹链接,因此同时被判成"孤立节点"。**修这 3 个目标,死链 −220、孤立节点 −128 一起兑现**(建 3 个文件夹笔记,或统一改指已有的 `玄穹` / `青芒` 实体页)。

**其余 147 条死链**:`_graph/entities/Specialist Redirects.md` 28(specialist 页未建)· `erupt/README.md` 19(仓库相对路径写法,vault 里需补 `erupt/` 前缀)· siliao 项目主页+索引 17 · `LLM-Wiki 演示节点索引` 9 · 两家 `index.md` 13 · `_profiles/*/summary.md` 12。

**真·零链接 76 个**:`erupt/profile` 25 · `xuanqiong/archive` 19 · `xuanqiong/library` 11 · `erupt/projects` 7。

**口径提醒(脚本 2 个缺陷,本次未改)**:
1. `generated:` frontmatter 硬编码 `2026-08-28T22:30:00` —— 本次报告的生成日期是错的。
2. 报告自身被当成节点扫描(死链示例写在反引号里也被正则吃到):本次写入后立刻复扫,死链变成 **388**(报告自引用 21 条)、孤立 208。同一份图谱连跑两次数字会漂。剔除报告自引用的干净口径即上表:**节点 448 · 孤立 208 · 死链 367 · 跨公司 131**。

---

## 🔴 知识图谱体检异常(2026-12-27 22:00 · graph-audit cron · 复检)

> 报告:`_graph/audit-report.md` · 脚本:`E:/workspace/home-config/scripts/graph_audit.py` · 全 vault 448 节点(干净口径)
> **与 12-13 那次对比:14 天,零改善。12-13 点名的唯一根因一条没修。**

| 指标 | 告警阈值 | 12-13 实测 | **12-27 实测** | 判定 |
|---|---|---|---|---|
| 孤立节点 | >10 | 208 | **208**(46.4%) | 🔴 超阈值 20.8 倍 · **持平** |
| 死链 | >150 | 367 | **368** | 🔴 超阈值 2.5 倍 · **+1** |
| 跨公司链接 | <80 | 131 | **131** | 🟢 正常 · 持平 |

(报告文件自身写的是 449 / 389 / 141 —— 报告被当成节点扫进去了,自引用带来 21 条死链 + 10 条跨公司链接;上表为剔除 `_graph/audit-report.md` 的干净口径。)

**根因 1 · `kanban_sync.py:160`** —— `**负责人**: `[[{task['assignee']}]]``,而 assignee 存的是 profile id(`xuanqiong` / `qingmang` / `honghu`)。vault 里只有同名目录、**没有同名 `.md`**,Obsidian 同样解析不了。**226 条死链(占 368 的 61%)指向这 3 个目标**:`xuanqiong` 131 · `qingmang` 91 · `honghu` 4。来源:kanban 卡 216(玄穹 125 · 青芒 87 · 红狐 4)+ `_profiles/*` 6 + `_graph/entities` 4。

**连带效应**:127 张 kanban 卡唯一的出链就是这条目录名死链,因此同时被判成孤立节点。**修这 3 个目标,死链 −226、孤立 −127 一起兑现**(建 3 个文件夹笔记,或统一改指已有的 `[[玄穹]]` / `[[青芒]]` 实体页)。

**根因 2 · 12-25 `export_profiles.py` 重跑,新增 6 条同类死链** —— `_profiles/{profile}/{cross-refs,kanban-stats,specialists}.md` 写 `[[{profile}]]`(`export_profiles.py:283 / 336-337`);同一批文件还写 `[[{profile}-SOUL]]` / `-config` / `-orchestrator` / `-cross-refs` / `-specialists` / `-kanban-stats`,而落盘文件名是 `_profiles/{profile}/SOUL.md`(basename **无** profile 前缀)→ **这批链接结构上永远解析不了**。12-13 之后新增的目录名死链只有这 6 条,全部来自这次重跑。

**其余 142 条死链**:`_graph/entities/Specialist Redirects.md` 28(specialist 页未建)· `erupt/README.md` 19(仓库相对路径写法,vault 里需补 `erupt/` 前缀)· siliao 项目主页 + 项目索引 17 · `LLM-Wiki 演示节点索引` 9 · 两家 `index.md` 13 · `_profiles/*/summary.md` 12。

**孤立 208 的构成**:127(唯一出链=目录名死链)+ 75(真·零链接,出入链全无)+ 6(唯一出链是其它死链,如 `[[ADR-002]]`)。真·零链接按目录:`erupt/profile` 24 · `xuanqiong/archive/lianghua001` 14 · `xuanqiong/library/深入理解AI-Agent…` 11 · `erupt/projects` 7 · `xuanqiong/archive` 5。

**口径提醒(脚本 2 个缺陷,本次仍未改,勿自行修)**:
1. `generated:` frontmatter 硬编码 `2026-08-28T22:30:00` —— 报告里的生成日期永远是错的。
2. 报告自身被当节点扫描(死链示例写在反引号里也被正则吃到):本次写入后报告内数字 389 / 141,干净口径 368 / 131。**同一份图谱连跑两次数字会漂**,引用时必须用干净口径。
3. **本段追加自身也带自引用**:`[[ADR-002]]` / `[[{profile}]]` / `[[{profile}-SOUL]]` 三个示例写在反引号里仍会被正则吃到,两份周报各算一次 → 下次扫描会凭空多出 **6 条死链**。这不是图谱退化,是报告在污染自己的样本。
