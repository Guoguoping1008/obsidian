---
type: weekly-report
company: qingmang
report_week: 2026-W53(12月22日-12月28日)
created: 2026-12-28 09:00
author: 青芒 CTO 编排者
tags: [weekly-report, qingmang, 2026-W53, gap-3-weeks, bge-refused, false-green-answer, unpushed-58, proofreading-module, no-adr-3-weeks, adr-13-files]
previous_report: weekly-report-2026-12-07.md(W49,本次按正确文件名归档 —— 见 §7 文件名治理)
---

# 青芒公司 · 本周技术周报(2026-W53)

> **报告周期**:2026-12-08 ~ 2026-12-28(**跨 3 个自然周** —— W50/W51/W52 三周无周报产出)
> **代码仓**:`E:\workspace\siliao` @ `53d7058` · 分支 `deploy/c-b-hybrid` · **ahead origin 58 / behind 0**
> **取证**:git 全历史 + ADR 全文 + CI workflow 逐文件审计 + 护栏全仓 grep + **生产接口实测(搜索 n=11 / 问答非流式 n=6 / 问答流式 n=5 / bge 探活 6 次 / 端点探活 7 个)** + **本地 eval 真跑 3 套**。非文档复述。
> **本地测试真跑**:worker `55 files / 750 tests` 全绿 · web `6 files / 63 tests` 全绿。

---

## 0. 一页速览 —— 坏消息优先

| 级别 | 事实 | 证据 |
|---|---|---|
| 🔴 | **生产 bge 主机已停机** —— `47.108.112.118` ping 通但 80/443 **connection refused**(非超时),`/health` `http=000` | Python socket 实测 `ConnectionRefusedError [WinError 10061]` ×3;12-07 时该端点 5/5 全 200 @0.09s |
| 🔴 | **检索全线降级,响应体 `degraded: true`** —— 生产只跑纯 FTS5,语义召回已死 | `/api/search` 响应含 `degraded: true`;命中数 20 但全离题(见下) |
| 🔴 | **问答返回「假绿」**:HTTP 200 + `retrieval 8` + 合法答案格式,但 `answer="未找到相关规定"`、`citations=0` | 3 个 query 实测:维生素A / 硫酸铜限量 / **基线 query**(10-31 曾答出 10 项材料清单)全部 0 引用 |
| 🔴 | **58 个 commit 未 push**(12-07 时 46),其中含**整个 OCR 校对模块 10,584 行** | `git rev-list --count origin/..HEAD` = 58;`git diff --stat 6e450e9..HEAD` = 31 files |
| 🔴 | **连续 3 周零 ADR 决策**(12-08~12-28 无一条 ADR commit) | `git log --since=2026-12-07 -- docs/adr/` **0 命中** |
| 🔴 | **P0 护栏第 5 周零交付** —— `numeric-grounding` 全仓 0 命中;`eval_qa_faithfulness` 仍**只在 PR 模板**里 | 全仓 grep 0 命中;`.github/` 内仅 `PULL_REQUEST_TEMPLATE.md:15` |
| 🟠 | **`main` 停在 2026-10-28(第 9 周)**,`main..deploy` 差距 335 → **347** | `git log main -1` = `7592ade` 2026-10-28;`rev-list --count` = 347 |
| 🟠 | **技术债台账仍不存在**(`docs/tech-debt.md` 0 命中)—— W48 TD-N46 记此债,**第 3 周未兑现** | `git ls-files | grep -i debt` 空 |
| 🟠 | **两份 ADR-0011 编号仍撞车**(B3 / B6),W49 列为 P1 第 3 周未做 | `docs/adr/0011-b3-*.md` 与 `0011-b6-*.md` 并存 |
| 🟡 | **MRR 口径仍未收敛(第 4 周)**:W49 三个值(0.642/0.625/0.647)→ 本周实测 0.625 / 0.642 仍并存 | `eval_minimax.py` 报告头**不打印 bge 档位** |
| 🟡 | **answer faithfulness 仍无法报告(第 5 周)** —— 仓库只有 5 条 mock 夹具 | `evals/qa_faithfulness.jsonl` = 5 行 |

---

## 1. 本周 ADR 决策摘要

### 1.1 结论:**本周零 ADR**

`git log --since=2026-12-07 -- docs/adr/` = **0 条**。这是本报告连续追踪的第 1 次「整段周期零 ADR」。

| 时间窗 | ADR commit | 备注 |
|---|---|---|
| W49(12-01~12-07) | 0(最后一条为 12-06 `ee185f5`) | 上周已是 0 |
| **W50/W51/W52(12-08~12-28)** | **0** | 🔴 **3 周连续零 ADR** |

**ADR 文件总数 13 份,状态分布未变**(自 12-06 起冻结):

| ADR | 状态 |
|---|---|
| 0001 FTS5 trigram / 0003 minimax 重建 / 0010 合规日历质量闸门 / 0011-B3 / 0011-B6 / 0012 物质别名匹配 | Accepted 或 已采纳 |
| 0007 多版本法规库 | Accepted(2026-12-01 业务方拍板) |
| 0004 DDD 限界上下文 | **Proposed**(待业务方确认) |
| 0008 监测推送通道 | **Proposed**(待业务拍板:通知对象 + 通道) |
| 0009 A1 服务功能域范围 | **Proposed**(待拍板 3 项) |
| 0006 M4 监测源选择 | Accepted(实现中) |
| 0002 Unlimited-OCR 试点 | **deferred** |

### 1.2 🔴 治理缺口:本周最大的架构决策**没有落 ADR**

`docs/ocr-proofread-module-2026-12-11.md` 是一份**新功能域的完整设计 + 报价 + 拍板记录**,却**不是 ADR**:

- 该文档自带拍板条目:「① **可编辑并回写语料** ② 图片**复用现机 4核16G 静态目录**」—— 这是一次**写语料**的架构决策(影响 `articles` + `articles_fts` 双表同步 + bge 向量库),规格上等同于 ADR。
- 文档同时给出商业口径:**5.12 万 ~ 15.0 万** 成本线、**21~41 人天**、**固定总价 6.1 万 ~ 22.5 万**。
- 文档自己标了 **【估算】**,而工程判断部分未经 ADR 评审。

> **为什么这是坏消息,而不是「还没写文档」**:OCR 校对回写会**直接改写生产语料**(`articles` / `articles_fts` 双表,无触发器同步 —— 文档 §0 自己写了这条风险),并向 bge 增量重嵌。**一条能改语料的路径,没有 ADR 就没有否决线、没有回滚定义、没有「什么情况下停手」的判据。** ADR-004 是 29 份 ADR 里唯一一条写「刻意空壳」的决策 —— 说明这个项目**有**决策纪律,本周是纪律断档。

**动作**:把该文档升格为 **ADR-0013**(校对回写语料),补「否决线 + 回滚 + 停手判据」三段。

### 1.3 决策质量的一个正面信号

12-16 的 `53d7058` 是本周唯一一处**读码发现真缺陷并当场修掉**的提交 —— 且修法是**按表/列存在性分路**,而不是「先补 migration」。理由写在提交信息里:生产 D1 没跑 `migrate_versioning.sql`,原实现的**无条件 LEFT JOIN** 会让每次检索直接 500。修完新增 5 项针对「生产形态库」的测试,worker 750 测试全绿(本地实测复跑确认)。

---

## 2. 技术债新增 / 偿还清单

### 2.1 口径声明(沿用,别再找文件了)

vault 与仓库**都没有**独立技术债台账文件。本报告口径 =
`docs/unfinished-features-2026-12-06.md`(17 项未完成 + D 类 1 + E 类 4 + G 类门禁缺口 4)+ vault `kanban/` 的 blocked / review 卡。

### 2.2 本周新增技术债(实测,非推断)

| ID | 债务 | 证据 | 级别 |
|---|---|---|---|
| **TD-N47** | **生产 bge 主机停机,无监控告警** —— 检索已降级为纯 FTS5,`degraded: true` 只出现在响应体,**无任何告警通道**;CEO 侧不可见 | 生产 `/api/search` 响应 `degraded: true`;bge `/health` `http=000`;仓库无 bge 存活探针 | 🔴 P0 |
| **TD-N48** | **`degraded` 标志没有透传到问答响应** —— 搜索接口带 `degraded`,`/api/qa` 的 `EvidenceRetriever` 接口只返回 `{hits, query}`,**降级状态在问答链路彻底丢失** | `inquiry.service.ts:19` 接口签名;`grep degraded application/inquiry/` **0 命中** | 🔴 P0 |
| **TD-N49** | **`embeddingSearch()` 仍无超时** —— 12-16 只给 `upsert` 加了 5s 超时,**检索侧 `/v1/search` 仍裸 fetch**。本次 bge 是 connection-refused(快速失败,降级正常),但**若改成 TCP 黑洞则 3 次重试 = 3 倍挂死,请求永不返回** | `embedding.acl.ts:49` 裸 fetch vs `:104` `AbortSignal.timeout` | 🔴 P0 |
| **TD-N50** | **「未找到相关规定」被包装成 HTTP 200 假绿** —— `retrieval 8` 条证据但 `citations 0`、`answer` 是兜底文案,调用方**无法区分「语料真没有」与「召回错了」** | 3 个 query 实测全部 200 + 0 引用;`prompt-builder.ts:41` 兜底指令 | 🔴 P0 |
| **TD-N51** | **校对模块的 3 个迁移脚本(`migrate_proofread.sql` / `seed_proofread.sql` / `migrate_proofread_revisions.sql`)** 不在任何 workflow;`deploy.yml` 里 `d1 execute` 计数 = **0** | `grep -rn 'migrate_proofread\|seed_proofread' .github/` 空;`grep -c 'd1 execute' deploy.yml` = 0 | 🟠 P1 |
| **TD-N52** | **`evals/retrieval.jsonl` 的 78 条正向用例期望 ID 已全部失效** —— 期望 `feedlaw2_art005` 等旧 ID,当前语料 3164 条里**一个都不存在**(现存 ID 形如 `02制度文件_...__a018`)。跑 `eval_retrieval.py` 得 **recall@10 = 14.0%**,这是**基线腐烂**不是检索退化 | `feedlaw2_art005 in corpus? False`;`eval_retrieval.py` 输出 14.0% / MRR 0.094 | 🟠 P1 |
| **TD-N53** | **引用准确率基线 1/37 条 ID 已随重建消失**(`__a019_s00`)—— 基线 `generated_at=2026-10-31`,`t_9201c760` blocked 卡已记,仍未重跑 | 37 个 ID 中 1 个不在语料 | 🟡 P2 |
| **TD-N54** | **两份 ADR-0011 编号撞车**(B3 组合条件规则 / B6 领域标记),W49 列为 P1,连续第 3 周未修 | `docs/adr/` 目录并存两份 0011 | 🟡 P2 |
| **TD-N55** | **`eval_minimax.py` 报告头不打印 bge 档位** —— MRR 口径 3 个值并存(第 4 周),且**本次 bge 停机后「生产态/降级态」两档已经无法区分** | `eval_minimax.py:252` 默认 `127.0.0.1:8080`;报告头无档位字段 | 🟡 P2 |
| **TD-N56** | **工作区有 4 个已跟踪文件被改动未提交 + 12 个未跟踪产物**,归属待确认(含 `_probe_*.json`、`a1_*.json`、`doc_dates.json`) | `git status --short` | 🟡 P2 |

### 2.3 本周偿还(实测)

| 项 | 状态 | 证据 |
|---|---|---|
| ✅ **检索 500 风险被代码消除** | `53d7058` 把无条件 `LEFT JOIN` 改为按表/列存在性分路,新增 5 项生产形态库测试 | 本地 worker **750/750 绿**;`hybrid-retriever.no-versioning.test.ts` |
| ✅ **bge upsert 挂死** | `bf4706a` 给 `/v1/upsert` 加 5s `AbortSignal.timeout` | `embedding.acl.ts:104` |
| ✅ **校对回写兼容生产无 `version_id` 列** | `04fe5ed` 按列探测分两条 INSERT 路径 | 提交 + `proofread.repository.impl.ts:275` |
| ✅ **校对后端 503 而非「没有待校对页」** | 表缺失时抛 `ProofreadNotSeededError` → 路由层 503 | `proofread.routes.ts:52-60`;注释明写「校对员会以为都校完了」 |
| ✅ **校对表名 404 误伤** | 路由顺序把静态 `/api/proofread/pages` 排在 `page/:source_file` 之前 | `router.ts:173` |
| ✅ **ADR-0011 之外的 ADR 状态** | 12 份状态明确,无模糊项 | §1.1 表 |
| ⏳ **P0 护栏 5 条** | **0 条兑现** | §4.5 |

### 2.4 偿还缺口小结

| 类别 | W49 | **本周** | 变化 |
|---|---|---|---|
| P0 护栏兑现 | 0 / 5 | **0 / 5** | ➡️ 平(**第 5 周**) |
| 阻塞卡解除 | 0 / 5 | **0 / 5** | ➡️ 平 |
| review 卡 | 2 | **2** | ➡️ 平(B1 37 条规则人工校核 / B5 合规日历) |
| ADR 新增 | 0 | **0** | ➡️ 平(3 周) |
| 技术债台账落盘 | 未做 | **未做** | ➡️ 平(**第 3 周**) |

**当前 blocked 卡 7 张**(A4 阶段 2 重灌不可逆 / A3 四元关联库 / C2 推送通道 / D1 推送 58 commit / E1 生产 D1 修正 GB 13078 / 46_ 目录损坏页重建 / 引用准确率基线重跑),**review 卡 2 张**,**todo 卡 1 张**。

---

## 3. 评测指标变化

### 3.1 检索 recall —— 本地离线,**生产态无法测**(bge 停机)

来源:`evals/eval_minimax.py` + `evals/e4_retrieval_retest.py`,本地索引 3164 条文 / 50 例。

| 指标 | W49 生产态(bge 开) | W49 降级态(bge 关) | **本周实跑** | 判定 |
|---|---|---|---|---|
| recall@10 | 76.0% | 78.0% | **78.0%** | 🟢 与 W49 降级态**持平** |
| recall@20 | 68.0% | 56.0% | **56.0%** | 🟡 与 W49 降级态**持平** |
| MRR | 0.642 | 0.625 | **0.625** | 🟡 与降级态持平,与生产态**仍不一致** |
| negative 精度 | 100% | 100% | **100%**(true_hits=0) | 🟢 持平 |
| E4 目标条文 | rank 1 / 进 cite-8 | rank 1 / 进 cite-8 | **rank 1 / top20=Y / cite8=Y** | 🟢 持平 |

> 🔴 **本周只能测降级态** —— bge 主机停机,`eval_minimax.py` 默认指向 `127.0.0.1:8080`(本地,无服务)→ 静默退化为纯 FTS5。**上表「本周实跑」列全部是降级态数字,与生产当前行为一致;生产态档位本周无数据。**
> 🔴 **「78.0%」不能读作「生产检索质量 78%」** —— 生产现在**就是**降级态(响应体 `degraded: true`),所以这 78% 恰好描述了生产现状。**这是本周唯一真正可比的数字。**
> ⚠️ **MRR 口径第 4 周未收敛**:W49 三值(0.642 生产态 / 0.625 降级态 / 0.647 W48 单值)→ 本周 0.625(降级)与 0.642(生产态,W49 值)仍并存,因 bge 停机**生产态本周无法复测**。`eval_minimax.py` 报告头仍不打印档位 → 报告文件本身无法自证是哪一档。
> ⚠️ **`evals/retrieval.jsonl` 那套 78 条用例已完全腐烂**(TD-N52):跑 `eval_retrieval.py` 得 **recall@10 = 14.0% / MRR 0.094**,与上表 78.0% 差 64 个百分点 —— **两个数字都对,但测的不是同一套用例**。旧套件的期望 ID 在当前语料里一个都不存在。**别拿 14.0% 说「检索崩了」,也别拿 78.0% 说「检索没事」。**

### 3.2 引用准确率 —— 100%,但**测不到答案对错**,且**生产已与之脱节**

| 指标 | 值 | 阈值 | 判定 |
|---|---|---|---|
| 引用准确率 | **100.0%** | ≥95.0% | ✅ |
| 无引用用例占比 | **0.0%** | ≤20.0% | ✅ |
| 答案引用标记与 citations 同步 | 15/15 | — | ✅ |

> 🔴 **本次实跑日志明确写着 `[offline] 用基线缓存复算 15 个用例(不调 API,不烧 token)`** —— 这是**离线复算**,不碰生产。而生产在同期的真实行为是:**基线里的那个 query(「饲料添加剂新品种审定需要提交哪些材料?」)现在生产实测 200 / `answer="未找到相关规定"` / `citations=0`**,而基线记录的 10-31 版本是一条完整的 10 项材料清单答案。
>
> **同一个 query,10-31 能答,12-28 答「未找到」。** 这是**生产行为劣化**的直接证据,也是「引用准确率 100%」这个指标**完全没有能力报警**的直接证据。**引用准确率 100% 与「生产答不出」现在并存。**
>
> ⚠️ 基线 `generated_at = 2026-10-31`,37 个 ID 中 1 个(`__a019_s00`)已随重建消失(TD-N53)。`t_9201c760` blocked 卡已记,未重跑。

### 3.3 answer faithfulness —— **本周仍无法报告(第 5 周)**

| 项 | 值 |
|---|---|
| `evals/qa_faithfulness.jsonl` | **5 行**,内容为 `mock_hits` / `mock_answer` 单测夹具 |
| `eval_qa_faithfulness.py` 是否被 CI 调用 | 🔴 **否** —— `.github/` 全目录仅 `PULL_REQUEST_TEMPLATE.md:15` 一处**人工勾选清单** |
| 真实模型 faithfulness | **无** |

> **这是评测体系的缺口,不是指标持平。** W48 起连续 5 周判定「mock 报告信息量为零」,本周**一行未改**。
> ⚠️ 本周**新增了一层讽刺**:真实生产里「未找到相关规定」这个兜底答案正在被大量触发,而**唯一能测「模型是否忠于证据」的探针仍是 mock**。TD-N50(假绿)要靠真实 faithfulness 探针才能测出来 —— **这个缺口现在正好挡在我们最需要的观测能力上。**

### 3.4 P95 —— 生产实测(2026-12-28,Pages 代理 `siliao-web.pages.dev/api`)

| 端点 | n | min | p50 | **p95** | max | vs W49 |
|---|---|---|---|---|---|---|
| `GET /api/search?q=` | 10 | 1.799s | 2.143s | **3.164s** | 3.164s | 🟢 3.594s → 3.164s(-12%) |
| `POST /api/qa`(非流式) | 5 | 5.663s | 6.251s | **8.012s** | 8.012s | 🟢 **>90s(50% 硬超时)→ 8.012s** |
| `POST /api/qa`(`stream:true`)总时长 | 5 | 5.863s | 6.744s | **7.511s** | 7.511s | 🟡 2.941s → 7.511s |
| `POST /api/qa`(`stream:true`)ttfb | 5 | 0.568s | 0.639s | **0.811s** | 0.811s | 🟢 1.822s → 0.811s |
| bge `ns.hbnongfengyuan.cn/health` | 3 | — | — | **http=000** | — | 🔴 **154ms → 完全不可达** |

> 🟢 **W49 的头号故障已消失**:非流式 `/api/qa` 从「>90s 且 50% 硬超时」变成 **5/5 全部 200,p95 8.012s**。这是**真实修复** —— 生产代码里 `bf4706a`/`53d7058` 等 12-16 的提交里没有一行触及 QA 缓冲路径,所以更可能是**当时 bge 健康、现在 bge 停机**这一环境变量造成的(见下方警告),**不能记为本周的代码功劳**。
> ⚠️ **诚实口径**:n=5~10 只能写**量级**,不能当统计量;单客户端无并发;且本周测的是**降级系统**,与 W49 的**健康系统**不可直接比趋势。
> 🔴 **bge 从 154ms 变成完全不可达**,是本周唯一的**性能恶化**项,也是 §3.1「本周只能测降级态」的根因。

### 3.5 🔴 生产问答质量实测 —— **本周最重要的发现**

三个 query 实测(UTF-8 正确编码,经 Python 写 body 文件避免 GBK 控制台乱码):

| query | HTTP | `answer` | `citations` | `retrieval` | `elapsed_ms` |
|---|---|---|---|---|---|
| 维生素A 推荐添加量 | 200 | `未找到相关规定` | **0** | 8 | 5320 |
| 饲料添加剂安全使用规范对硫酸铜在猪育肥期的限量 | 200 | `未找到相关规定` | **0** | 8 | 3858 |
| **饲料添加剂新品种审定需要提交哪些材料?**(10-31 基线 query) | 200 | `未找到相关规定` | **0** | 8 | 5141 |

**检索有 8 条证据,引用是 0 条,HTTP 是 200。** 这就是 TD-N50 的「假绿」:调用方拿到一个**结构完整、状态正常、答案合法**的响应,内容却是兜底文案。

**根因链(逐段实测,非推断)**:

1. **bge 停机** → `47.108.112.118:80/443` connection refused(3/3 次,Python socket 实测)→ 生产检索 `degraded: true`,**只剩纯 FTS5**
2. **纯 FTS5 召回离题** —— 实测「维生素A 推荐添加量」返回的 20 条命中是:食品中酸价测定国标 / 进口饲料登记材料公告 / 农业农村部通知 / 食品安全专项通知 —— **没有一条讲维生素 A 添加量**
3. **LLM 拿到离题证据** → 按 `prompt-builder.ts:41` 的指令「若证据不足以回答,直接回复:未找到相关规定」→ 输出兜底文案
4. **`degraded` 标志在问答链路丢失**(TD-N48)→ 调用方**看不到**降级状态
5. **HTTP 200** → 监控**看不到**异常

> 🔴 **合规场景下,「未找到相关规定」和答错一样有害** —— 用户无法区分「这条法规真没有」与「bge 挂了导致没召回到」。项目自己的代码注释(`llm.acl.ts:119-120`)早就写明了这条:**「合规场景下答'未找到'和答错一样有害」**,而这周它正在成真。
>
> ⚠️ **一条重要的澄清**:`未找到相关规定` 这个兜底是**模型按指令正确执行**的结果,不是模型故障。**问题在检索层(降级 + 召回离题)+ 可观测层(标志丢失 + 假绿)**,不在 LLM。

### 3.6 CI 门禁现状 —— **覆盖的故障类型本周仍为 0 类(第 5 周)**

| 门禁 | 当前值 | 能否拦住本周故障 |
|---|---|---|
| worker 单测 / typecheck | **750/750 绿**(本地实测复跑) | ❌ |
| web 单测 | **63/63 绿**(本地实测复跑) | ❌ |
| minimax recall@10 门禁 | 78.0% ≥ 70% ✅ | ❌ |
| 引用准确率门禁 | 100% ≥ 95% ✅(离线复算) | ❌ |
| playwright e2e | 已接线 | ❌ |
| api-contract 门禁 | `workflow_dispatch` **手动触发** | ❌ |
| **`eval_qa_faithfulness`** | 🔴 **无 CI job** | ❌ |
| **bge 存活探针** | 🔴 **无** | ❌ |
| **`degraded` 告警** | 🔴 **无** | ❌ |

**4 个 workflow**(`ci.yml` / `api-contract.yml` / `deploy.yml` / `seed-compliance.yml`)—— **没有一个能拦住本周的 2 类生产故障**(bge 停机无告警 / 问答假绿)。

> 🔴 **`deploy.yml` 里 `d1 execute` 计数 = 0** —— 部署流水线**不含任何数据库迁移**。这意味着 **「push 即部署」与「schema 变更」之间永远没有绑定**,TD-N51 是它的第三次复发。

---

## 4. 下周重点

### 4.1 头号优先级(只有这一件)

**恢复 bge 主机,并把「降级」变成一个会被看见的状态。**

理由(全部实测,不是判断):
- bge 已停机,生产检索**已经**退化为纯 FTS5,`degraded: true` 已经在响应里躺着 —— **这是当前唯一正在持续损害生产质量的东西**,且它**每天都在恶化**(召回越来越偏 → 兜底文案越来越多)。
- 上周的 E4 修复(bge 降级态 recall@10 78.0%、E4 目标条文 rank 1)在**降级态依然成立**,说明纯 FTS5 并非全废 —— **但离题召回**(维生素A → 酸价国标)证明它扛不住自然语言查询。**bge 恢复是召回质量的分水岭,不是锦上添花。**

**验收物(可数,5 条)**:
1. `curl https://ns.hbnongfengyuan.cn/health` 返回 **200**(连续 5 次)
2. 生产 `GET /api/search?q=维生素A 推荐添加量` 响应 `degraded` 字段为 **`false`**
3. 生产 `POST /api/qa`(同一 query)**`citations > 0`** 且 `answer` **不是**「未找到相关规定」
4. `/api/qa` 响应体**新增 `degraded` 字段**(修 TD-N48),`/api/search` 与 `/api/qa` 口径一致
5. **bge 存活探针进 CI**(修 TD-N47):一个 job 定时打 `/health`,失败即红 —— **这是 5 条 P0 护栏里唯一能立刻做、且验收物可数的那一条**

**前置**:阿里云控制台登录 + 实例状态确认。**本机无 SSH 与云账号,判不出是「实例停机 / 到期释放 / 安全组拦截 / nginx+容器全挂」中的哪一种** —— `ping` 通、`nslookup` 解析正常(47.108.112.118)、但 80/443 **connection refused**(不是 timeout,说明主机活着而**服务没在监听**)。**这四条只能由 CEO 登控制台区分。**

**为什么是这一件而不是「推 58 个 commit」**:这 58 个 commit 里,`53d7058` 已经把「检索 500」的风险消掉了(实测 750 测试绿),**push 的技术风险本周确实下降了**;但 **push 不能修 bge**,而且**如果 bge 还停着就 push,上线的是一个「检索已知降级、问答已知假绿」的系统** —— **上线一个已知坏掉的版本,比不上线好 —— 尤其对合规问答,「答不出来」会被误读成「这条法规没有」。**

### 4.2 P1 · 本周内可补(不需拍板)

| # | 动作 | 依据 | 验收物 |
|---|---|---|---|
| 1 | `embeddingSearch()` 加 `AbortSignal.timeout`(与 12-16 的 upsert 同款) | TD-N49:裸 fetch 无超时,TCP 黑洞时 3 倍挂死 | 1 个断言 + 1 次真红 |
| 2 | `degraded` 透传到 `/api/qa` 响应 | TD-N48:接口签名丢了降级状态 | 1 条响应字段 |
| 3 | **真绿假绿分离**:检索有证据但引用为 0 时,响应带 `no_answer_reason: "insufficient_evidence"`,并**接入监控** | TD-N50:假绿 | 1 个真红告警 |
| 4 | `migrate_versioning.sql` + `migrate_proofread.sql` **进 `deploy.yml` 部署前置步骤** | TD-N51 + TD-N46;`d1 execute` 计数 0 | deploy.yml 里有 `d1 execute` |
| 5 | `docs/tech-debt.md` 落盘(**第 3 周**) | TD-N46,已成 4 周未兑现的 P1 | 文件存在 |
| 6 | 两份 ADR-0011 补号(B6 → 0013) | TD-N54,第 3 周 | 目录无重复 |
| 7 | **OCR 校对模块升格 ADR-0013**(补否决线/回滚/停手判据) | §1.2:能改语料的路径没决策记录 | ADR 文件 |
| 8 | `evals/retrieval.jsonl` 期望 ID 重建(78 条 → 当前语料 ID) | TD-N52:旧套件全腐烂,14.0% 是假数字 | recall 与 78% 同量级 |
| 9 | `eval_minimax.py` 报告头打印 bge 档位 | TD-N55,MRR 口径第 4 周 | 报告头有档位字段 |
| 10 | **`eval_qa_faithfulness` 进 CI job**(5 条 P0 护栏里最该先做的) | §3.3,第 5 周 | CI 出现该 job |

### 4.3 等拍板,不排期

1. **bge 实例处置**:阿里云实例是停机 / 到期 / 安全组拦截 / 容器全挂?—— **本机判不出**,需控制台权限
2. **B1**:是否维持「不 approve 任何一条」否决线 —— 30/37 列语义错,判定引擎会把**合法配方判超标**(合规场景下比不回答更危险)
3. **A4 阶段 2 重灌窗口**(不可逆,须备份 + dry-run + 人工拍板)
4. **C2 监测推送通道**:业务方定「通知对象」与「通道」
5. **D1 生产备份责任人**(58 commit 的 D1 写权限与备份仍无着落)
6. **OCR 校对模块报价**:5.12 万~15.0 万 / 21~41 人天 —— 商业口径需业务方确认

### 4.4 下周不做(明确写出来,防止又长出一堆承诺)

- ❌ **不推 58 个 commit** —— 理由见 §4.1;bge 没恢复前上线 = 上线一个已知降级的系统
- ❌ **不同时做数值断言 + 熔断 + faithfulness 进 CI** —— **一次只做一件,做成一件**
- ❌ **不做 rerank** —— 已有数据否决(C-c),维持
- ❌ **不做 Unlimited-OCR 横评** —— 硬件门槛未解除(ADR-002 延期不变)
- ❌ **不接 GraphRAG** —— 缺 DeepSeek key(402 余额不足)
- ❌ **不重灌 D1** —— 不可逆,等 A4 阶段 2 窗口 + 备份责任人
- ❌ **不 approve 任何一条 B1 规则** —— 等人工校核

---

## 5. 技术债台账(本周快照 · 口径见 §2.1)

| 状态 | 数量 | 明细 |
|---|---|---|
| 🔴 本周新增 | **10** | TD-N47 ~ TD-N56 |
| 🟢 本周偿还 | **6** | 检索 500 消除 / upsert 超时 / 回写兼容 / 503 语义 / 路由顺序 / ADR 状态明确 |
| 🔴 连续未兑现 | **3** | P0 护栏(5 周)· 技术债台账落盘(3 周)· ADR 编号撞车(3 周) |
| ⏸ 阻塞待拍板 | **7 卡** | A4 / A3 / C2 / D1推送 / E1 / 46_损坏页 / 引用基线重跑 |
| 👁 待人工 | **2 卡** | B1 规则校核 / B5 合规日历 |
| 📋 todo | **1 卡** | `eval_citation_accuracy.py --update-baseline` 缺失败守卫 |

---

## 6. 跨周连续性计数器(周报脊梁)

| 计数器 | W49 | **W53** | 变化 |
|---|---|---|---|
| **护栏落地周数** | 4 周 0 交付 | **5 周 0 交付** | 🔴 恶化 |
| **未 push commit 数** | 46 | **58** | 🔴 +12 |
| **`main` 漂移** | 停 2026-10-28(第 7 周),差 335 | **停 2026-10-28(第 9 周),差 347** | 🔴 恶化 |
| **schema migration 进 CI** | `migrate_versioning.sql` 不在 workflow | **仍不在**;`deploy.yml` `d1 execute` = 0;新增 3 个校对脚本同样不在 | 🔴 恶化(第 3 次复发) |
| **ADR 新增** | 0 | **0** | 🔴 3 周连续 |
| **技术债台账** | 未落盘 | **未落盘** | 🔴 第 3 周 |
| **MRR 口径** | 3 值并存 | **仍并存**(生产态本周无法复测,bge 停机) | 🔴 第 4 周 |
| **faithfulness 可报** | 否 | **否** | 🔴 第 5 周 |
| **非流式 QA P95** | >90s(50% 超时) | **8.012s(5/5 全 200)** | 🟢 恢复(但归因存疑,见 §3.4) |

---

## 7. 文件名治理

历史报告文件名一直错写为 `weekly-report-2026-08-28.md`(任务指定路径)。本次已按标准动作归档:

| 文件 | 内容 | 状态 |
|---|---|---|
| `weekly-report-2026-11-16.md` | W47 | 保留 |
| `weekly-report-2026-11-23.md` | W48 | 保留 |
| `weekly-report-2026-12-07.md` | **W49(12-01~12-07)** | 🆕 本次由 `weekly-report-2026-08-28.md` 重命名而来,已校验 **23919 B / 294 行** |
| `weekly-report-2026-08-28.md` | **W53(本次)** | 🆕 新建 |

> ⚠️ **12-07 → 12-28 中间 3 周(W50/W51/W52)无周报产出** —— 本报告因此跨 3 个自然周,§1.1 的「3 周零 ADR」是这个口径下的结论。

---

## 8. 本周取证清单

**vault**:`find` 全量 + mtime 排序(87 个文件)· `kanban/` 状态计数(done 31 / blocked 7 / review 2 / todo 1)· `projects/siliao/技术决策.md` · `projects/siliao/性能基线.md`

**代码仓**(`E:/workspace/siliao` @ `53d7058`,386 commits):
`git log --since` 全量 · `rev-list --count origin/..HEAD` · `rev-list main..deploy` · `git ls-tree` ADR/CI/evals/docs 清单 · **CI 4 个 workflow 逐文件审计** · **护栏全仓 grep**(`numeric-grounding` / `citation-validator` / `circuit-breaker` / `eval_qa_faithfulness`)· `migrate_versioning.sql` 全仓追踪 · `git diff --stat 6e450e9..HEAD`(31 files / 10584 行)· `git status --short`

**本地真跑**:
`npx vitest run`(query/worker)= **55 files / 750 tests 绿** · `npm test`(web)= **6 files / 63 tests 绿** ·
`python evals/eval_minimax.py` = recall@10 **78.0%** / recall@20 **56.0%** / MRR **0.625** / neg **100%** ·
`python evals/e4_retrieval_retest.py` = E4 rank 1 / top20=Y / cite8=Y / OLD 76.0%→NEW 78.0% ·
`python evals/eval_citation_accuracy.py` = **100.0%**(`[offline]` 缓存复算)· `python evals/eval_retrieval.py` = **14.0%**(基线腐烂)

**生产实测**:
`/api/search` n=11(含 UTF-8 正确编码 2 组)· `/api/qa` 非流式 n=6 · `/api/qa` stream n=5(总时长 + ttfb)· `/api/documents`(196 文档 / 3162 条文)· `/api/entities` · `/api/monitoring/runs` · `/api/versions` **404** · `/api/calendar` **404** · `/api/limits` **404** · `/api/proofread/pages` **404** ·
bge:`nslookup`(→47.108.112.118)· `ping`(2/2 通,21ms)· `curl /health` ×3(`http=000`)· **Python socket 直连 80/443 ×3 → `ConnectionRefusedError [WinError 10061]`** · 本地 `127.0.0.1:8080`(`exit=7`)

**产出**:本文件(2026-W53)· 归档 `weekly-report-2026-12-07.md`(W49)

---

> **口径提醒**:检索指标是**本地索引离线值**;**本周 bge 停机,只有降级态数字可测**,而生产当前正处于该降级态 —— 78.0% 描述的是生产现状而非理想形态;引用准确率 100% 是**离线复算**,**测不到答案对错**,且**生产已与之脱节**(同一 query 10-31 能答、12-28 答「未找到」);P95 为单客户端无并发采样,n=5~10 只作量级参考,**非流式 QA 的恢复归因存疑**(bge 健康期→停机期);bge 停机原因**本机判不出是哪一种**,需控制台权限;`/api/search` 与 `/api/qa` 均走 Pages 代理(与 W47~W49 同路径,横向可比)。
>
> **关联文件**:`docs/ocr-proofread-module-2026-12-11.md`(校对模块设计 + 报价,待升 ADR-0013)· `docs/unfinished-features-2026-12-06.md`(17 项 + D/E/G 类)· `docs/adr/0007`~`0012` · `evals/minimax_retrieval_report.md` · `evals/citation_accuracy_report.md` · `evals/qa_faithfulness.jsonl`(mock)· `query/worker/migrate_versioning.sql` + `migrate_proofread*.sql`(**均不在任何 CI**)· `query/worker/src/infrastructure/persistence/retrieval/hybrid-retriever.adapter.ts`(:166 `hasVersionTables` 分路)· `query/worker/src/interfaces/acl/embedding.acl.ts`(:49 裸 fetch 无超时 / :104 upsert 有 5s 超时)· `query/worker/src/application/inquiry/inquiry.service.ts`(:19 接口丢 `degraded`)
