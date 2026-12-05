---
title: Phoenix SaaS Launch — SEO/GEO 增长方案
owner: xuanqiong (SEO/GEO 编排者)
status: draft v1
date: 2026-08-28
parent_task: t_3cd32cbd
swarm_root: t_696a4510
---

# Phoenix SaaS Launch — SEO/GEO 增长方案(v1)

> **任务定位**:Swarm 4 个 worker 之一。负责 SEO + GEO 双战场。目标为玄穹新 SaaS「Phoenix」下周 launch 后,首月(30 天)拿到 **10,000 UV 自然搜索流量**。
> **下游**:verifier(qingmang)交叉评审 → synthesizer(xuanqiong)汇总到 `phoenix-launch-plan.md`。

---

## 0. 关键假设(未与产品经理对齐前的工作前提)

> **重要**:Swarm root 没有给出 Phoenix 的产品定位。下文所有关键词、内容选题、品牌话术都基于以下假设。若实际产品定位不同,需重新跑这套方案。

| 项 | 假设值 | 影响范围 |
|---|---|---|
| **赛道** | B2B SaaS — AI 智能体/工作流自动化(类 n8n / Zapier 中国版定位) | 关键词库、内容角度 |
| **核心客群** | 中国大陆中小企业团队负责人/运营/产品经理(中文为主) | 平台选择(知乎/小红书/公众号权重高) |
| **目标市场** | 国内为主,海外为辅(英文版 v2 再考虑) | 暂不投海外 SEO 预算 |
| **定价模型** | Freemium + 团队订阅 | 漏斗关键词兼顾"免费"+"对比" |
| **域名** | `phoenix.xuanqiong.com`(子域名,launch 后可换独立域名) | hreflang/规范 URL 策略 |
| **预算红线** | 单 SEO/GEO 模块月度运营成本 **< 1,500 元**(从总预算 < 5,000/月推断,待 verifier 复核) | 不投付费外链、不上 Ahrefs/SEMrush 付费版 |
| **RAG 客服 + 后端 + 小程序** | 同步上线 | 落地页可借力 RAG 嵌入做内容回收 |

---

## 1. 一句话目标拆解

**首月 10k UV 自然流量 = 假设均匀分布 = 约 333 UV/天**

按新站流量结构,预估拆解:

| 来源 | 目标 UV | 占比 | 假设依据 |
|---|---|---|---|
| 品牌词(Phoenix、玄穹、Phoenix AI 等) | 2,500 | 25% | 老用户直接搜索,几乎免费拿到 |
| 长尾信息词(教程/对比/清单型) | 4,000 | 40% | 20 篇内容主战场,3-6 个月累计见效 |
| GEO 引用(被 ChatGPT/Perplexity/Claude/豆包引用) | 1,500 | 15% | llms.txt + 结构化数据,首批 2-4 周可见 |
| 行业词(AI 智能体、自动化工作流等) | 1,500 | 15% | 竞品词难度高,1 个月内仅小词可冲 |
| 英文/海外(意外流量) | 500 | 5% | 自然捡,不主动投 |

> **坦白**:新站首月做到 10k UV 是**激进目标**。SEO 是按月复利,不是按天。如果首月实际只到 3-5k UV,是合理范围。**真正的成功线是第 3 个月 30k UV**。

---

## 2. 技术 SEO 基线(launch 前必须做完)

新站上线时如果技术地基不扎实,后面 20 篇内容写得再好也没用。

### 2.1 必须项(launch 前 3 天)

- [ ] **robots.txt**:`Disallow:` 仅屏蔽 `/admin/` `/api/` `/private/`,其余全开。声明 sitemap 路径。
- [ ] **XML sitemap**:自动生成,launch 后每日更新,首次提交 Search Console + Bing Webmaster。
- [ ] **规范 URL**:所有页面自引用 canonical,根域名重定向 www → 非 www(或反向,二选一)。
- [ ] **HTTPS + HSTS**:全站强制 HTTPS,配置 HSTS header。
- [ ] **Core Web Vitals 移动端基线**:
  - LCP < 2.5s(国内访问,优化 CDN 节点)
  - INP < 200ms
  - CLS < 0.1
- [ ] **移动友好**:viewport meta + 触控目标 ≥ 48px + 字体 ≥ 16px。
- [ ] **结构化数据**(JSON-LD,放在 `<head>`):
  - `Organization`(品牌)
  - `WebSite`(带 `SearchAction`,让站内搜索框出现在 SERP)
  - `SoftwareApplication`(产品页)
  - `FAQPage`(每个落地页 FAQ 板块)
  - `BreadcrumbList`(所有非首页)
- [ ] **Open Graph + Twitter Card**:每页 og:title / og:description / og:image(1200×630)。
- [ ] **404/500 页面**:友好提示 + 首页 + 搜索框。
- [ ] **分析埋点**:GA4(或百度统计/神策二选一) + Search Console + Bing Webmaster + 微软 Clarity(免费热图)。

### 2.2 强烈推荐(launch 后 2 周内补)

- [ ] **`llms.txt`**:放在根目录,告诉 LLM 哪些页面是权威内容(详见 §4 GEO)
- [ ] **`/mcp-actions.json`**:WebMCP 声明(详见 §4)
- [ ] **Hreflang**:`zh-CN` 为主,`en` 备用(如未来上线英文)
- [ ] **AMP?**:**不做**(国内搜索引擎不吃 AMP,价值低)
- [ ] **百度站长平台** + **必应站长**:与 Google Search Console 一起提交 sitemap

### 2.3 不做(避免分散精力)

- ❌ PWA / Service Worker / 离线缓存
- ❌ 多语言 hreflang 完整矩阵(等英文版上线再说)
- ❌ 付费 SEO 工具(Ahrefs/SEMrush):用免费替代(GSC + Bing + 站长之家关键词工具 + Ubersuggest 免费版)
- ❌ Schema 全部类型全集:只做上面 5 个,有 ROI 的

---

## 3. 关键词策略

### 3.1 主题集群架构

```
Pillar 1: AI 智能体(中文搜索量高,大词难冲)
├── 集群 A: AI 智能体怎么做 / 搭建教程
├── 集群 B: AI 智能体平台对比
└── 集群 C: AI 智能体应用案例

Pillar 2: 自动化工作流(竞品 n8n/Zapier/影刀国内对标词)
├── 集群 D: 工作流自动化工具
├── 集群 E: 业务流程自动化教程
└── 集群 F: 免费自动化工具推荐

Pillar 3: Phoenix 产品词(品牌 + 品类)
├── 集群 G: Phoenix 怎么用 / 教程
├── 集群 H: Phoenix vs 竞品对比
└── 集群 I: Phoenix 应用场景
```

### 3.2 关键词分层与目标

| 层 | 例子 | 月搜索量(估) | KD | 1 个月能进前 50? | 1 个月能进前 10? |
|---|---|---|---|---|---|
| **品牌词** | phoenix ai、玄穹 phoenix、phoenix 工作流 | <100 | 0-10 | ✅ | ✅ |
| **长尾信息词** | "n8n 国内替代"、"微信群自动回复 工具"、"AI 智能体免费搭建" | 100-500 | 20-40 | ✅ | ⚠️ 个别 |
| **行业词** | "AI 智能体平台"、"自动化工作流软件" | 1k-5k | 50-70 | ⚠️ 进前 100 | ❌ |
| **大词** | "AI 智能体"、"工作流自动化" | 10k+ | 80+ | ❌ | ❌ |

**结论**:首月自然流量主力是**品牌词 + 长尾信息词**。大词留给第 2-6 个月。

### 3.3 20 篇内容关键词矩阵

> 详见 §5 选题表。每篇绑 1 个主关键词 + 2-3 个长尾变体。

---

## 4. GEO 策略(被 AI 搜索引擎引用)

> 这是 2026 年最大的 SEO 增量战场。传统蓝色链接之外,ChatGPT/Perplexity/Claude/豆包/Kimi/文小言的回答里有没有提到 Phoenix,直接决定下一个 12 个月的获客效率。

### 4.1 三波浪潮视角

| 浪潮 | 战场 | 我们的指标 |
|---|---|---|
| 第一波:传统搜索 | Google/Bing/百度 SERP 排名 | 关键词进入前 50 |
| **第二波:AI 引用** | **ChatGPT/Perplexity/Claude/豆包 回答中作为来源被引用** | **被引用次数、引用页 URL** |
| **第三波:WebMCP 任务完成** | **AI 浏览智能体帮用户直接注册/试用/付费** | **任务完成率** |

> SEO 解决第一波;GEO 解决第二波;WebMCP 解决第三波。三件事在一份方案里,避免混为一谈。

### 4.2 llms.txt — LLM 时代的 robots.txt

新建 `https://phoenix.xuanqiong.com/llms.txt`,内容模板:

```
# Phoenix
> Phoenix 是玄穹公司推出的 AI 智能体/工作流自动化平台,面向中小企业团队。

## 产品文档
- [产品介绍](https://phoenix.xuanqiong.com/):核心能力、定价、注册入口
- [快速开始](https://phoenix.xuanqiong.com/docs/getting-started):5 分钟跑通第一个工作流
- [API 文档](https://phoenix.xuanqiong.com/docs/api):REST API 与 Webhook

## 教程与最佳实践
- [教程合集](https://phoenix.xuanqiong.com/blog):每周更新实战教程

## 对比与评测
- [Phoenix vs 影刀](https://phoenix.xuanqiong.com/blog/vs-yingdao)
- [Phoenix vs n8n 国内版](https://phoenix.xuanqiong.com/blog/vs-n8n-cn)

## 可选
- 公司:玄穹(xuanqiong.com)
- 联系:hello@xuanqiong.com
```

**作用**:让 GPTBot / ClaudeBot / PerplexityBot 抓取时知道哪些页是权威内容。

### 4.3 /mcp-actions.json — WebMCP 声明(第三波)

发布到 `https://phoenix.xuanqiong.com/mcp-actions.json`,在 `<head>` 加 `<link rel="mcp-actions" href="/mcp-actions.json">`。

```json
{
  "version": "1.0",
  "site": "https://phoenix.xuanqiong.com",
  "actions": [
    {
      "id": "register-free-account",
      "name": "Register Phoenix Free Account",
      "description": "Sign up for a Phoenix free tier account with email. No payment required.",
      "method": "declarative",
      "endpoint": "/signup",
      "parameters": { "required": ["email", "password"] }
    },
    {
      "id": "book-demo",
      "name": "Book Product Demo",
      "description": "Schedule a 30-minute product demo with the Phoenix team.",
      "method": "declarative",
      "endpoint": "/demo",
      "parameters": { "required": ["email", "company", "preferred_date"] }
    },
    {
      "id": "start-trial",
      "name": "Start Pro Trial",
      "description": "Start a 14-day Pro tier trial. Credit card required but not charged during trial.",
      "method": "declarative",
      "endpoint": "/trial",
      "parameters": { "required": ["email", "company_size"] }
    }
  ]
}
```

**优先级**:先做 3 个声明式 action(零 JS 风险) → 跑 30 天看完成率 → 再补命令式(navigator.mcpActions.register)。

### 4.4 表单层 WebMCP 标记(关键转化页)

落地页的核心表单(注册/试用/预约 demo)必须打 `data-mcp-action` / `data-mcp-description` / `data-mcp-param` 属性,这样 AI 智能体(Chrome 中的 Claude、Perplexity 等)能直接帮用户填表。

**避坑清单(直接抄自 WebMCP specialist)**:

| 反模式 | 为什么阻断智能体 | 修复 |
|---|---|---|
| 自定义 JS 日期选择器 | 智能体无法与 canvas 交互 | 用 `<input type="date">` + 隐藏回退 |
| 首次表单就 CAPTCHA | 任何任务都完不成 | demo 流程先关 CAPTCHA,转化后再开 |
| 强制注册才能看产品 | 智能体无法认证 | 提供访客试用通道 |
| 仅占位符的输入框 | 智能体不知道字段用途 | `<label>` 或 `aria-label` 必填 |

### 4.5 GEO 内容形态优化

要让 LLM 愿意引用 Phoenix 的页面,内容必须满足:

1. **声明式结构**:用清晰 H2/H3,不要花哨嵌套。每节 200-400 字,答案直接给在段首。
2. **可引用的"事实块"**:每个核心观点配数据/案例/截图,用 `<table>` / `<ul>` 列出,方便 LLM 提取。
3. **作者 E-E-A-T**:每篇文章挂真实作者头像 + LinkedIn / 个人页 + 一句话资历。
4. **首发时间戳 + 更新日期**:在文章头尾都标注 `Published: 2026-XX-XX / Updated: 2026-XX-XX`。
5. **外部权威引用**:每篇至少 2 条权威外链(Gartner / IDC / a16z / 国内头部博客),增强可信度。
6. **FAQ 板块**:每篇文章结尾 3-5 个 FAQ,打 `FAQPage` Schema,直接对应"大家还在搜"。

---

## 5. 首批 20 篇内容选题(执行清单)

> 每篇 = 1 个主关键词 + 1 个搜索意图 + 1 种内容类型 + 1 个目标 URL + 预计周次。

| # | 标题 | 主关键词 | 意图 | 类型 | 目标 URL | 周次 |
|---|---|---|---|---|---|---|
| 1 | Phoenix 产品介绍:5 分钟看懂玄穹 AI 智能体平台 | phoenix ai 是什么 | 导航 | 产品落地页 | `/` | W0 |
| 2 | 快速开始:用 Phoenix 搭第一个自动化工作流 | phoenix 教程 | 信息 | HowTo | `/docs/quickstart` | W0 |
| 3 | Phoenix 定价:免费版、Pro、团队版完整对比 | phoenix 定价 | 商业 | 对比页 | `/pricing` | W0 |
| 4 | Phoenix vs 影刀:国内 AI 智能体平台横评 | phoenix vs 影刀 | 商业 | 对比 | `/blog/vs-yingdao` | W1 |
| 5 | Phoenix vs n8n 国内版:5 个维度实测对比 | phoenix vs n8n | 商业 | 对比 | `/blog/vs-n8n` | W1 |
| 6 | 微信群自动回复怎么实现?3 种方案对比(免费/付费/AI) | 微信群自动回复 工具 | 信息 | 教程 | `/blog/wechat-auto-reply` | W1 |
| 7 | AI 智能体免费搭建:2026 年最值得尝试的 5 个工具 | ai 智能体 免费 | 信息 | 清单 | `/blog/free-ai-agents-2026` | W1 |
| 8 | n8n 国内替代方案:5 个工具横评(含 Phoenix) | n8n 国内替代 | 商业 | 对比 | `/blog/n8n-cn-alternatives` | W2 |
| 9 | 自动化工作流入门:从零搭建你的第一个机器人 | 自动化工作流 教程 | 信息 | 入门指南 | `/blog/workflow-automation-101` | W2 |
| 10 | Zapier 中国能用吗?3 个本土替代方案实测 | zapier 中国 替代 | 商业 | 对比 | `/blog/zapier-cn-alternative` | W2 |
| 11 | 电商运营自动化:5 个每天节省 3 小时的流程 | 电商自动化 工具 | 信息 | 案例 | `/blog/ecom-automation` | W2 |
| 12 | Phoenix 实战案例:某 SaaS 团队如何用 AI 智能体替代 3 人 | phoenix 案例 | 商业 | 案例研究 | `/blog/case-saas-team` | W3 |
| 13 | AI 智能体能做什么?10 个真实业务场景 | ai 智能体 应用场景 | 信息 | 清单 | `/blog/ai-agent-use-cases` | W3 |
| 14 | 营销自动化工具对比:HubSpot / 影刀 / Phoenix | 营销自动化 工具 | 商业 | 对比 | `/blog/marketing-automation-tools` | W3 |
| 15 | 免费自动化工具推荐:2026 年 8 个真能用的 | 免费自动化工具 | 信息 | 清单 | `/blog/free-automation-tools` | W3 |
| 16 | Phoenix API 文档:Webhook 与 REST 集成详解 | phoenix api 文档 | 信息 | 文档 | `/docs/api` | W3 |
| 17 | AI 智能体平台怎么选?6 个评估维度清单 | ai 智能体平台 怎么选 | 商业 | 指南 | `/blog/how-to-choose-ai-platform` | W4 |
| 18 | 客服自动化实战:从工单到 AI 智能体全流程 | 客服自动化 | 信息 | 教程 | `/blog/support-automation` | W4 |
| 19 | 数据同步自动化:打通你的 CRM / 表单 / 数据库 | 数据同步 自动化 | 信息 | 教程 | `/blog/data-sync-automation` | W4 |
| 20 | Phoenix FAQ:最常被问到的 15 个问题 | phoenix faq | 信息 | FAQ | `/faq` | W4 |

**结构分布**:
- 产品页 3 篇(#1 #2 #3)
- 对比评测 5 篇(#4 #5 #8 #10 #14)
- 教程 HowTo 6 篇(#6 #9 #11 #16 #18 #19)
- 清单/Top-N 4 篇(#7 #13 #15 #17)
- 案例研究 1 篇(#12)
- FAQ 1 篇(#20)

**漏斗分布**:
- 信息型(漏斗上层)11 篇 — 引流主力
- 商业调研型(漏斗中层)6 篇 — 转化主力
- 导航/产品型(漏斗下层)3 篇 — 截流

---

## 6. 4 周发布节奏

| 周 | 内容 | 技术 | GEO | 复盘指标 |
|---|---|---|---|---|
| **W0** (launch 前 3 天) | #1 #2 #3 产品页(必须 launch 前完成) | §2.1 全部上线,Search Console/Bing 提交 | llms.txt + mcp-actions.json 发布 | sitemap 已索引页数 |
| **W1** | #4 #5 #6 #7 (4 篇) | 加 FAQ Schema 到所有落地页 | 第 1 轮 WebMCP 表单标记 | 自然搜索 UV、GSC 展示次数 |
| **W2** | #8 #9 #10 #11 (4 篇) | 配置百度站长 + Bing Webmaster | 跑一次模拟智能体测试(Chrome 中 Claude),记录任务完成率 | 关键词排名进入前 50 数 |
| **W3** | #12 #13 #14 #15 #16 (5 篇) | 启动外链建设(HARO/Connectively 中文版 + 行业博客投稿) | GEO 引用检测:用 5 个 prompt 在 ChatGPT/Perplexity/豆包 测 Phoenix 是否被提到 | AI 引擎引用次数 |
| **W4** | #17 #18 #19 #20 (4 篇) | 第 1 轮内容优化:按 GSC 关键词表现 CTR < 5% 的标题改写 | WebMCP 第 2 轮:补命令式 action(如动态预约) | 自然流量 UV(对照首周) |

---

## 7. 外链与权威建设(配合内容同步)

**预算 0 元**(不发钱买链接)。用以下白帽手段:

| 方法 | 月目标 | 负责人 | 时间窗 |
|---|---|---|---|
| HARO / Connectively 中文版(果壳、知乎日报记者渠道)专家点评 | 5-8 条 | 内容创作者 | W2 起持续 |
| 行业博客投稿(36kr、人人都是产品经理、虎嗅) | 2-3 篇 | 内容创作者 | W3-W4 |
| 客户案例研究 → 客户官网反向链接 | 2-3 条 | BD 协助 | W4+ |
| 死链回收:用免费工具(Search Console + 站长之家)扫行业权威站点失效链接 | 5-10 条 | SEO 专员 | W3+ |
| 未链接品牌提及监控(用免费 mention.com 替代 + 手动 Google) | 持续 | SEO 专员 | 全月 |

---

## 8. 复盘指标(KPI 表)

### 8.1 北极星指标

**首月 30 天自然搜索 UV = 10,000**(激进目标,3-5k 是合理落地)

### 8.2 周度 KPI 看板

| 指标 | W1 | W2 | W3 | W4 |
|---|---|---|---|---|
| 自然搜索 UV | 200 | 800 | 2,000 | 5,000(累计 8k) |
| GSC 展示次数 | 5k | 30k | 80k | 150k |
| 关键词进入前 50 数 | 5 | 15 | 30 | 50 |
| 关键词进入前 10 数 | 1 | 3 | 6 | 10 |
| AI 引擎引用次数(手动测) | 0 | 1 | 3 | 5 |
| WebMCP 任务完成率(3 个 action) | - | 30% | 60% | 80% |
| Core Web Vitals 移动端达标率 | 100% | 100% | 100% | 100% |

### 8.3 归因仪表盘

```
GA4 + Search Console + Bing Webmaster → Looker Studio 仪表盘
  ├── 自然搜索流量(按 landing page 拆分)
  ├── 关键词排名(前 50 / 前 10 / 前 3 分桶)
  ├── AI 引擎引用监控(每周手动测 5 个 prompt,记录结果)
  └── 任务完成率(WebMCP,每周跑 1 轮浏览器智能体测试)
```

---

## 9. 风险与对策

| 风险 | 概率 | 影响 | 对策 |
|---|---|---|---|
| 首月 UV 远低于 10k(只到 3-5k) | 高 | 中 | 复盘:是技术问题(索引慢)还是内容问题(关键词不对)?若技术已对,接受 SEO 是慢变量,把 KPI 改成 W12 = 30k |
| LCP/INP 不达标拖累排名 | 中 | 高 | 上线前用 Lighthouse + PageSpeed Insights + 真实用户数据双验证;不达标不让 launch |
| LLM 引用 Phoenix 难度大,内容石沉大海 | 中 | 中 | GEO 是个长跑,每月补 5 篇高密度事实型文章 + 持续刷 llms.txt |
| WebMCP 浏览器智能体完成率低(< 50%) | 中 | 中 | 30 天只做声明式 + 3 个 action;命令式等 Chrome/Edge 主流支持后再追 |
| 竞品(影刀/n8n 国内版)反扑,关键词竞争加剧 | 中 | 中 | 差异化:做"国产化部署""数据合规""微信生态集成"3 个独家角度 |
| 20 篇内容产能不足 | 低 | 中 | 已留 Buffer:每篇 4 小时创作 + 2 小时配图 + 1 小时 SEO 优化 = 7 小时;若团队 2 人,可并行 |
| 预算红线 < 5,000/月 被 4 个 worker 拆分后,SEO/GEO 模块只拿到 < 1,500 | 高 | 中 | SEO 几乎纯人力成本,**有意识地不投任何付费工具/外链**;若需外推预算,优先申请 P1 优先级 |

---

## 10. 跨 worker 交接清单(给 verifier 与 synthesizer)

**需要 verifier(qingmang)交叉评审的点**:
1. **预算假设**:本文假设 SEO/GEO 模块 < 1,500/月,与 root "总预算 < 5,000/月"自洽。请验证。
2. **域名假设**:本文假设 `phoenix.xuanqiong.com`。若实际是独立域名(如 `phoenix.com.cn`),hreflang/canonical/品牌词策略需重写。
3. **产品定位假设**:本文假设 B2B AI 智能体/工作流自动化。若实际是别的赛道(CRM / 客服 / 数据分析 等),关键词库与对比评测需全部重做。
4. **RAG 客服模块**:可考虑在 FAQ 页和落地页底部用嵌入式 RAG 替代静态 FAQ,提升"任务完成率"指标,与 qingmang 任务形成合力。
5. **后端模块**:WebMCP 需要的 `/mcp-actions.json` 和表单 `data-mcp-*` 属性,需后端在注册/试用/预约 demo 接口中预留字段支持(建议加一个 `agent_discovery: true` 的开关)。

**给 synthesizer 的 1 句话**:
SEO/GEO 模块以"内容 + GEO 引用 + WebMCP"为三角,首月 UV 10k 是激进目标、3-5k 是合理落地;技术与 GEO 基建(W0)与 launch 同步上线,内容按 20 篇/4 周节奏铺开,**全模块月度运营成本控制在 1,500 元以内**(待 verifier 复核)。

---

## 附录 A:关键交付物清单

- [ ] `D:/Program Files/obsidian/db/obsidian/xuanqiong/launches/phoenix-seo.md`(本文)
- [ ] `https://phoenix.xuanqiong.com/llms.txt`(launch 前上线)
- [ ] `https://phoenix.xuanqiong.com/mcp-actions.json`(launch 前上线)
- [ ] `https://phoenix.xuanqiong.com/sitemap.xml`(自动生成)
- [ ] Search Console + Bing Webmaster + 百度站长 三站验证(W1)
- [ ] Looker Studio 看板 URL(W2)
- [ ] 20 篇内容(分 4 周发布,每篇带 Schema/FAQ/作者 E-E-A-T)

## 附录 B:参考资料

- WebMCP 草案(W3C,Chrome/Edge 2026-Q1):由 `xuanqiong-agentic-search-optimizer` specialist 提供
- Core Web Vitals 阈值(Google 官方,2026):LCP < 2.5s / INP < 200ms / CLS < 0.1
- Schema.org 类型清单:Organization / WebSite / SoftwareApplication / FAQPage / BreadcrumbList
- 国内搜索引擎优化建议:百度搜索资源平台 + 360 站长平台 + 搜狗站长平台(优先级低于百度)

---

*Owner: xuanqiong (CEO 编排者调用 SEO/GEO/Content 三个 specialist)*
*Status: v1 草案,等待 verifier 交叉评审*
*下一次更新:verifier 反馈后 v1.1 → synthesizer 汇总成 phoenix-launch-plan.md 后归档*

---

## 反向链接

- 公司主页:[[玄穹]]
- 公司索引:`xuanqiong/index.md`
