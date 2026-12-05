---
type: audit-report
generated: 2026-11-22T23:31:32
---

# 知识图谱体检报告

> 自动生成。重新跑: `python E:/workspace/home-config/scripts/graph_audit.py`

## 总览

| 指标 | 值 |
|---|---|
| 总节点数 | **237** |
| 总链接出现次数 | **650** |
| 唯一链接目标数 | **202** |
| 平均链接密度 | **2.74 链接/节点** |
| 孤立节点数 | **55** |
| 死链数 | **62** |
| 潜在链接数(代码里的 `[[X]]`) | **127** |
| 跨公司链接数 | **119** |

## 阈值检查

| 指标 | 值 | 阈值 | 判定 |
|---|---|---|---|
| 孤立节点 | 55 | > 10 报警 | 🔴 超标 |
| 死链 | 62 | > 150 报警 | ✅ 正常 |
| 跨公司链接 | 119 | < 80 报警 | ✅ 正常 |

> **⚠️ 本次体检发现异常**:孤立节点 55 > 10

## 按公司/目录分布

| 目录 | 节点数 | 链接数 | 总大小 |
|---|---|---|---|
| `_graph/` | 19 | 76 | 22,978 字节 |
| `_profiles/` | 15 | 45 | 85,504 字节 |
| `erupt/` | 83 | 65 | 682,243 字节 |
| `honghu/` | 5 | 0 | 12,633 字节 |
| `other/` | 2 | 1 | 221 字节 |
| `qingmang/` | 41 | 203 | 175,834 字节 |
| `xuanqiong/` | 72 | 260 | 1,746,338 字节 |

## 跨公司链接分布

| 源 → 目标 | 链接数 |
|---|---|
| `qingmang/` → `_graph/` | 49 |
| `xuanqiong/` → `_graph/` | 22 |
| `_profiles/` → `_graph/` | 13 |
| `xuanqiong/` → `qingmang/` | 10 |
| `_graph/` → `xuanqiong/` | 10 |
| `_graph/` → `qingmang/` | 7 |
| `qingmang/` → `xuanqiong/` | 4 |
| `_profiles/` → `xuanqiong/` | 2 |
| `_profiles/` → `qingmang/` | 2 |

## Top 15 最常被链接的页面

| 被链接节点数 | 页面 |
|---|---|
| 47 | `xuanqiong/entities/玄穹` |
| 37 | `_graph/entities/RAG` |
| 31 | `_graph/entities/Hermes Agent` |
| 29 | `qingmang/entities/青芒` |
| 22 | `_graph/entities/Kanban 系统` |
| 16 | `xuanqiong/library/深入理解AI-Agent-设计原理与工程实践/concepts/Harness 工程` |
| 14 | `qingmang/concepts/Embedding 模型` |
| 14 | `_graph/entities/Specialist Redirects` |
| 13 | `qingmang/entities/CTO` |
| 13 | `qingmang/entities/青芒 CTO` |
| 13 | `xuanqiong/library/深入理解AI-Agent-设计原理与工程实践/深入理解AI-Agent-设计原理与工程实践` |
| 12 | `qingmang/concepts/向量数据库` |
| 12 | `qingmang/concepts/Reranking` |
| 12 | `qingmang/concepts/评测体系` |
| 12 | `_graph/entities/multi-agent` |

## 孤立节点(与其它节点之间没有任何边)

共 **55** 个(23.2%):

- `2026-08-26.md`
- `erupt/artifacts/R350-me-page-shell-framework.md`
- `erupt/changelog/2026-10-06-R94.5-ADR闭环.md`
- `erupt/profile/ADR/ADR-0001-CI默认推荐.md`
- `erupt/profile/api-README.md`
- `erupt/profile/architecture-architecture.md`
- `erupt/profile/architecture-er-diagram.md`
- `erupt/profile/architecture-sequence-diagrams.md`
- `erupt/profile/modules-01-系统管理.md`
- `erupt/profile/modules-02-任务管理.md`
- `erupt/profile/modules-03-农事劳务.md`
- `erupt/profile/modules-04-无人机.md`
- `erupt/profile/modules-05-资金与支付.md`
- `erupt/profile/modules-06-服务中心.md`
- `erupt/profile/modules-07-全民推荐.md`
- `erupt/profile/modules-08-采购商.md`
- `erupt/profile/modules-09-代办经纪人.md`
- `erupt/profile/modules-10-政企协同.md`
- `erupt/profile/modules-11-培训商学院.md`
- `erupt/profile/modules-12-农资集采.md`
- `erupt/profile/modules-13-独立集销商城.md`
- `honghu/AGENTS.md`
- `honghu/kanban/blocked-t_d44e5658-补账号资料-把资料完整度从-0-提到-80.md`
- `honghu/kanban/blocked-t_d52d8739-试接-1-单-跑通接单到收款全链路-人工监督.md`
- `honghu/kanban/done-t_0a3cd783-侦察兵-7-天复盘-校准运营手册阈值.md`
- `honghu/kanban/done-t_c0d27abe-回查旧-B-留下的烂摊子-6-条申请-2-个店铺的现状.md`
- `qingmang/kanban/done-t_847af454-Verify-swarm-outputs.md`
- `qingmang/kanban/t_94fb7501-评估-UnlimitedOCR替换PaddleOCR-延期.md`
- `qingmang/projects/siliao/性能基线.md`
- `xuanqiong/archive/weekly-report-W43-2026-10-25.md`
- `xuanqiong/archive/weekly-report-W44-2026-11-01.md`
- `xuanqiong/archive/weekly-report-W45-2026-11-09.md`
- `xuanqiong/concepts/OpenMontage-安装与运行手册.md`
- `xuanqiong/kanban/done-t_0fec9e2a-测试-push-优化玄穹独立站首页-LCP-性能.md`
- `xuanqiong/kanban/done-t_3cd32cbd-SEO-GEO-增长方案.md`
- `xuanqiong/kanban/done-t_8a3c9f12-Siliao-bge-m3-RAG-recall-baseline-86.md`
- `xuanqiong/kanban/done-t_a5673598-Synthesize-swarm-outputs.md`
- `xuanqiong/kanban/done-t_b7d3e5f8-Siliao-bge-m3-hybrid-workers.md`
- `xuanqiong/kanban/done-t_c4a8e2f1-Siliao-rerank-experiment-no.md`
- `xuanqiong/kanban/done-t_c8e2a7b1-Skill-update-建议-xuanqiong-rag-evals.md`

...还有 15 个

## 死链(`[[X]]` 指向不存在的页面)

共 **62** 个。

按来源目录:

| 目录 | 死链数 |
|---|---|
| `qingmang/` | 35 |
| `xuanqiong/` | 13 |
| `_graph/` | 11 |
| `erupt/` | 2 |
| `other/` | 1 |

最常见的目标(改这些能一次清掉最多):

| 次数 | 目标 |
|---|---|
| 3 | `Prompt 工程师` |
| 2 | `AI 工程师` |
| 2 | `后端架构师` |
| 2 | `数据库优化师` |
| 2 | `快速原型师` |
| 2 | `软件架构师` |
| 2 | `siliao · 农业饲料法规 RAG 知识库` |
| 2 | `Phoenix Launch Plan` |
| 2 | `GitHub 仓库` |
| 2 | `siliao · 项目主页` |
| 2 | `siliao · 性能基线` |
| 2 | `siliao · 技术决策` |
| 2 | `siliao · 部署指南` |
| 2 | `siliao · 任务看板` |
| 2 | `SEO 专家` |

前 20 条明细:

- `欢迎.md` → `创建链接`
- `erupt/README.md` → `profile/PROGRESS`
- `erupt/README.md` → `profile/OCR-使用指南`
- `qingmang/index.md` → `AI 工程师`
- `qingmang/index.md` → `Prompt 工程师`
- `qingmang/index.md` → `后端架构师`
- `qingmang/index.md` → `数据库优化师`
- `qingmang/index.md` → `数据工程师`
- `qingmang/index.md` → `多智能体系统架构师`
- `qingmang/index.md` → `快速原型师`
- `qingmang/index.md` → `软件架构师`
- `qingmang/weekly-report-2026-08-28.md` → `siliao · 农业饲料法规 RAG 知识库`
- `qingmang/concepts/LLM 集成.md` → `Prompt 工程师`
- `qingmang/entities/青芒 CTO.md` → `Phoenix Launch Plan`
- `qingmang/projects/siliao/任务看板.md` → `t_847af465`
- `qingmang/projects/siliao/技术决策.md` → `ADR-002`
- `qingmang/projects/siliao/项目主页.md` → `ADR-001 FTS5 选型`
- `qingmang/projects/siliao/项目主页.md` → `GitHub 仓库`
- `qingmang/projects/siliao/项目主页.md` → `siliao 技术决策`
- `qingmang/projects/siliao/项目主页.md` → `siliao 部署指南`

...还有 42 个

## 潜在链接(写在行内代码/代码块里的 `[[X]]`)

共 **127** 处。Obsidian 不把代码里的 `[[X]]` 渲染成链接,所以既不算边也不算死链;但作者本意多半是链接,去掉反引号就变成真正的图谱边。

按来源目录:

| 目录 | 处数 |
|---|---|
| `qingmang/` | 100 |
| `xuanqiong/` | 12 |
| `_graph/` | 9 |
| `honghu/` | 6 |

最常见的目标:

| 次数 | 目标 |
|---|---|
| 24 | `t_847af451` |
| 19 | `qingmang` |
| 12 | `t_847af454` |
| 10 | `t_e9e081ac` |
| 9 | `t_847af452` |
| 8 | `t_aaf76b60` |
| 7 | `xuanqiong` |
| 5 | `t_847af453` |
| 4 | `honghu` |
| 2 | `t_1143961b` |
| 2 | `t_3cd32cbd` |
| 2 | `t_7b83deef` |
| 2 | `t_696a4510` |
| 2 | `t_847af455` |
| 2 | `ADR-002` |


## 健康度评估

- **链接密度 2.74**:偏低(<3),需要更多双向链接
- **孤立节点 55/237 = 23.2%**:偏高(>10%),需要链接
- **死链 62**:OK
- **跨公司链接 119**:活跃

---

> 口径:死链 = 排除围栏代码块和行内代码后,按 Obsidian 规则(vault 根相对 → 相对当前文件 → 唯一路径后缀 → 文件名 fuzzy 匹配)解析不出的 `[[X]]`;
> 同页锚点 `[[#X]]` 不算边也不算死链;目录名不是笔记名,`[[qingmang]]` 不会指向 `qingmang/index.md`。
> 工具目录(copilot/ 等)里的文件不算知识节点,但被链接到时不算死链。
> 体检报告自身不参与扫描、也不写 wikilink,避免自我污染。
> 此报告由 graph_audit.py 自动生成。
