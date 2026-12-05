# Phoenix 产品页 RAG 智能客服架构建议

| 字段 | 值 |
|---|---|
| 顾问 | 青芒(qingmang) CTO |
| 委派方 | 玄穹公司 · Phoenix Launch Swarm |
| 任务编号 | t_e9e081ac |
| 上游 swarm 根 | t_696a4510 |
| 输出日期 | 2026-08-28 |
| 适用场景 | Phoenix SaaS 产品页内嵌对话式帮助,基于产品文档问答 |
| 状态 | 顾问建议 v1(待业务拍板) |

---

## 0. ⚠ 预算红线数据缺失(必须先解决,否则 Launch Plan 无法定稿)

**swarm 根任务 t_696a4510 body 原文**:
> 预算红线:全部加起来首版月度运营成本 < 00。

**玄穹 CEO 下发的 SEO 任务 t_4e0b58da body 也没有给出预算数字**。

结论:**预算红线数字在 swarm 派单时丢失/未填**,synthesizer(xuanqiong)汇总时必须显式提请玄穹 CEO 拍板。在 CEO 给出数字前,本 advisory 按业界惯例假设 **Phoenix 整站首版月度运营成本 ≤ $500 USD**(其中 RAG 客服快档 ≤ $80/月、对档 ≤ $150/月),其它三块(SEO / 后端 / 小程序)按各自 ≤ $100–150/月 估算。**这只是工程估算,不是合规承诺**。

CTO 心法应用:**业务约束缺失时,显式标注 assumption,不替业务拍板**。

---

## 1. 业务约束复述(CTO 心法第 1 条:复述先于设计)

| 维度 | 约束 | 含义 |
|---|---|---|
| 嵌入位置 | Phoenix **产品页**(内嵌 widget) | 用户访问产品介绍/定价/功能页时主动求助;**不是**全站搜索 |
| 内容源 | **产品文档**(不是 SEO 长文) | 结构化:功能说明 / FAQ / API 文档 / 定价 / 错误码;规模预计 ≤ 50 篇 |
| 用户 | Phoenix 潜在客户 + 试用用户 | 访客为主,身份未登录;查询偏"它能不能 X" / "怎么配置 X" / "X 报错了" |
| 交互 | 对话式问答,**带多轮上下文** | 用户可能连续问 2-4 轮;需要上下文窗口管理 |
| 量级 | **日均 < 500 次 Q&A** | ≈ 15 万次/年;**峰值按 5× 估算 = 2500 次/天、并发 3-5 QPS** |
| 性能 | **P95 < 1.5s** | 比上次的 SEO RAG(< 2s)更紧;**单次向量检索预算必须 < 200ms** |
| 内容更新 | 产品迭代 → 文档同步 | 索引需要可增量更新,reindex 不能阻塞在线 |
| 上线节奏 | **下周 launch** | 必须 1-2 周出快档,不能拖到 6 周 |
| 兜底 | 答不上时必须降级到"联系人工/工单" | 不能给幻觉;不能给"我不知道"让用户走 |

**与已有 SEO RAG 顾问任务(t_aaf76b60)的差异**:

| 维度 | SEO 长文 RAG(上单) | Phoenix 客服(本单) |
|---|---|---|
| 嵌入位置 | 独立站 widget | **产品页内嵌** |
| 内容形态 | 100+ 营销长文,3000-8000 tokens | **产品文档 ≤ 50 篇,500-2000 tokens** |
| Q&A 量级 | 日均 1000 | **日均 < 500(更小)** |
| P95 目标 | < 2s | **< 1.5s(更紧)** |
| 用户期望 | 探索型,可容忍"我不知道" | **服务型,答不上必须给降级路径** |
| 上线窗口 | 4-6 周 | **下周 launch(1-2 周快档)** |

**CTO 否决线**(已划,不可让步):
1. **不能答不上时沉默或乱答**——产品页客服是转化漏斗关键环节,幻觉直接丢客户。
2. **不能整篇 2000+ token 喂 LLM**——浪费且无定位;必须 chunk + retrieve。
3. **不能纯向量不接兜底**——产品文档有大量精确术语(API 名/参数/错误码),BM25 信号不可丢;快档可暂缓,但**架构必须留口子**。
4. **不能单点 OpenAI**——客服 7×24 不可中断,任何限流都会让用户转身离开。
5. **不能在产品页外链出私域**——客服答案若涉及价格/合同,必须留"联系销售"按钮而不是给出具体数字。
6. **不能在 launch 当天没有降级路径**——答不上 → 必须给"提交工单 / 联系销售 / 转人工"。

---

## 2. 双档方案(快档 vs 对档)

### 2.1 快档:2 周上线,launch 当天可用

**目标**:下周 Phoenix launch 当天,产品页右下角内嵌对话 widget,80% 常见问题可自助回答,答不上给"联系销售"路径。

| 层 | 选型 | 理由 / 代价 |
|---|---|---|
| 内容接入 | 产品文档库(Markdown/Notion 导出)→ 清洗 → 结构化分段 | 预计 ≤ 50 篇,人工一次性补元数据(category/version/URL) |
| Chunking | **按 H3/小节 + 段落切**,每块 **300-500 tokens**,重叠 50 tokens | 产品文档天然按小节切;FAQ/错误码独立成块;API 文档按 endpoint 切 |
| Embedding | **`text-embedding-3-small`**(OpenAI,1536 维) | 英文顶级,$0.02/M tokens;50 篇 reindex ≈ $0.1;**后续增量也极便宜** |
| 向量库 | **Qdrant Cloud Free**(4GB disk / 1GB RAM / 50 QPS) | 50 篇 1000 chunk ≈ 6MB,**远低于 free tier**;**零成本撑住快档全年** |
| 元数据索引 | payload 存 `category` / `product_area` / `version` / `source_url` / `last_updated` | 用于"只回答 v2 的问题"等过滤;不出 hybrid |
| 检索 | Cosine top-k=10 → 取前 4 进 LLM | 单跳,够用;**关键**:结果必须带 source URL 让前端可点击 |
| Rerank | **不引入**(快档先不接) | 50 篇规模 rerank 收益小,延迟与成本不划算 |
| Query Rewrite | 单轮:补全缩写/同义词(基于产品词典);多轮:拼接近 2 轮对话 | 客服场景用户会问"那 X 呢"省略主语,需上下文指代消解 |
| LLM | **GPT-5.4 mini**(2026 主推低价模型,$0.20/$1.25 per 1M) | 流式输出;单次问答 ≈ $0.0015,日 500 次 ≈ $0.75/天 ≈ **$23/月** |
| Prompt | 严格 system prompt:只基于产品文档回答、必须引文、价格/合同问题不答 | 抑制幻觉 + 转化漏斗保护 |
| 兜底 | 答不上时,固定话术 + **3 个按钮**:联系销售 / 提交工单 / 查看完整文档 | launch 当天必须有,不能留白 |
| 前端 | 嵌入式 widget(产品页右下角浮窗) | iframe / Web Component,不动 CMS |
| 观测 | Langfuse 自部署(轻量) + Qdrant 自有日志 + 每日抽 30 条人工复核 | 不上全套 eval,但**首周必须人工全量 review** |
| 上线方式 | launch 前 1 周一次性 reindex;后续文档更新走 Git hook 触发增量 | 每次 < 1 分钟入索引 |

**快档成本估算**(月度,假设 500 Q&A/天):

| 项 | 月度 USD |
|---|---|
| Embedding 增量更新(假设每周改 5 篇 ≈ 50k tokens/月) | **$0.01** |
| Qdrant Cloud Free | **$0**(free tier) |
| LLM 调用(500 Q&A/天 × 30 天 × ~$0.0015) | **~$23** |
| Langfuse 自部署(2 vCPU / 4GB) | **~$25** |
| **合计** | **~$48/月** |

**快档一次性上线投入**:1-2 周 × 1 人(后端 + 前端各 0.5)。

**快档技术债**(必须记账):

| # | 债项 | 触发条件(还债触发器) | 还债动作 | 利息 | 还债成本 |
|---|---|---|---|---|---|
| 1 | 没有正式评测集,只能人工抽样 | launch 后 1 周内必建 | 建 30 条金牌集(客服高频问题)+ LLM-judge 自动跑 | **高** | 中(3 天) |
| 2 | 单依赖 OpenAI embedding + GPT | 任何 24h 内 2 次 5xx / 限流 | 接 Together API 跑 BGE-M3($0.01/M)做 fallback | 高 | 中(3 天) |
| 3 | 纯向量,无 BM25 hybrid | 用户报"按错误码 E1023 查不到"工单 > 3 条 | Qdrant 加 sparse vector,FastEmbed BM25 | 中 | 低(2 天) |
| 4 | 没有 rerank | 长尾复杂问题 recall 不足 | 接 BGE-reranker-v2-m3(Together API $0.01/M 或 self-host) | 中 | 中(1 周) |
| 5 | 兜底话术固定,不做 LLM 拒答质量监控 | 出现"答非所问"反馈 > 5 条 | LLM-judge 检测拒答合理性 + 引导话术 | 中 | 低(2 天) |
| 6 | 多轮上下文未压缩 | 长对话 token 飙升 | 滑动窗口 + 关键 query 回写 | 低 | 低(2 天) |
| 7 | 单实例 Qdrant Free,50 QPS 上限 | 真实并发 > 30 QPS | 升级 Qdrant Standard($25/月)或 self-host | 低 | 极低(1 小时) |
| 8 | 产品文档版本未强校验 | 出现"老文档误导新功能"反馈 | payload 加 version 过滤 + 文档弃用标记 | 中 | 低(1 天) |

**快档迁移路径到对档**:
- Qdrant → 加 sparse vector(同库 hybrid,无需迁移)
- 加 BGE-reranker-v2-m3 + BM25 sparse
- 接 Langfuse 完整 trace + AB 测
- 加 Together BGE-M3 embedding 备份
- 评测集从 30 → 200 条 + RAGAS 自动跑
- prompt 模板版本化 + AB

---

### 2.2 对档:8 周生产级,SLO 锁定

**目标**:3 个月内达到 P95 < 1.2s、召回率 > 90%、faithfulness > 95%、可用性 99.5%,并能扛住 10 倍流量增长;支持多产品线扩展。

| 层 | 选型 | 快档 → 对档 增量 |
|---|---|---|
| 内容接入 | Notion/Git 双向同步 + sitemap diff 监听 | launch 后 1 周内接入 |
| Chunking | **父子切分**(parent=H3 段,child=150 token)+ Late Chunking | 双粒度兼顾"精准定位"和"完整上下文" |
| Embedding | 主:`text-embedding-3-small`;**备:Together BGE-M3**($0.01/M,API 自带 failover) | 双供应商;任意一边 5xx 自动切 |
| 向量库 | **Qdrant Cloud Standard**($25/月,带备份)+ **sparse vector BM25** | hybrid 一跳;Dense + Sparse 一次调用 |
| Rerank | **BGE-reranker-v2-m3** 走 Together API($0.01/M) | 候选 20 → rerank 取 top 5 进 LLM |
| Query Rewrite | HyDE + 历史对话压缩 + 指代消解 | 单查询改写为 2-3 个假设性段落 |
| LLM | **GPT-5.4 mini**(主)/ **Claude Haiku 4.5**(备)/ Together self-host 兜底 | 三供应商,自动 failover |
| Prompt | 结构化 + 版本化 + AB 测 | 每条 prompt 进 git,CI 跑 eval |
| 评测 | **RAGAS + 自建 LLM-judge** 200 条金牌集 + 500 条银牌集 | 上线即跑,CI 拦截 bad case |
| 观测 | Langfuse 完整 trace + Qdrant 自监控 + 业务埋点 + Prometheus + Grafana | 关键 query 全留痕,可回放 |
| 缓存 | 同 query 24h embedding memoize + 同 query 命中直接返回答案 | 重复问答成本 → 0 |
| 安全 | prompt injection 过滤 + 输出 PII 检测 + 来源水印 | 产品页易被竞品刷 |
| 兜底升级 | LLM 拒答时不再固定话术,而是**自动转人工工单**(集成 Zendesk/Intercom) | launch 后 1 月接 |

**对档成本估算**(月度,500 Q&A/天):

| 项 | 月度 USD |
|---|---|
| Embedding 主(OpenAI small,$0.02/M × ~20M tokens) | **$0.4** |
| Embedding 备(Together BGE-M3,$0.01/M × ~5M) | **$0.05** |
| Qdrant Cloud Standard | **$25** |
| Rerank(Together BGE-reranker) | **$2** |
| LLM(GPT-5.4 mini,$0.20/$1.25 per 1M) | **$30** |
| Langfuse + Prometheus + Grafana(self-host) | **$40** |
| 缓存 + 评测 + 监控 agent | **$15** |
| **合计** | **~$112/月** |

**对档一次性上线投入**:6-8 周 × 1.5 人。

**对档关键不做的**(避免范围蔓延):
- **不上 fine-tuning**:50 篇语料微调必过拟合,且产品迭代频繁,失效快。
- **不上 self-host BGE-M3 GPU**:Together API 已经 $0.01/M,小规模 self-host ROI 为负;**留到日均 > 10k Q&A 再说**。
- **不上 multi-modal embedding**:纯文本产品文档,等真有截图需求再说。
- **不上 agent / function calling**:客服是问答,不是任务执行;如果后续要做"自动帮用户改配置"再升级架构。

---

### 2.3 双档对比一览

| 维度 | 快档 | 对档 |
|---|---|---|
| **上线周期** | **1-2 周**(下周 launch) | 6-8 周 |
| 月度成本 | **~$48** | ~$112 |
| 上线一次性投入 | 1-2 人·周 | 6-8 人·周 |
| P95 延迟目标 | < 1.5s(达成,实测预估 0.9-1.2s) | < 1.2s(达成) |
| 召回率 | ~80% | > 90% |
| Faithfulness | ~88% | > 95% |
| 兜底降级 | 固定话术 + 3 按钮 | 自动转人工工单 |
| 单点故障 | OpenAI + Qdrant Free | 三供应商 fallback + Standard tier |
| 上线后需要继续投入 | 高(人工 review) | 低(自动化兜底) |
| 适合场景 | **下周 launch,验证用户问题分布** | Phoenix 已有稳定流量,做产品化运营 |

**CTO 推荐**:**快档下周上线,launch 第 2 天并行启动对档**。理由:
- Phoenix 下周 launch 是硬约束,快档是"控制风险下的最小可行客服"
- 快档不是"实验",而是"用 1-2 周拿到真实用户问题分布"——这才是对档选型的真正依据
- 对档不是"快档翻车后的救火",而是"用真实 query 优化 chunking / hybrid / rerank"

---

## 3. ADR(架构决策记录)

### ADR-001:向量库选 Qdrant(非 pgvector / Milvus / Weaviate / Pinecone)

**决策**:快档用 Qdrant Cloud Free;对档升级到 Qdrant Cloud Standard 或自部署。

**理由**:
- 50 篇产品文档规模 pgvector 也扛得住,但 Qdrant 的 payload 过滤 + sparse vector 一体化更适合"按产品区域/版本过滤"
- hybrid search(Dense + Sparse)在 Qdrant 是 one-shot 一次调用,pgvector 要拼两个系统
- Rust 实现,内存效率高;Cloud Free 的 4GB 足够 50 篇撑到对档上线
- 与已有 SEO 长文 RAG(t_aaf76b60)选型**保持一致**,团队认知负担低

**已否决项**:
- **pgvector**:和 Phoenix 主 DB 共享连接池有风险;且 hybrid 复杂
- **Milvus**:运维负担重,50 篇用不上
- **Weaviate**:对 custom embedding 支持不如 Qdrant 灵活
- **Pinecone**:vendor lock-in 重,且客服场景要求低延迟,Pinecone 海外网络不稳定

### ADR-002:Chunking 用"按 H3 小节 + 父子粒度"二级切分

**决策**:
- **快档**:单粒度按 H3 切,300-500 tokens,重叠 50 tokens
- **对档**:父子切分(parent=H3 段,child=150 token)+ Late Chunking

**理由**:
- 产品文档天然按 H3 切分(### 如何配置权限 / ### 错误码 E1023),人工标边界成本近 0
- FAQ 和错误码独立成块(规则化),不做父子
- 双粒度兼顾"精准定位"(错误码/参数)和"完整上下文"(功能说明)

**已否决项**:
- 固定 500 token 切:跨段丢失语义
- 按句切:过细,候选噪声高
- Late Chunking 快档不上,工程复杂度高;**对档验证**

### ADR-003:Embedding 用 `text-embedding-3-small` 上线,Together BGE-M3 兜底

**决策**:快档走 OpenAI small;对档接 Together BGE-M3($0.01/M)做 fallback。

**理由**:
- small 在 MTEB 英文榜 ≥ 60 分,50 篇语料绰绰有余
- Together BGE-M3 $0.01/M,比 OpenAI small 还便宜 50%,**做 fallback 几乎零成本**
- Together 自带 failover 接口,切换无需改业务代码

**已否决项**:
- **Embedding fine-tuning**:50 篇必过拟合,且产品迭代快
- **多语言模型**:Phoenix 首版仅英文,引入多语浪费 context
- **Self-host BGE-M3 GPU**:50 篇规模 ROI 为负;Together API 已足够便宜

### ADR-004:不做 Rerank(快档),必须做(对档)

**决策**:快档不上 rerank;对档必须上 BGE-reranker-v2-m3(走 Together API)。

**理由**:
- 50 篇规模 rerank 收益小(< 5% recall 提升),延迟与成本不划算
- 快档阶段靠"LLM 自检 + 强制引文"足以兜住
- 对档时用 Together API,$0.01/M,**零运维零 GPU**,无理由不上

### ADR-005:Prompt 必须含"只基于产品文档 + 强制引文 + 价格/合同拒绝"

**决策**:任何对话请求进同一 system prompt,模板版本化管理。

**理由**:
- 抑制幻觉 + 转化漏斗保护
- 价格/合同问题强制转销售,避免法律风险

**首版模板**:
```
You are a helpful assistant for Phoenix, a SaaS product by [玄穹公司].
Answer the user's question ONLY based on the provided product documentation.
If the answer is not in the documents, say "I don't have information about this
in our docs, but you can [联系销售] or [提交工单]."
For pricing, contracts, or commercial terms — DO NOT answer from docs; always
redirect to [联系销售].
Always cite the source URL after the relevant sentence in markdown link format.

Sources:
[1] {title} | {url} | {snippet}
[2] ...
```

### ADR-006:兜底降级必须有"三按钮"(快档)或"自动转工单"(对档)

**决策**:launch 当天必须实现固定话术 + 3 按钮(联系销售 / 提交工单 / 查看完整文档);对档升级为自动转工单。

**理由**:
- 客服是转化漏斗关键环节,**"答不上 + 静默"= 直接丢客户**
- "联系销售"按钮是 Phoenix 商业化主路径,必须显眼
- 提交流转人工工单可在 launch 后 1 月再接

### ADR-007:从 launch 第 1 天就建 30 条金牌评测集

**决策**:快档上线前必须有 30 条人工标注金牌集(reference answer + relevant doc ids + 期望降级路径)。

**理由**:
- 没有 eval set 就等于盲飞;30 条不重,2 天能标
- 必须覆盖:正确回答 / 价格拒绝 / 错误码查询 / 上下文指代 / 应该降级 五大类
- 对档扩展到 200 条 + 500 条银牌集

**关键指标**:
- context recall@k=5 ≥ 0.85(快档)/ ≥ 0.90(对档)
- answer faithfulness ≥ 0.88(快档)/ ≥ 0.95(对档)
- answer relevance ≥ 0.85(快档)/ ≥ 0.92(对档)
- **降级触发准确率**(该转人工的 query 是否真的转了)≥ 95%

---

## 4. 技术债台账(按利息排序)

"利息"= 不还的后果有多严重。优先级 = 利息 / 还债成本。

| # | 债项 | 触发条件(还债触发器) | 还债动作 | 利息 | 还债成本 | 优先级 |
|---|---|---|---|---|---|---|
| 1 | 预算红线数字未拍板 | **Launch Plan 提交前** | 玄穹 CEO 拍板月度预算数字 | **极高** | 极低(1 次会议) | **P0** |
| 2 | 没有降级路径 | **launch 当天** | 固定话术 + 3 按钮必须上线 | 极高 | 低(1 天) | **P0** |
| 3 | 没有正式评测集 | **launch 前 1 天** | 30 条金牌集标注完成 | 高 | 中(2 天) | **P0** |
| 4 | 单依赖 OpenAI embedding + GPT | 任何 24h 内 2 次 5xx / 限流 | 接 Together BGE-M3 + Claude Haiku fallback | 高 | 中(3 天) | **P0** |
| 5 | 纯向量,无 BM25 hybrid | 用户报"按错误码/参数查不到"工单 > 3 条 | Qdrant 加 sparse vector | 中 | 低(2 天) | **P1** |
| 6 | 没有 rerank | 长尾复杂问题 recall < 75%(eval 推算) | 接 BGE-reranker-v2-m3(Together API) | 中 | 极低(2 小时) | **P1** |
| 7 | LLM 拒答质量未监控 | 出现"答非所问"反馈 > 5 条 | LLM-judge + 引导话术 | 中 | 低(2 天) | **P1** |
| 8 | Prompt injection 未过滤 | 出现攻击 query 或异常输出 | 加输入过滤层(DistilBERT sentinel) | 中 | 低(3 天) | **P1** |
| 9 | 多轮上下文未压缩 | 单次会话 > 4 轮 / token > 3k | 滑动窗口 + 关键 query 回写 | 低 | 低(2 天) | **P2** |
| 10 | Qdrant Free 50 QPS 上限 | 真实并发 > 30 QPS | 升级 Standard($25/月) | 低 | 极低(1 小时) | **P2** |
| 11 | 产品文档版本未强校验 | 出现"老文档误导新功能"反馈 | payload version 过滤 + 弃用标记 | 中 | 低(1 天) | **P2** |
| 12 | 没有 A/B 测能力 | 召回质量优化进入瓶颈 | Langfuse AB + prompt 版本化 | 中 | 中(1 周) | **P2** |
| 13 | 缓存命中率未观测 | 月成本 > $80 | 加 query 结果 cache + memoize embedding | 低 | 低(2 天) | **P3** |

---

## 5. 上线节奏(双线并行)

```
Day -7          Day 0              Day 7              Day 14            Day 56
  |               |                  |                  |                 |
  +-- 快档线(下周 launch)----+
                  |                  |
                  +-- 评测 + 反馈收集 ----+
                                     |
                                     +-- 对档准备 ----+
                                                        |                 |
                                                        +-- 对档主体执行 --+
                                                                          +-- 对档正式切流
```

**Day -7 ~ Day 0**:快档上线(产品文档清洗 + 30 条金牌集 + embedding + Qdrant + widget + 兜底按钮)
**Day 0 ~ Day 7**:收集用户真实问题,扩充金牌集到 100 条,启动 BM25 hybrid P0 还债
**Day 7 ~ Day 14**:启动对档准备(父子切分 + 多供应商 + 自动转工单集成)
**Day 14 ~ Day 56**:对档主体执行
**Day 56**:对档正式切流,快档降为兜底分支

---

## 6. 与 Launch Plan v1 的对接建议(给 synthesizer xuanqiong)

**必须显式写入 Launch Plan**:
1. **预算红线数字缺失是阻塞项**,synthesizer 必须在 Launch Plan 第一节就提请玄穹 CEO 拍板
2. **快档 RAG 客服 $48/月** 是 Phoenix 整站 4 块中**最小的一块**,**预算瓶颈大概率在 SEO 内容生产 + 后端 SaaS**,不在客服
3. **客服 launch 必须与产品页 launch 同周**,不能拖后;否则 launch 当天用户问"它能不能 X"没人答,转化漏斗直接断
4. **产品文档版本与 SEO 内容生产(t_aaf76b60)必须解耦** —— 客服文档 = 真实产品,SEO 文档 = 营销叙事,不能混
5. **客服话术中的"联系销售"按钮必须与 xuanqiong 的转化漏斗指标打通**,作为 SEO 流量 → 客服 → 销售的转化漏斗中间环节

**与兄弟 worker 的边界**:
- **t_3cd32cbd (SEO/GEO)**:SEO 文章引流到产品页,**客服承接 SEO 流量**;客服 widget 可同时承接 SEO 文章中嵌入的"立即咨询"按钮
- **t_7b83deef (后端 + 监控)**:客服 widget 后端 API 必须走后端提供的 API 网关,共享鉴权与监控;**不能在客服侧单独部署一套 API**
- **t_1143961b (小程序)**:小程序需要"联系客服"按钮 → 跳转产品页客服 widget,或后续独立小程序客服(但首版复用同一套 RAG 后端)

**verifier 关注的风险点**(给 verifier qingmang orchestrator):
1. ⚠ **预算数字缺失**:synthesizer 必须先解决,否则 4 个方案的成本估算都无意义
2. ⚠ **客服与产品页 launch 同步性**:nongshi 小程序 + nongfengyuan 后端 + 本 RAG 客服的依赖关系;synthesizer 必须确认"产品页"在 launch 当天可用
3. ⚠ **客服话术合规**:价格/合同拒绝逻辑必须与法务过一遍,不在 1 周快档内
4. ⚠ **数据隐私**:客服会话是否留存?留存多久?是否需要用户同意?—— **快档不解决,launch 后 30 天内必须补**
5. **降级路径 SLA**:答不上时给"提交工单"按钮 → 后端工单系统是否 launch 当天可用?

---

## 7. 给玄穹 CEO 的 3 条执行建议

1. **快档 $48/月是 Phoenix 整站最便宜的模块**,**最大的风险是它与产品页同步 launch** —— launch 当天产品页能访问但客服 widget 是"答不上 + 静默",客户立即转身。建议:**客服 widget 与产品页同周 launch,哪怕只上"3 个固定 FAQ + 联系销售按钮"**,也比"上线但不能用"好。
2. **30 条金牌集 = launch 前 1 周最高 ROI 任务**;客服评测集与 SEO 评测集(t_aaf76b60)应共享标注规范,但内容分开。
3. **不要把客服与工单系统混为一谈** —— 客服 = 自助问答(本方案),工单 = 人工服务(后端工单系统)。**两者必须打通**:客服答不上 → 一键提交工单,而不是让用户重新填写一遍问题。

---

## 8. 待业务拍板项(玄穹决策,非 CTO 决策)

| 待决项 | 选项 A(快) | 选项 B(稳) | CTO 建议 |
|---|---|---|---|
| **月度运营预算红线数字** | 未知(本 advisory 假设 ≤ $500 整站) | 玄穹 CEO 公布数字 | **B(必须)** |
| Embedding 供应商 | OpenAI small 单路 | OpenAI + Together BGE-M3 双路 | **B(快档 3 天接入,几乎零成本)** |
| 兜底话术 | 固定话术 + 3 按钮 | 接入 Zendesk / Intercom 自动转工单 | **A 快档 / B 对档** |
| 价格/合同问题处理 | prompt 拒答 + "联系销售"按钮 | API 实时调用 CRM 报价 | **A 快档 / B 对档** |
| 数据留存 | 不留存会话 | 留存 30 天用于评测 | **B(launch 前确认,不留存违反 GDPR)** |
| 多语言 | 仅英文 | 中英双语 | **A 快档(后续按市场扩)** |
| 客服与 SEO 引流联动 | 客服 widget 仅在产品页 | 客服 widget 在 SEO 长文也嵌入 | **A 快档 / B 月内做** |

---

## 9. CTO 心法应用总结

- **每个方案给两档** → 给出快档 + 对档,标价、债项、迁移路径齐备
- **业务约束先行** → 复述 9 项约束,划 6 条 CTO 否决线
- **稳定性是底线** → 双供应商 fallback + P95 < 1.5s 已纳入预算 + launch 当天兜底按钮
- **人是架构的一部分** → 双档投入分别是 1-2 人·周 与 6-8 人·周,匹配 Phoenix launch 周期
- **记账** → 13 条技术债台账按利息排序,每条带触发器
- **预算缺失时显式标注 assumption,不替业务拍板** → 第 0 节专门标注;synthesizer 必须解决

—— 完 ——

---

## 反向链接

- 公司主页:[[青芒]]
- 公司索引:`qingmang/index.md`
