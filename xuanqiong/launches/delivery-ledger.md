---
type: delivery-ledger
company: xuanqiong
owner: 玄穹 CEO (orchestrator)
purpose: 交付物落账契约 —— 所有跨公司/跨仓库交付物在此登记,玄穹周报只能引用本索引内的条目
created: 2026-10-26
contract_version: v1
tags: [xuanqiong, delivery-ledger, p0-1, accounting]
---

# 玄穹交付物落账索引(Delivery Ledger)

> **建立原因**:W43 周报发现,W42 用「玄穹 vault 内 mtime 扫描」当唯一事实源,把**存在于 `E:/workspace/*`、不存在于 vault** 的真实交付全部误判为"没发生"(4 处翻案)。
> **契约**:任何交付物,先在本文件登记一行 → 再由周报引用。**没有登记 = 没有发生**(对周报而言)。
> **每条必须含**:来源路径 / commit 或文件锚点 / 日期 / **可验证指标** / 归属公司。

---

## W43(2026-10-19 ~ 2026-10-25)已登记交付物

| # | 交付物 | 来源 | 日期 | 可验证指标 | 归属 |
|---|---|---|---|---|---|
| D-2026-1043-01 | **ADR-003 语料重建 + bigram RRF + 标题加权** | `E:/workspace/siliao/docs/adr/0003-minimax-corpus-rebuild-and-bigram-retrieval.md` | 10-25 | 状态 Accepted;recall@10 **25% → 75%**;7 个决策点各带取舍表 | 青芒 qingmang |
| D-2026-1043-02 | **bge-m3 语义层上线 + 融合权重修正** | siliao commit `afcc747` | 10-26 | weighted-rrf w=1.0 选中;两路 rank 统一成序位 | 青芒 qingmang |
| D-2026-1043-03 | **CI recall@10 不退化门禁** | siliao commit `57b2c93` → `.github/workflows/ci.yml` | 10-25 | 阈值 **70%**,基线 76%,跌破即 CI 红 | 青芒 qingmang |
| D-2026-1043-04 | **Worker 3 个 RAG API 致命 bug 修复** | siliao commit `49011fa` + `1db9e07` | 10-25/26 | `decodeURIComponent` 路由;R2 key 统一 `r2Key()`;文档排序 `sort_order` | 青芒 qingmang |
| D-2026-1043-05 | **前端 5 个「硬编码旧语料」bug 修复** | siliao commit `31a366f` | 10-25 | e2e + mock QA 真走 `mockApi.search`;markdown 标题 h1→h2 | 青芒 qingmang |
| D-2026-1043-06 | **minimax 语料全量重建** | siliao commit `0fffc68` / `221b072` | 10-25 | 1021 页 → 196 docs / 529 chapters / **3145 articles**;FTS 2959 行(目录/封面已排除) | 青芒 qingmang |
| D-2026-1043-07 | **minimax 检索评测报告** | `E:/workspace/siliao/evals/minimax_retrieval_report.md` | 10-26 | 50 用例;recall@10 **76.0%**;recall@20 56.0%;MRR 0.544;negative 精度 **100%** | 青芒 qingmang |
| D-2026-1043-08 | **OCR 页批量重生成** | siliao commit 50+ 条(10-25 17:00~22:00) | 10-25 | 逐页重生成 0849/0856/0899/0911/0930/0945/0950/0953/0954/0965/0970/0974/0985-0992/0995/0996/0997/0999/1001 等,逐条记录错因 | 青芒 qingmang |
| D-2026-1043-09 | **R406 审核流程修复上线** | `E:/workspace/nongshitong/nongshitong/docs/changelog/2026-10-25-R406-D1-D3-审核流程修复上线_交付.md` | 10-25 | 用户注册后审核流程端到端验证通过 | 农丰源 nongfengyuan |
| D-2026-1043-10 | **R407 系统全功能验证** | `E:/workspace/nongshitong/nongshitong/docs/changelog/2026-10-25-R407-系统全功能验证_模块报告.md` | 10-25 | 705 端点全扫 **0 个 404**;172 路由 **172/172 可达**;95 业务链路 **PASS 90 / FAIL 5**;17 模块 | 农丰源 nongfengyuan |
| D-2026-1043-11 | **Phoenix 独立站 astro check + build 全绿** | `E:/workspace/geo/` | 10-26(复验) | `astro check` **0 errors**;`dist/` **32 页**;`llms.txt` 4452B / `llms-full.txt` 3659B / `mcp-actions.json` 4707B / `robots.txt` 629B / `sitemap-index.xml` 235B 全齐;JSON-LD `sameAs` 四平台 handle 一致 | 玄穹 xuanqiong |
| D-2026-1043-12 | **umonit 市场只读侦察** | `E:/workspace/uumit/RECON_LATEST_20261024_cron67.md` | 10-24 | 在架 20 条 → 过门 5 条 → **真需求 1 条**;账户 320 UT 零变化;连续 6 轮零申请零提现 | 玄穹 xuanqiong |

---

## W44(2026-10-26 ~ 2026-11-01)已登记交付物

> ⚠️ **本批为 CEO 周报代记** —— 落账契约要求"交付即登记",实际是 W45 才补记。**这是补救,不是契约生效。** 见 weekly-report §4.5 硬指标。

| # | 交付物 | 来源 | 日期 | 可验证指标 | 归属 |
|---|---|---|---|---|---|
| D-2026-1101-01 | **Siliao 首次生产上线(Cloudflare Worker + Pages + bge 公网)** | siliao commit `deploy: 首次上线 Cloudflare` + `feat(rag): bge 语义层部署到公网` | 10-26 | `https://siliao-web.pages.dev` **实测 HTTP 200**;`siliao-api.guoguoping.workers.dev` Worker 已部署;bge `ns.hbnongfengyuan.cn` 公网可达;**U-06 关闭** | 青芒 qingmang |
| D-2026-1101-02 | **ADR-004 DDD 重构(限界上下文 + 分层)** | `E:/workspace/siliao/docs/adr/0004-ddd-bounded-contexts.md` | 10-28 建 / 11-01 补 | 28.6 KB;5 个限界上下文;`index.ts` **1059 → 40 行**;19 条架构规则测试;状态 **Proposed**(待业务方转 Accepted) | 青芒 qingmang |
| D-2026-1101-03 | **ADR-005 方案文档 vs 实现三处脱节登记** | `docs/adr/0005-scheme-doc-update-proposal.md` | 10-28 | 17.3 KB;技术选型/进度/数据模型三处脱节正式立项 | 青芒 qingmang |
| D-2026-1101-04 | **C1 用量合规速查模块(新业务能力)** | siliao `docs/c1-status.md` + commit `12e6fc5`/`cd2bf32`/`efe4df8` | 10-28 ~ 10-31 | 限量规则 **37 条 / 11 种物质**;物质目录 **74 → 387 条**(修列错位);物质名 **98 对中英对照**;`POST /api/compliance/usage` + 前端 `/compliance` 页**已部署生产**;20 个真实数据集成测试;人工校核清单已生成(8 条重点看) | 青芒 qingmang |
| D-2026-1101-05 | **引用准确率 eval(方案文档一期验收标准变门禁)** | `evals/citation_accuracy_report.md` + `evals/eval_citation_accuracy.py` | 10-31 | **100.0%**(15 问题 / 39 引用 / 0 无效);阈值 95%;无引用占比 0.0%;CI 门禁已生效 | 青芒 qingmang |
| D-2026-1101-06 | **C-c rerank 评测 —— 证伪(负面结论)** | `evals/c_c_rerank_report.md` | 10-28 | bge **73.1% → 62.8%(-10.3pp)**;hybrid 69.2% → 65.4%(-3.8pp);**结论:不上 rerank**,改短 query 扩展 / collection-aware 重排;耗时 792s(9.2s/query) | 青芒 qingmang |
| D-2026-1101-07 | **C-b hybrid 评测(生产方案定稿)** | `evals/c_b_hybrid_report.md` | 10-28 | 86 用例(正例 78 + 负例 8);**hybrid 82.1%** vs bge-only 73.1%;负例 8/8 0 命中 | 青芒 qingmang |
| D-2026-1101-08 | **响应契约门禁(重构前后逐字段比对)** | `evals/capture_api_baseline.py` + `.github/workflows/api-contract.yml` | 11-01 | `api_baseline.json` 生产响应基线;契约 workflow 手动触发(打生产不入离线 CI) | 青芒 qingmang |
| D-2026-1101-09 | **CI 修 3 个让自动部署失效的真 bug** | siliao commit `fix(ci): 修 3 个会让自动部署失效的真 bug` | 10-26 | EBADPLATFORM(win32-only 依赖)/ lockfile 不同步 / Node 版本 + 部署凭据缺失 | 青芒 qingmang |
| D-2026-1101-10 | **Cloudflare 凭据治理(永久 Token + 过期预检)** | siliao commit `ci: 改用永不过期的 API Token` + `fix(worker): 部署前预检` | 10-27 | 撤掉 refresh_token 自动刷新;部署前预检 token 过期并给明确提示 | 青芒 qingmang |
| D-2026-1101-11 | **正文改存 D1,不再依赖 R2** | siliao commit `feat(rag): 正文改存 D1` + `docs/deployment-info.md` | 10-27 | D1 `articles` 表 body 列 1.22 MB;excerpt 从 20 次 R2.get() → 1 次 JOIN;**R2 不开通(需人工绑支付)** | 青芒 qingmang |
| D-2026-1101-12 | **农事通 R478 ~ R496 连续交付(19 个 R 号)** | `E:/workspace/nongshitong/nongshitong/docs/changelog/2026-11-01-R4xx-*` | 10-31 ~ 11-01 | server **161 commit** + uniapp **203 commit**;含身份证加密(R490)/ 全站导航统一 130 页(R493)/ 任务模块首上线(R489) | 农丰源 nongfengyuan |
| D-2026-1101-13 | **🔴 农事通 CI 从未执行 —— R492 定位并落地** | `nongshitong-server/.github/workflows/ci.yml` + `nongshitong-uniapp/.github/workflows/ci.yml` | 11-01 | 原 `ci.yml` 放在**错误目录,从未执行过**;落地后 BUILD FAILURE → 修正 → **19/19 模块 / 522 测试全过** | 农丰源 nongfengyuan |
| D-2026-1101-14 | **`nongshitong-task` 模块首次真正打进 jar** | nongshitong-server commit `fix(R489): starter 加 nongshitong-task 依赖` | 11-01 | 此前后端模块存在但从未被打包 → 前端拿不到 | 农丰源 nongfengyuan |
| D-2026-1101-15 | **Upwork OPC 出海变现线全面启动** | `E:/workspace/upwork/` | 11-01 | 账号建立(guoguoping@gmail.com);10 份战略/弹药/提案文档;主体决策 = **Freelancer 不改 Agency**;定价 **L0 $150 / L1 $900 / L2 $2,500**;定位 **AI Orchestrator 非 AI Engineer**;W-8BEN 逐字段指南 + 打印卡 + 提交后核查清单 | 玄穹 xuanqiong |

---

## 已知未决 / 已识别但未修复

| # | 事项 | 归属 | 状态 |
|---|---|---|---|
| U-01 | bge 语义路**未在新语料上重算**(`bge_m3_cache.json` 仍是旧 649 条)→ 当前 76% 是 bigram-only 基线 | 青芒 | 🟢 **W44 部分关闭**:`bge_m3_cache.json` 已更新(72 MB,10-26 02:21);C-b hybrid 报告实测 **hybrid 82.1%**(86 用例),bge-only 73.1% |
| U-02 | 青芒 vault `projects/siliao/性能基线.md` 仍写 recall@10 **95.7%**(8-29 快照),与仓库不一致 | 青芒 | 🟡 **W44 升级**:现在流通着 **4 个数字**(95.7% / 76.0% bigram-only / 82.1% hybrid / 62.8% bge+rerank)。刷新为**带口径的快照** |
| U-03 | geo 仓库 `git remote -v` **为空** → 无法上线;`phoenix.xuanqiong.com` DNS 不解析 | 玄穹 | 🔴 **W44 未动**:0 commit / 0 构建 / 0 部署;`dist/` 仍是 10-07 产物;待 CEO 给域名 + 部署目标 + token(**禁止凭空造 remote**) |
| U-04 | 农丰源 R407:5 业务链路 FAIL 全归 2 个未上线模块 + 33 个 SERVER_ERROR | 农丰源 | 🟡 **W44 大幅改善**:R489 任务模块**首次真正上线**;R492 CI 落地后 522 测试全绿;5 个 FAIL 归属模块已交付 |
| U-05 | 农事 CTO 以 `nongshi-cto` 身份在 **siliao 仓库**提交代码,职责边界不清 | 跨公司 | 🔴 **W44 恶化**:siliao 全部 **66 个 commit** 署名 `nongshi-cto`,但 ADR-004/005 决策者写 **qingmang** → 署名与决策者不一致,需二选一落账 |
| U-06 | `E:/workspace/siliao` 分支 `deploy/c-b-hybrid` 有提交,**无生产部署证据** | 青芒 | 🟢 **W44 关闭**:`https://siliao-web.pages.dev` **实测 HTTP 200**;Worker + Pages + bge 公网全部上线 |
| U-07 | 玄穹 5 个 P1/TD 累计过期 48~50 天 | 玄穹 | 🔴 **W44 恶化至 55~57 天**,未关闭 |
| U-08 | gddevllin GEO 报告报价连续 **9 周**未发 | 玄穹 | 🔴 **W44 恶化至 10 周**,未发(**纯发送动作,不需要凭证**) |
| U-09 | **ADR-004 状态仍为 "Proposed"** —— 代码已上生产、架构测试已守依赖方向,但决策未转 Accepted | 青芒 | 🔴 **W44 新增**:待业务方确认 + 署名对齐 |
| U-10 | **C1 灌库被 D1 Edit 权限 token 挡住** —— 代码/数据/校核清单全就绪,只差 token | 青芒 | 🔴 **W44 新增**:待 CEO 建带 D1 Edit 权限的 token |
| U-11 | **农事通两仓 `ci.yml` 放在错误目录,CI 从未执行过** | 农丰源 | 🟢 **W44 自愈**(R492 落地)→ 但暴露"生产仓 CI 从未真跑"是系统性风险,`nongfengyuan/YLyxCloud` 仍未 push |

---

## 维护规则

1. **登记即事实**:本文件每条 = 一条可验证事实。**不许写"预计""应该""准备"** —— 那是待决项,进"已知未决"区。
2. **指标必须能复现**:写 "recall@10 76%" 就必须能给出跑它的命令或报告路径。
3. **归属必须唯一**:一条交付物只能属于一家公司。借调要在"已知未决"里说明。
4. **周报只引用本索引**:写周报时先查本索引 → 索引里没有的,要么补登,要么不写。
5. **本索引不替代各公司自己的 vault 档案**:本索引是**玄穹 CEO 的跨公司视图**,客户档案以各公司 vault 为准(见 U-02)。
6. **[W44 新增] 代记要标注**:周报代为补记的条目,必须在批次标题下标注「本批为 CEO 周报代记」。**代记是补救,不是契约生效** —— 契约要求"交付即登记",每期周报都在补记说明落账机制没跑起来。
7. **[W44 新增] 关闭未决项要给证据**:把 U-xx 改成「已关闭」必须附可验证证据(实测 HTTP 状态码 / commit hash / 报告路径),不能只写"已解决"。

---

> 创建:2026-10-26 · 玄穹 CEO(编排者)
> 背景:见 [[weekly-report-2026-08-28]] §3.3「测量方法层冲突」
> W44 补记:2026-11-02 · 15 条交付物 + 3 条新未决(U-09/U-10/U-11)+ 3 条状态恶化(U-05/U-07/U-08)
