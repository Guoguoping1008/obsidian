# 玄穹独立站 RAG 知识库架构建议

| 字段 | 值 |
|---|---|
| 顾问 | 青芒(qingmang) CTO |
| 委派方 | 玄穹 CEO |
| 任务编号 | t_aaf76b60 |
| 输出日期 | 2026-08-28 |
| 适用场景 | 玄穹英文 AI 工具独立站,100+ SEO/GEO 长文 |
| 状态 | 顾问建议 v1(待业务拍板) |

---

## 1. 业务约束复述(CTO 心法第 1 条:复述先于设计)

| 维度 | 约束 | 含义 |
|---|---|---|
| 内容形态 | 100+ 篇英文 SEO/GEO 长文 | 文章结构清晰、有标题层级;但单篇可达 3000-8000 tokens,需要分块 |
| 用户 | 英文市场独立站访客 | 英文检索为主,查询可能含专业术语 / 缩写 / 行业黑话 |
| 交互 | 对话式问答 | 需要流式输出 + 多轮上下文窗口管理 |
| 量级 | 日均 Q&A < 1000 次 | ≈ 30 万次/年;属于小规模,可接受托管服务,不必自建检索集群 |
| 性能 | P95 < 2s | 包含 embedding + 检索 + rerank + LLM 生成,留给单次向量检索的预算 < 300ms |
| 内容更新 | SEO 文章持续发布 | 索引需要可增量更新,reindex 不能阻塞在线 |
| 上线节奏 | 首版 + 后续演进 | 必须有快档 4-6 周上线;对档 3 个月达到生产级召回 |

**CTO 否决线**(已划,不可让步):
1. **不能直接喂整篇 5000+ token 给 LLM**——超 context 浪费,丢失精准定位。
2. **不能只用 cosine**——英文 SEO 文本里 BM25 信号比很多中文场景更重要,纯向量容易把"错误关键词密度但同主题"的段落排到前面。
3. **不能在第一版就不留 eval set**——没有评测就上线,等于盲飞。
4. **不能锁死单一 vendor**——embedding / 向量库 / LLM 任一层都需要可替换,否则一年后被绑架。

---

## 2. 双档方案(快档 vs 对档)

### 2.1 快档:6 周上线,够用为先

**目标**:4-6 周内上线对话式检索,覆盖 80% 的常见查询,验证用户付费意愿。

| 层 | 选型 | 理由 / 代价 |
|---|---|---|
| 内容接入 | MD/HTML 抓取 → 清洗 → 结构化分段 | 复用站 CMS 导出,人工一次性补 100+ 篇元数据(title/tags/slug) |
| Chunking | 按 H2 段落切,每块 400-800 tokens,重叠 80 tokens | SEO 文章天然分节,无需复杂 splitter;保留 H2 边界 |
| Embedding | `text-embedding-3-small`(OpenAI,1536 维) | 英文成熟、零运维;成本低($0.02/1M tokens);首版 100 篇 reindex ≈ $0.5 |
| 向量库 | **Qdrant Cloud Free / 1GB** | 100+ 篇 1GB 够用,免费层覆盖快档期单月 < 1 万次 Q&A;按 payload 过滤 tag 很方便 |
| 元数据索引 | 同时存到 Qdrant payload:title/slug/tags/heading/path | 不引入第二套 BM25 引擎,快档先纯向量 |
| 检索 | Cosine 相似度 top-k=20 → 取前 5 进 LLM | 1 跳检索,够用为止 |
| Rerank | **不引入**(快档先不接) | 省钱省延迟,留给对档;快档 query rewrite + LLM 自检代替 |
| Query Rewrite | 简单改写:历史对话 + 当前 query 拼接,跑一次小模型补全 | 增量改写,不需要专门微调 |
| LLM | GPT-4o-mini 流式输出 | 单次问答 ≈ $0.001,日 1000 次 ≈ $1/天 ≈ $30/月,可控 |
| Prompt | 严格 system prompt:只基于检索内容回答、必须引文 | 抑制幻觉,源文档链接在文末 |
| 前端 | 站内 widget(可挂任何页面右下角) | 不改 CMS,iframe 嵌入 |
| 观测 | OpenAI / Qdrant 自身日志 + 一周抽 50 条人工复核 | 不上全套 eval 框架 |
| 上线方式 | 全量 1 次 reindex,文章更新走 Webhook 触发增量 | 每次新文章 < 2 分钟进库 |

**快档成本估算**(月度,假设 1000 Q&A/天):
- Embedding 增量更新:~$5
- 向量库 Qdrant Cloud:免费层 / 超出后 $25/月起
- LLM 调用:~$30
- **合计:首版 < $60/月**,远低于 $300/月红线。
- 一次上线投入:1-2 周 1 人。

**快档技术债**(必须记账):
1. **没有 rerank**:长尾专业查询 recall 会掉;触发器:用户负反馈率 > 15% 或自助率 < 50% → 立即上 rerank。
2. **纯向量检索**:BM25 关键信号缺失;触发器:出现"按精确短语找不到"工单 → 引入 BM25 hybrid。
3. **没有系统评测**:召回质量靠人工抽样;触发器:月活 > 5k 或负反馈率 > 10% → 引入 eval set 自动化。
4. **OpenAI 单依赖**:被 API 涨价 / 限流绑架;触发器:任何 24h 内 2 次限流 → 引入 BGE-M3 备份 embedding。
5. **free tier 容量**:文章 > 300 篇时 free tier 撑不住;触发器:Qdrant 存储 > 800MB → 升级到 1GB 付费层($25/月)。

**快档迁移路径到对档**:
- Qdrant → 同库加 BM25 hybrid(无需迁移数据,Qdrant 原生支持 sparse vectors)
- 加 rerank(`BGE-reranker-v2-m3` 或 Cohere Rerank 3)
- 接 RAGAS / TruLens eval,自动跑 recall/faithfulness
- 备份 embedding(BGE-M3-en self-host)

---

### 2.2 对档:12 周生产级,SLO 锁定

**目标**:3 个月内达到 P95 < 2s、召回率 > 92%、faithfulness > 95%,并能扛住 10 倍流量增长。

| 层 | 选型 | 快档 → 对档 增量 |
|---|---|---|
| 内容接入 | CMS 导出 + 自动 sitemap 监听 + diff 增量 | Webhook → 定时 + diff,变动 < 5 分钟入索引 |
| Chunking | **父子切分**(parent=整段,child=200 token)+ Late Chunking | SEO 文章按段落切,小颗粒检索 + 大颗粒喂 LLM |
| Embedding | 主:`BGE-M3-en`(self-host,ONNX);备:OpenAI `text-embedding-3-large` | 不再单依赖 OpenAI;月 < $100 self-host 推理成本 |
| 向量库 | Qdrant(自部署 1 节点,有备份)+ **BM25 sparse vector** | Qdrant 同时存 dense + sparse,hybrid 一跳搞定 |
| Rerank | `BGE-reranker-v2-m3`(self-host,Cohere 不引外部依赖) | 候选 50 → rerank 取 top 8 进 LLM |
| Query Rewrite | HyDE(Hypothetical Document Embeddings)+ 历史对话压缩 | 单查询改写为 3 个假设性段落,显著提升召回 |
| LLM | GPT-4o-mini(默认)/ Claude Haiku(备份)/ 自托管开源兜底 | 多供应商,自动 fallback |
| Prompt | 结构化:角色 + 检索列表 + 引文要求 + 不确定时承认 | 模板版本化,AB 测 |
| 评测 | **RAGAS + TruLens 自动跑** 50 条金牌集 + 200 条银牌集 | 上线即跑,CI 拦截 bad case |
| 观测 | Langfuse(trace 全链路)+ Qdrant 自监控 + 业务埋点 | 关键 query 全留痕,可回放 |
| 缓存 | embedding 结果 memoize(同 query 24h)+ 命中缓存直接返回 | 重复问答成本 → 0 |
| 安全 | prompt injection 过滤 + 输出 PII 检测 + 内容来源水印 | SEO 站点易被竞品刷,必须防 |

**对档成本估算**(月度,1000 Q&A/天):
- Embedding self-host:~$80(GPU spot 或 CPU 充足)
- Rerank self-host:~$40
- 向量库自部署 1 节点:~$50(2 vCPU + 4GB)
- LLM:~$30
- 评测 + 观测:~$20
- **合计:~$220/月**,仍在 $300/月红线内。
- 一次上线投入:8-12 周 1.5 人。

**对档关键不做的**:
- **不上图 embedding**:纯文本知识库 ROI 太低,等用户真问图再说。
- **不上微调**:100+ 篇语料微调会过拟合,且后续文章持续更新,失效快。
- **不上多模态**:这是 SEO 文章,后续如果做视频才考虑。

---

### 2.3 双档对比一览

| 维度 | 快档 | 对档 |
|---|---|---|
| 上线周期 | 4-6 周 | 10-12 周 |
| 月度成本 | < $60 | ~$220 |
| 上线一次性投入 | 1-2 人·周 | 8-12 人·周 |
| P95 延迟目标 | < 2s(达成) | < 1.5s(达成) |
| 召回率 | ~80% | > 92% |
| Faithfulness | ~85% | > 95% |
| 单点故障 | OpenAI + Qdrant Cloud | 自托管 + 多供应商 fallback |
| 上线后需要继续投入 | 高 | 低(自动化兜底) |

**CTO 推荐**:**快档上线,4 周内启动对档工作**(不等到快档"出问题"再启动)。理由:SEO 文章 + RAG 的标准答案已成熟,快档不是"实验"而是"控制风险下的早期版本";对档不是"快档翻车后的救火",而是用并行节奏把 eval + hybrid + rerank + 多供应商全部补齐。

---

## 3. ADR(架构决策记录)

### ADR-001:向量库选 Qdrant(非 pgvector / Milvus / Weaviate)

**决策**:首版用 Qdrant Cloud,后续可平滑迁移到自部署。

**理由**:
- 100+ 篇 SEO 文章规模 pgvector 也能扛,但 Qdrant 的 payload 过滤 + sparse vector 一体化更省事。
- hybrid search(Dense + Sparse)在 Qdrant 里是 one-shot 一次调用,pgvector 要拼两个系统。
- Rust 实现,内存效率高,小集群就能扛 1000 QPS。

**已否决项**:
- pgvector:和现有 DB 共享连接池风险,且 hybrid 复杂。
- Milvus:运维负担重,100+ 篇用不上。
- Weaviate:对 custom embedding 支持不如 Qdrant 灵活。
- Pinecone:vendor lock-in 重,且海外网络延迟对国内访问不友好。

---

### ADR-002:Chunking 用"按 H2 + 父子粒度"二级切分

**决策**:父块=整 H2 段(400-800 tokens,给 LLM 看),子块=句组(150-250 tokens,做检索)。

**理由**:SEO 文章结构天然按 H2 切分,人工标边界成本近 0;双粒度兼顾"精准定位"和"完整上下文"。

**已否决项**:
- 固定 500 token 切:跨段丢失语义。
- 按句切:过细,候选噪声高。
- Late Chunking:对英文长文有收益,但工程复杂度高,留给对档验证。

---

### ADR-003:Embedding 用 `text-embedding-3-small` 上线,BGE-M3-en 兜底

**决策**:首版走 OpenAI small(零运维,英文顶级),对档接 BGE-M3-en 作为 fallback。

**理由**:
- small 在 MTEB 英文榜 ≥ 60 分,100+ 篇语料够用。
- BGE-M3-en 在 self-host 时单 query < 50ms,可做 fallback。
- 双 embedding 还能做"两路召回 + 投票",对档可探索。

**已否决项**:
- Embedding 微调:语料太小(100+ 篇),过拟合。
- 多语言模型:玄穹是纯英文,引入多语浪费 context。

---

### ADR-004:不做 Rerank(快档),必须做(对档)

**决策**:快档不上 rerank,对档必须上 BGE-reranker-v2-m3。

**理由**:rerank 对长尾专业查询 recall 提升 5-15 个百分点是常识,但要 GPU/推理资源;快档阶段靠 LLM 自检足以兜住,资源留给上线本身。

---

### ADR-005:Prompt 必须含"只基于检索内容 + 强制引文"

**决策**:任何对话请求都进同一 system prompt,模板版本化管理。

**理由**:抑制幻觉 + 用户信任建立 + SEO 站内回流(链接到原文章页)。

**模板**(首版):
```
You are a helpful assistant for [玄穹站点名]. Answer the user's question
ONLY based on the provided sources below. If the answer is not in the sources,
say "I don't have information about this in our knowledge base." Always cite
the source URL after the relevant sentence in markdown link format.

Sources:
[1] {title} | {url} | {snippet}
[2] ...
```

---

### ADR-006:评测必须从快档第 1 天就建立(50 条)

**决策**:快档上线前必须有 50 条人工标注金牌集(reference answer + relevant doc ids)。

**理由**:没有 eval set 就等于盲飞;50 条不重,3 天能标;配合 RAGAS 自动跑,后续扩到 200 条。

**关键指标**:
- context recall@k=5 ≥ 0.85(快档)/ ≥ 0.92(对档)
- answer faithfulness ≥ 0.85(快档)/ ≥ 0.95(对档)
- answer relevance ≥ 0.80(快档)/ ≥ 0.90(对档)

---

## 4. 技术债台账(按利息排序)

"利息"= 不还的后果有多严重。优先级 = 利息 / 还债成本。

| # | 债项 | 触发条件(还债触发器) | 还债动作 | 利息 | 还债成本 | 优先级 |
|---|---|---|---|---|---|---|
| 1 | 没有正式评测集,只能人工抽样 | 月活 > 5k 或负反馈 > 10% | 建 200 条金牌集 + RAGAS CI 跑通 | 高 | 中(2 周) | **P0** |
| 2 | 单依赖 OpenAI embedding + GPT | 24h 内 2 次限流 / API 涨价 > 30% | 接 BGE-M3-en + Claude Haiku fallback | 高 | 中(1 周接 BGE) | **P0** |
| 3 | 纯向量,无 BM25 hybrid | 用户报"精确短语查不到"工单 > 5 条 | Qdrant 开 sparse vector,SPLADE 或 BM25 | 中 | 低(3 天) | **P1** |
| 4 | 没有 rerank | 长尾专业查询 recall < 70%(eval 推算) | 接 BGE-reranker-v2-m3 | 中 | 中(2 周含 self-host) | **P1** |
| 5 | Prompt injection 未过滤 | 出现攻击 query 或异常输出 | 加输入过滤层(DistilBERT sentinel) | 中 | 低(3 天) | **P1** |
| 6 | Qdrant Cloud free tier 容量 | 文章 > 300 或 storage > 800MB | 升级 1GB 付费层($25/月) | 低 | 极低(1 小时) | **P2** |
| 7 | 没有 A/B 测能力 | 召回质量优化进入瓶颈 | 接 Langfuse,做 prompt AB | 中 | 中(1 周) | **P2** |
| 8 | 缓存命中率未观测 | 月成本 > $200 | 加 query 结果 cache + memoize embedding | 低 | 低(2 天) | **P2** |
| 9 | 文章更新增量索引走 Webhook 不可靠 | 出现"新文章搜不到"反馈 > 3 条 | 加 sitemap 监听兜底 + 每日 diff 检查 | 中 | 低(1 周) | **P2** |
| 10 | 无多轮上下文压缩 | 用户开始长对话后 token 成本飙升 | 上下文 summary + 关键 query 回写 | 低 | 中(1 周) | **P3** |

---

## 5. 上线节奏(双线并行)

```
Week 0         Week 2            Week 6              Week 12
|              |                 |                   |
+---- 快档线 ----------------------+
              |                 |
              +--- 对档准备并行开始 ---+
                                |                   |
                                +---- 对档主体执行 --+
                                                  |
                                                  +---- 生产级上线 + 评估
```

**Week 0-2**:快档 PRD + 数据清洗 + 50 条金牌集
**Week 2-6**:快档开发(Qdrant + embedding + widget),内测 50 人
**Week 6**:快档公开上线
**Week 6-12**:对档主线并行(hybrid + rerank + 多供应商 + 全套 eval),快档继续收用户反馈
**Week 12**:对档正式切流,快档降为兜底分支

---

## 6. 给玄穹 CEO 的 3 条执行建议

1. **不要纠结 embedding 选型**:快档直接上 `text-embedding-3-small`,3 个月后再决定是否换;这块 ROI 在小规模语料下远不如 chunking 和 rerank。
2. **50 条金牌集 = 第一周最高 ROI 任务**:比写代码更重要;不标就别想上线。
3. **不要等到流量起来再做对档**:快档上线第 1 天就并行启动对档,预算与人力提前锁。SEO 站点的命中-反馈-迭代闭环建立需要 3 个月,晚了会被竞品抢关键词。

---

## 7. 待业务拍板项(玄穹决策,非 CTO 决策)

| 待决项 | 选项 A(快) | 选项 B(稳) | CTO 建议 |
|---|---|---|---|
| Embedding 供应商 | OpenAI small 单路 | OpenAI + BGE-M3 双路 | B($30/月成本换 99.9% 可用性) |
| 向量库部署 | Qdrant Cloud | Qdrant 自部署 | A 快档 / B 对档 |
| LLM | GPT-4o-mini | GPT-4o-mini + Claude Haiku fallback | B(对档必做) |
| 站内外访问 | 仅站内 widget | 同步出公开 API | A 快档 / B 等付费需求 |
| 多语言 | 暂不支持 | 提前预留 | A 快档(后续再扩) |

---

CTO 心法应用总结:
- **每个方案给两档** → 给出快档 + 对档,标价、债项、迁移路径齐备
- **业务约束先行** → 复述 7 项约束,划 4 条 CTO 否决线
- **稳定性是底线** → 双供应商 fallback + P95 < 2s 已纳入预算
- **人是架构的一部分** → 双档投入分别是 1-2 人·周 与 8-12 人·周,匹配玄穹当前可调配资源
- **记账** → 10 条技术债台账按利息排序,每条带触发器

—— 完 ——

---

## 反向链接

- 公司主页:[[青芒]]
- 公司索引:`qingmang/index.md`
