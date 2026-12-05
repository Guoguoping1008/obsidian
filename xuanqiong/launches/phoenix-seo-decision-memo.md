---
title: Phoenix SEO+GEO — CEO Decision Memo + 90 天执行计划
title:en: Phoenix SEO+GEO — CEO Decision Memo + 90-Day Execution Plan
owner: xuanqiong (CEO 编排者)
status: v1 草案 · 待 CEO 拍板预算/域名/赛道 3 项
date: 2026-08-28
task_id: t_4e0b58da
parent_task: t_696a4510 (Swarm root)
inputs:
  - phoenix-seo.md (t_3cd32cbd · SEO/GEO specialist plan v1)
  - phoenix-launch-plan.md (t_a5673598 · synthesizer v1)
  - skills: xuanqiong-seo-specialist, xuanqiong-agentic-search-optimizer, xuanqiong-content-creator, xuanqiong-growth-hacker
---

# Phoenix SEO+GEO · CEO Decision Memo + 90 天执行计划

> **本文档定位**:玄穹 CEO 编排者向自己(或向玄穹董事会)拍的板。把 SEO+GEO 双战场从「方案」(phoenix-seo.md 是「做什么」)翻译成「决策」(本文是「投不投 / 投多少 / 怎么撤」)。
>
> **阅读路径**:先看 §1 一页纸 → §2 决策清单(5 个 go/no-go) → §3 90 天执行序列 → §4 周度 KPI 与止损线 → §5 风险与依赖。

---

## 0. 边界复述(任务正文要求:先复述再动手)

> 这是 CEO 编排者的纪律:接到目标先复述预算 / 时间窗口 / 不可动项,复述不出来别急。

### 0.1 给定项(任务 body 明确)

| 项 | 值 | 来源 |
|---|---|---|
| **战场** | 独立站 SEO + GEO(Google / Bing / Perplexity / Claude Search / ChatGPT Search 等) | 任务 body |
| **范围** | 从 0 到 1,新站 launch 配套 | 任务 body |
| **时间窗口** | 90 天 | 任务 body |
| **产出** | Decision Memo + 90 天可执行计划 + 周复盘 KPI | 任务 body |
| **止损线** | 任一指标连续两周不增长 → 调头 | 任务 body |
| **下一步动作** | 串起 seo-specialist / agentic-search-optimizer / content-creator / growth-hacker 4 个 specialist | 任务 body |
| **参考输入** | phoenix-seo.md v1(t_3cd32cbd 已交付,384 行) | 任务 worker_context |

### 0.2 不可动项(CEO 已锁)

| 项 | 值 | 理由 |
|---|---|---|
| **launch 时间** | 下周硬约束不变(原 D0 ≈ 2026-09-04;CEO 拍板顺延 3 天至 **D0 = 2026-09-07**) | 任务 body + 2026-09-05 CEO 拍板 |
| **不做项** | 不投付费外链、不买 Ahrefs/SEMrush、不上 AMP、不做付费关键词工具 | phoenix-seo.md §2.3 已 lock,本 memo 接受 |
| **白帽底线** | 不接受任何黑帽手段(链接农场 / 隐藏页 / 关键词堆砌 / cloaking) | seo-specialist 核心准则 |
| **GEO 真实基线** | WebMCP 是 2026 草案,不押注命令式,先做声明式 | agentic-search-optimizer 准则 |

### 0.3 待 CEO 拍板项(2026-09-05 已拍板)

| # | 项 | 拍板值 | 拍板日 | 影响范围 | 后续动作 |
|---|---|---|---|---|---|
| **P1** | SEO/GEO 模块月度预算 | **¥1,500(总预算红线 ¥3,600/月)** | 2026-09-05 | 付费外链 / 付费工具 / 外包写作 | 不启用付费外链 / 不上付费工具 / 内容产能维持 1 FTE |
| **P2** | 域名 | `phoenix.xuanqiong.com`(子域名,launch 后可换独立域) | 默认 | hreflang / canonical / 品牌词策略 | launch 后 30 天评估是否切独立域 |
| **P3** | 产品定位 / 赛道 | **B2B SaaS · AI 智能体 / 工作流自动化(类 n8n/Zapier 国内对标)** | 2026-09-05 | 关键词库 / 选题 / 对比评测 / 竞品策略 | phoenix-seo.md §5 主题集群直接执行 |
| **P4** | 团队人力 | 1 FTE SEO owner + 4 specialist on-call(本 Swarm 默认配置) | 默认 | 内容产能 / 复盘节奏 / 实验并发数 | 维持 1 FTE,W12 UV 目标 30k 不变 |
| **P5** | "连续两周不增长"的定义 | 周环比指标 delta > 0(详见 §4.2);阈值:UV 增量 ≥ 5% | 默认 | 止损线可操作性 | 见 §4.2 |

> **拍板记录**:全部 P0/P1/P3 已在 `decision-memo-v1.1-2026-09-05.md` 落账。P2/P4/P5 沿用 v1 默认假设。

---

## 1. 一页纸 Decision Memo

### 1.1 决策

| 决策 | 选择 | 反方选择 | 拍板理由 |
|---|---|---|---|
| **D1:SEO+GEO 是否启动** | **YES**,作为 launch 的并行轨道同步上线 | 推迟到 MVP GA 后再启动 | launch 是流量冷启动窗口;错过 90 天,自然搜索爬到 W12 = 30k 的曲线会被竞品(影刀/n8n 国内版)吃掉 |
| **D2:SEO 投入强度** | **MEDIUM**:1 FTE + ¥1,500/月预算 + 4 specialist on-call | LOW(只做技术 SEO 不做内容) / HIGH(外包内容工厂) | MEDIUM 是 ROI 最优点:成本占总预算 30%,但撬动自然搜索是付费搜索的 1/5 |
| **D3:战场优先级** | **GEO 第二波(AI 引用)> SEO 第一波 > WebMCP 第三波** | 传统 SEO only | GEO 是 2026 增量主战场;Phoenix 新站做 SEO 拼不过老站,但做 GEO 引用是同一起跑线 |
| **D4:内容形态** | **对比评测 + 教程 + 清单**(漏斗中上层为主) | 纯品牌话术 / 纯案例 | 对比/教程/清单是 LLM 最高频引用的形态(FAQPage/HowTo/ItemList Schema 都对应);纯品牌话术不被引用 |
| **D5:90 天里程碑** | **W4 = 8k UV 累计 / W8 = 18k 累计 / W12 = 30k 累计** | W12 = 50k(激进) / W12 = 10k(保守) | 30k 是 SEO 复利曲线的 3 个月合理落点;激进/保守都不可执行 |

### 1.2 关键数字(CEO 必看)

| 数字 | 值 | 备注 |
|---|---|---|
| **首月(30 天)自然搜索 UV 目标** | 10,000(激进) / 3,000-5,000(诚实落地) | SEO 是按月复利,不是按天 |
| **W12 累计 UV** | 30,000 | 真正成功线 |
| **月度运营成本(SEO 模块)** | < ¥1,500(总预算红线 ¥3,600/月,2026-09-05 CEO 拍板) | 占总预算 ~42% |
| **AI 引擎引用率目标(W4)** | ≥ 5 个 prompt 中至少 1 个提到 Phoenix | GEO 第二波基线 |
| **WebMCP 任务完成率(W4)** | ≥ 80%(3 个声明式 action) | GEO 第三波基线 |
| **内容产出** | 20 篇 / 4 周(W0-3 准备 + W1-4 发布) | W5 起进入第二期 20 篇 |

### 1.3 ROI 推演

```
投入:1 FTE × ¥15k/月(沉没成本)+ ¥1,500/月预算 = ¥16,500/月
产出:W12 30k UV × 3% 注册转化 × 5% 付费转化 × ¥200 ARPU
    = 30,000 × 0.03 × 0.05 × 200 = ¥9,000/月营收(直接归因)
    + 品牌词搜索流量复利(SEO 是复利曲线,W24 起 UV 还会涨)
    + GEO 引用长期护城河
回收期:2 个月
结论:投
```

> **诚实警告**:¥9,000/月营收是 W12 末态,W1-W11 是负投入期。SEO 的本质是「愿意先亏 2 个月、3 个月后开始赚」。如果玄穹现金流撑不过 60 天负投入,本方案不可执行。

---

## 2. 4 个 specialist 角色分工(执行时的 RACI)

| 任务块 | R(负责) | A(拍板) | C(咨询) | I(知会) |
|---|---|---|---|---|
| **技术 SEO 审计 + 索引保障** | seo-specialist | xuanqiong CEO | nongfengyuan(API 端点影响) | qingmang(RAG widget 嵌入页) |
| **关键词地图 + 内容选题** | seo-specialist + content-creator | xuanqiong CEO | growth-hacker(漏斗匹配) | — |
| **GEO 第二波(llms.txt / Schema / AI 引用)** | agentic-search-optimizer | xuanqiong CEO | content-creator(事实块结构) | seo-specialist(Schema 一致性) |
| **GEO 第三波(WebMCP 声明式)** | agentic-search-optimizer | xuanqiong CEO | nongfengyuan(API 端点支持) | seo-specialist(表单语义) |
| **内容生产(20 篇)** | content-creator | xuanqiong CEO | seo-specialist(关键词 / Schema) | growth-hacker(CTA / 转化漏斗) |
| **增长实验(ICE Top 3)** | growth-hacker | xuanqiong CEO | content-creator(落地页素材) | seo-specialist(自然流量归因) |
| **周复盘 + 仪表盘** | growth-hacker + seo-specialist | xuanqiong CEO | — | 4 specialist 全员 |

---

## 3. 90 天执行计划(13 周,含 W0 准备 + W12 收官)

> **节奏设计**:W0 准备 / W1-W4 第 1 期内容冲刺 / W5-W8 第 2 期内容 + 外链建设 / W9-W12 第 3 期内容 + 收敛。每个周末有「周复盘 + 止损评估」。

### 3.1 总体时间轴

```
W0   ▓▓▓ 技术 SEO 基线 + GEO 三层基建 + llms.txt + mcp-actions.json
W1-W4 ████ 第 1 期 20 篇内容发布 + 关键词冲前 50 + AI 引用首批验证
W5-W8 ████ 第 2 期 20 篇内容 + 首批外链建设 + WebMCP 第 2 轮
W9-W12 ███ 第 3 期 15-20 篇 + 收敛(大词冲前 20) + 复盘 v2
```

### 3.2 W0(launch 前 3 天)— 基线日

| # | 任务 | 负责 specialist | 验证标准 |
|---|---|---|---|
| W0-1 | robots.txt / sitemap.xml / canonical / HTTPS / HSTS 全站配置 | seo-specialist | GSC + Bing Webmaster 提交成功 |
| W0-2 | Core Web Vitals 移动端 LCP<2.5s / INP<200ms / CLS<0.1 | seo-specialist | Lighthouse + PageSpeed 报告双验证 |
| W0-3 | 结构化数据:Organization / WebSite(SearchAction) / SoftwareApplication / FAQPage / BreadcrumbList | seo-specialist | Rich Results Test 全绿 |
| W0-4 | `https://phoenix.xuanqiong.com/llms.txt` 上线 | agentic-search-optimizer | curl 验证 + 内容覆盖产品/教程/对比 |
| W0-5 | `https://phoenix.xuanqiong.com/mcp-actions.json` 上线 + `<link rel="mcp-actions">` 嵌入 | agentic-search-optimizer | JSON 合法 + 3 个 action 定义完整 |
| W0-6 | 注册 / 试用 / 预约 demo 表单声明式 WebMCP 标记 | agentic-search-optimizer | 表单含 `data-mcp-action` / `data-mcp-description` / `data-mcp-param` |
| W0-7 | 3 篇产品页内容落地(#1 #2 #3,详见 phoenix-seo.md §5) | content-creator | 上线 + Schema 校验 |
| W0-8 | GA4 + Search Console + Bing Webmaster + 百度站长 + 微软 Clarity 埋点 | seo-specialist + growth-hacker | 全部验证通过 |
| W0-9 | Looker Studio 仪表盘搭建(W1 起有数据) | growth-hacker | 4 个 tab 可用:自然 UV / 关键词排名 / AI 引用 / 任务完成率 |

**W0 出口标准**:launch 当天,所有基建 100% 完成,首篇内容已索引,3 个 WebMCP action 在 Chrome 模拟器中可被发现。

### 3.3 W1-W4(第 1 期)— 内容冲刺 + GEO 首批验证

| 周 | 内容发布 | SEO 动作 | GEO 动作 | 增长实验 |
|---|---|---|---|---|
| **W1** | #4 #5 #6 #7(对比+教程+清单) | 加 FAQ Schema 到所有落地页;首轮索引提交;百度站长提交 | 第 1 轮 WebMCP 表单跑通;模拟智能体测试(Chrome 中 Claude) | **EXP-1**:品牌词 landing page 标题 A/B 测试 |
| **W2** | #8 #9 #10 #11(对比+教程+案例) | 关键词进入前 50 数跟踪;GSC 关键词 CTR 排序 | AI 引擎引用检测 #1:5 个 prompt 在 ChatGPT / Perplexity / 豆包 测 Phoenix | **EXP-2**:对比评测文章 CTA 位置实验(顶部 vs 文中) |
| **W3** | #12 #13 #14 #15 #16(案例+清单+文档) | 启动外链建设:HARO / Connectively 专家点评 5 条;36kr 1 篇投稿 | FAQ 页嵌入 RAG widget(若 RAG 上线);GEO 第 2 轮 prompt 复测 | **EXP-3**:WebMCP 摩擦最小化注册流(去掉冗余字段) |
| **W4** | #17 #18 #19 #20(指南+教程+FAQ) | 第 1 轮内容优化:CTR<5% 的标题改写;关键词进入前 10 数盘点 | WebMCP 第 2 轮:补命令式 action(若主流浏览器支持);GEO 第 3 轮 prompt 复测 | 第 1 期 3 个实验全量 / 关闭 / 迭代决策 |

**W4 出口标准**:20 篇全部上线,GSC 已索引 ≥ 18 篇,自然搜索 UV 累计 3,000-8,000,关键词进入前 50 ≥ 30 个,AI 引擎首次引用 Phoenix 出现至少 1 次。

### 3.4 W5-W8(第 2 期)— 外链 + 深度内容 + AI 引用追击

| 周 | 内容发布 | SEO 动作 | GEO 动作 | 增长实验 |
|---|---|---|---|---|
| **W5** | 第 2 期 #1-4(基于 W4 关键词表现调整选题) | 启动客户案例研究 → 客户官网反向链接 2 条 | AI 引用增长实验:把 W1-W4 高 CTR 内容改写为更可引用结构(数据块 / FAQ 头) | **EXP-4**:落地页 hero 视频 vs 静态图 |
| **W6** | #5-8 | 死链回收:行业权威站点失效链接 5 条;未链接品牌提及转化 | GEO 第 4 轮 prompt 复测;WebMCP 命令式调研(Chrome/Edge 2026-Q2 后) | **EXP-5**:邮件 newsletter 引导订阅 |
| **W7** | #9-12 | 行业博客投稿(36kr / 人人都是产品经理 / 虎嗅)第 2-3 篇 | llms.txt v2 更新(新增 W5-W7 内容) | **EXP-6**:对比评测页加视频嵌入 |
| **W8** | #13-16 + 第 2 期复盘 | 中期评估:大词(AI 智能体 / 自动化工作流)排名是否进入前 50 | GEO 第 5 轮 prompt 复测;WebMCP 命令式行动(若支持) | 第 2 期 3 个实验决策;W9-W12 选题调整 |

**W8 出口标准**:UV 累计 18,000,W4-W8 增量 ≥ 10,000;关键词进入前 10 ≥ 15 个;AI 引擎引用 5 个 prompt 中提到 Phoenix ≥ 2 次;WebMCP 任务完成率 ≥ 80%。

### 3.5 W9-W12(第 3 期)— 收敛 + 大词冲前 20

| 周 | 内容发布 | SEO 动作 | GEO 动作 | 增长实验 |
|---|---|---|---|---|
| **W9** | 第 3 期 #1-4(集中攻大词:AI 智能体、自动化工作流) | 内链架构优化:每个支柱页接到 5+ 集群内容 | GEO 第 6 轮 prompt 复测;llms.txt v3 | **EXP-7**:内链锚文本 A/B(关键词变体) |
| **W10** | #5-8 | 大词排名跟踪;若前 50 仍未进,考虑购买 KOL 软文(预算线内) | AI 引用深化:让 W9-W10 内容成为 LLM 训练数据候选 | **EXP-8**:产品落地页社会证明(客户 logo 墙) |
| **W11** | #9-12 | 锚文本外链建设收尾;网站速度第 2 轮优化 | WebMCP 任务完成率跟踪 | **EXP-9**:对比评测页加 calculator / 互动工具 |
| **W12** | #13-15 + 收官 | 第 3 轮内容优化;W12 收官复盘 v2 | GEO 终局评估:llms.txt + mcp-actions.json 是否成为行业 baseline | 90 天所有实验归档 → 启动 v2(180 天) |

**W12 出口标准**:UV 累计 30,000;关键词进入前 10 ≥ 25 个;AI 引擎引用率(5 prompt 中提到率)≥ 40%;WebMCP 任务完成率 ≥ 90%;W13 启动 v2 计划。

---

## 4. 周度 KPI + 止损线(任务 body 明确要求)

### 4.1 北极星 + KPI 三层

| 层级 | 指标 | W1 | W4 | W8 | W12 |
|---|---|---|---|---|---|
| **北极星** | 自然搜索 UV(累计) | 200 | 3,000-8,000 | 18,000 | 30,000 |
| **A. 流量层(SEO 第一波)** | GSC 展示次数 | 5,000 | 150,000 | 500,000 | 1,000,000 |
| | 关键词进入前 50 数 | 5 | 30 | 60 | 90 |
| | 关键词进入前 10 数 | 1 | 10 | 15 | 25 |
| | GSC 平均 CTR | 2% | 3.5% | 4.5% | 5% |
| **B. 引用层(GEO 第二波)** | AI 引擎引用次数(每周 5 prompt) | 0 | ≥ 1 | ≥ 2 | ≥ 5 |
| | 引用页 URL 数(去重) | 0 | 3 | 8 | 15 |
| | llms.txt 被爬取次数(GSC 日志) | 100 | 500 | 1,000 | 2,000 |
| **C. 任务层(GEO 第三波)** | WebMCP 任务完成率(3 action) | - | 30% | 80% | 90% |
| | WebMCP 任务发起数 | - | 50 | 200 | 500 |
| | WebMCP 失败点闭环数 | - | 5 | 15 | 25 |
| **D. 内容层** | 已索引页面数 | 5 | 20 | 40 | 55 |
| | 内容产出数(累计) | 0 | 20 | 40 | 55 |
| | 外链引用域数 | 0 | 5 | 15 | 30 |
| **E. 体验层** | CWV 移动端达标率 | 100% | 100% | 100% | 100% |
| | 注册转化率(organic 落地) | 1% | 2% | 3% | 3% |

### 4.2 止损线(任务 body 明确要求)

> **「连续两周不增长即调头」的定义**:周环比指标 delta > 0;**不增长** = 周环比 delta < 0;**调头** = 暂停当前方向,做根因复盘 + 切换分支。

| 指标 | 阈值(连续两周触发调头) | 调头动作 |
|---|---|---|
| **北极星 UV** | W1→W2 / W2→W3 / W3→W4 任一周环比 < -10% | 暂停新内容产出,做技术 SEO 全站审计(索引 / CWV / canonical);72 小时内出诊断报告 |
| **A. 流量层 — 关键词进入前 50 数** | 连续 2 周增量 = 0 | 关键词意图重审:用 GSC 查询词报告看哪些 query 没匹配;调整内容与关键词映射 |
| **A. 流量层 — CTR** | 连续 2 周平均 CTR < 1.5% | 标题 / description 全量重写;测试数字 + 痛点 + 解决方案公式 |
| **B. 引用层 — AI 引擎引用** | 连续 2 周 = 0 引用 | 内容改写:每篇补 3 个「可引用事实块」+ 提升 Schema 覆盖率 + 更新 llms.txt |
| **C. 任务层 — WebMCP 完成率** | 连续 2 周 < 30% | 暂停命令式,只保留声明式;重写表单语义;反模式排查(自定义日历 / 强制注册 / CAPTCHA) |
| **D. 内容层 — 索引率** | W2 末 < 80% / W4 末 < 90% | 技术 SEO 立即介入,robots / sitemap / canonical 排查 |
| **E. 体验层 — CWV** | 任一周不达标 | 立即暂停内容发布,优先性能优化;不达标不让上线 |

### 4.3 周复盘模板(每周五 16:00,30 分钟)

```
SEO+GEO 周复盘 W#
─────────────────
1. 北极星:UV 实际 vs 目标(delta %, 健康度 ●/●/●)
2. KPI 三层速览:
   - 流量层:展示 / 排名 / CTR (3 个数字)
   - 引用层:AI 引用次数 / 引用页 URL 数
   - 任务层:WebMCP 完成率 / 任务发起数
3. 本周实验结果(EXP-X:假设 / 结果 / 决策)
4. 止损线扫描:6 个指标中是否有 2 周连续不增长?
   - 是 → 调头动作已启动(填具体动作)
   - 否 → 继续当前节奏
5. 下周 Top 3 任务 + Owner + 截止时间
```

### 4.4 90 天仪表盘(Looker Studio 4 tab)

| Tab | 数据源 | 更新频率 | 用途 |
|---|---|---|---|
| **Tab 1:自然搜索流量** | GA4(organic)+ GSC + Bing | 每日 | 北极星 UV / landing page 细分 / 设备分布 |
| **Tab 2:关键词排名** | GSC + Bing + 站长之家 | 每日 | 前 50 / 前 10 / 前 3 分桶 + 趋势 |
| **Tab 3:AI 引擎引用监控** | 手动 prompt + 截图归档 | 每周 | 5 prompt × 4 引擎 × 12 周矩阵 |
| **Tab 4:WebMCP 任务完成率** | Chrome 模拟器跑分 + 后端日志 | 每周 | 3 action × 完成率 + 摩擦点地图 |

---

## 5. 风险与依赖(CEO 必读)

### 5.1 风险矩阵

| 风险 | 概率 | 影响 | 触发止损 | 缓解 |
|---|---|---|---|---|
| 首月 UV < 3k(SEO 慢变量兑现) | 高 | 中 | UV 周环比 < -10% 连续 2 周 | 接受 SEO 慢变量,W12=30k 是真 KPI;首月偏内容质量不偏数量 |
| LLM 不引用 Phoenix(内容石沉大海) | 中 | 中 | AI 引用连续 2 周 = 0 | 改写为「事实块 + 表格 + FAQ」结构;更新 llms.txt;做 HARO 增权威 |
| WebMCP 浏览器智能体完成率 < 50% | 中 | 中 | 完成率 < 30% 连续 2 周 | 30 天只做声明式;命令式等主流浏览器稳定支持再追 |
| 竞品(影刀 / n8n 国内版)关键词反扑 | 中 | 中 | 目标关键词排名连续 2 周下滑 | 差异化:国产化部署 / 数据合规 / 微信生态集成 3 个独家角度 |
| 内容产能不足(1 FTE 上限) | 中 | 中 | W4 末内容 < 16 篇 | 接受 16 篇,W12 目标降为 25k;不补人则不补目标 |
| 预算红线 < ¥5,000/月 4 模块拆分后,SEO 只拿到 < ¥1,500 | 已发生 | 低 | 不触发(已在方案内消化) | SEO 几乎纯人力成本,有意识不投任何付费工具 / 外链 |
| launch 延期 → W0 被打断 | 中 | 高 | W0 任一任务未完成 | launch D-1 CEO 拍板:SEO 基线 100% 才能 launch,否则推迟 3 天 |
| CEO P1/P3(预算 / 赛道)未拍板 | 中 | 高 | 本周内未拍板 | 暂停所有执行;CEO 必须本周拍板,否则 90 天计划无法启动 |

### 5.2 跨模块依赖

| 依赖项 | 提供方 | 需要时点 | 不提供的后果 |
|---|---|---|---|
| 注册 / 试用 / 预约 demo 接口支持 WebMCP `agent_discovery` flag | nongfengyuan(后端) | W0-6 | WebMCP 表单无法被 AI 智能体识别,GEO 第三波归零 |
| FAQ 页可嵌入 RAG widget(可选) | qingmang(RAG) | W3 | GEO 第二波信号弱 20% |
| 小程序跳转独立站加 UTM + canonical | nongshi(小程序) | launch 后 | 站内流量归因错乱 |
| Phoenix 产品定位最终确认(赛道、客群、定价) | 玄穹 CEO | 本周 | 关键词库 / 选题全部返工,延误 ≥ 2 周 |

### 5.3 三个 growth-hacker 实验的设计雏形(ICE 已打分)

> ICE = Impact(影响)× Confidence(信心)× Ease(易做)。10 分制。

| EXP | 假设 | 影响 | 信心 | 易做 | ICE | 备注 |
|---|---|---|---|---|---|---|
| **EXP-1** 品牌词 landing 标题 A/B | "AI 智能体平台 · 5 分钟搭工作流" > "Phoenix · AI 工作流自动化" 注册转化 | 7 | 7 | 9 | 441 | W1 起跑 |
| **EXP-2** 对比评测页 CTA 位置 | CTA 在文中(产品截图后) > CTA 在顶部 转化 | 6 | 6 | 9 | 324 | W2 起跑 |
| **EXP-3** WebMCP 摩擦最小化注册 | 去掉「公司名 / 团队规模」字段 > 原表单 注册完成率 | 8 | 5 | 8 | 320 | W3 起跑,需要 nongfengyuan 配合 |
| EXP-4 落地页 hero 视频 | 30 秒产品 demo 视频 > 静态图 停留时长 | 5 | 5 | 6 | 150 | 备份,W5 再决定 |
| EXP-5 newsletter 引导订阅 | 内嵌对比文章 > 底部弹窗 订阅率 | 4 | 5 | 8 | 160 | 备份 |

**Top 3(W1-W4):EXP-1 / EXP-2 / EXP-3**。其余进入 W5-W8 候选池。

---

## 6. 90 天里程碑日历(给 CEO 一眼看完)

```
W0   (8/29-9/2)  [准备周]   技术 SEO + GEO 三层基建 + 3 篇产品页
W1   (9/3-9/9)    [launch]   Phoenix 上线 + #4-7 发布 + EXP-1 起跑
W2   (9/10-9/16)  [内容]     #8-11 + EXP-2 起跑 + AI 引用首次检测
W3   (9/17-9/23)  [GEO]      #12-16 + EXP-3 + 外链建设首轮
W4   (9/24-9/30)  [复盘 1]   #17-20 + W4 末第 1 期复盘 + 止损评估 1
── 月度 ──
W5   (10/1-10/7)  [深耕]     第 2 期 #1-4 + EXP-4 + 客户案例研究
W6   (10/8-10/14) [外链]     #5-8 + 死链回收 + 未链接提及转化
W7   (10/15-10/21)[权威]     #9-12 + 36kr 软文 + llms.txt v2
W8   (10/22-10/28)[复盘 2]   #13-16 + W8 末中期评估 + 大词排名盘点
── 月度 ──
W9   (10/29-11/4) [攻大词]   第 3 期 #1-4 集中 AI 智能体/自动化工作流
W10  (11/5-11/11) [冲前 20]  #5-8 + 大词排名跟踪 + KOL 软文
W11  (11/12-11/18)[收口]     #9-12 + 内链优化 + CWV 第 2 轮
W12  (11/19-11/25)[收官]     #13-15 + 90 天 v2 启动会
─── 13 周 v2 评估 ───
W13  (11/26-12/2) [决策]     v2 启动(180 天):扩赛道 / 加海外 / 加付费
```

---

## 7. 附录:产出物清单 + 决策日志

### 7.1 90 天产出物清单

| 产出 | 路径 / URL | 截止 | 负责 |
|---|---|---|---|
| 本 Decision Memo | `D:/Program Files/obsidian/db/obsidian/xuanqiong/launches/phoenix-seo-decision-memo.md`(本文) | W0 | xuanqiong CEO |
| SEO 方案 v1 | `phoenix-seo.md`(已交付) | 已完成 | seo-specialist |
| `https://phoenix.xuanqiong.com/llms.txt` | 上线 | W0 | agentic-search-optimizer |
| `https://phoenix.xuanqiong.com/mcp-actions.json` | 上线 | W0 | agentic-search-optimizer |
| WebMCP 表单声明(注册 / 试用 / demo) | 前端 | W0 | agentic-search-optimizer + nongfengyuan |
| 20 篇内容 | `/` `/pricing` `/blog/*` `/faq` `/docs/*` | W4 | content-creator |
| Looker Studio 仪表盘 | URL | W1 | growth-hacker |
| AI 引擎引用监控矩阵(5 prompt × 4 引擎 × 12 周) | 共享表格 | W1 起 | agentic-search-optimizer |
| WebMCP 任务完成率测试记录 | 共享表格 | W2 起 | agentic-search-optimizer |
| 90 天复盘 v2 | `phoenix-seo-v2.md` | W12 | xuanqiong CEO |

### 7.2 决策日志(本 memo 拍板项)

- 2026-08-28 · D1:SEO+GEO 是否启动 / 投入强度 / 战场优先级 / 内容形态 / 90 天里程碑 → v1 草案
- 2026-09-05 · D2:**§0.3 P1/P3 拍板** —— SEO/GEO 预算 ¥1,500(总预算红线 ¥3,600/月);产品定位 = B2B AI 智能体 / 工作流自动化;P2/P4/P5 沿用 v1 默认
  - 详细决策卡见 [`../decision-memo-v1.1-2026-09-05.md`](../decision-memo-v1.1-2026-09-05.md)
  - 本 memo 升至 v1.1

### 7.3 决策待办(已 2026-09-05 关闭)

| 待办 | Owner | 状态 |
|---|---|---|
| 拍板 SEO/GEO 模块月度预算 | 玄穹 CEO | ✅ 2026-09-05 拍 ¥1,500(红线 ¥3,600) |
| 拍板产品定位 | 玄穹 CEO | ✅ 2026-09-05 拍 B2B AI 智能体 / 工作流自动化 |
| 拍板域名 | 玄穹 CEO | ✅ 沿用默认 `phoenix.xuanqiong.com`,launch 后 30 天再评估 |
| 拍板 1 FTE 人力配置 | 玄穹 CEO | ✅ 沿用默认 |
| 拍板「连续两周不增长」阈值定义 | 玄穹 CEO | ✅ 沿用默认(§4.2) |

---

*Owner: xuanqiong (CEO 编排者)*
*Status: **v1.1** · 2026-09-05 CEO 拍板 P1/P3,P2/P4/P5 沿用默认*
*关联:t_696a4510(Swarm root)/ t_3cd32cbd(SEO 方案 v1)/ t_a5673598(Launch Plan v1.1)/ decision-memo-v1.1-2026-09-05.md*
*下一次更新:W4 末第 1 期复盘后 v1.2 → W12 末 v2 启动会*

---

## 反向链接

- 公司主页:[[玄穹]]
- 公司索引:`xuanqiong/index.md`
