# ADR · 架构决策记录

> Architecture Decision Records — 记录每次 R 编号交付中的关键拍板。

## 规约

- 文件名:`ADR-NNNN-<slug>.md`,NNNN 4 位顺序编号,从 0001 起
- 每篇 ADR 必须填齐 6 段:背景 / 决策项 / 用户拍板 / 影响范围 / 闭环证据 / 相关 ADR
- 关联 R 编号:每篇 ADR 必须链回对应 R 编号交付 changelog
- 状态机:`PROPOSED → ACCEPTED → (DEPRECATED | SUPERSEDED)`
- 默认推荐 = 用户未明确拍板时,Agent 给的兜底选项(标注"待用户回执")

## 入口

- **模板:** [[_TEMPLATE]]
- **已落 ADR 列表:** 见下表

## 已落 ADR 登记

| 编号 | 标题 | 状态 | 关联 R | 日期 |
|---|---|---|---|---|
| ADR-0001 | CI/CD 默认推荐:不引入 CD + lint | ACCEPTED | R62.1 → R63.1 → R64.1 | 2026-10-06 |
| ADR-0002 | 后端技术栈锁定 Spring Boot 3.5.16 + Erupt 2.3.0 + MySQL 8 | ACCEPTED | R1-R10 | 2026-09-15 |
| ADR-0003 | 部署拓扑:单机无 Docker + nginx + 阿里云 RDS | ACCEPTED | R5 | 2026-09-20 |
| ADR-0004 | 凭据不入 git,改走 .env + 外部托管 | ACCEPTED | R5 | 2026-09-20 |
| ADR-0005 | 端口固定 7777 / H5 base 固定 /nong/ | ACCEPTED | R1-R5 | 2026-09-15 |
| ADR-0006 | git push 不自动,等用户拍板"先push" | ACCEPTED | R45-R71 | 2026-10-01 |
| ADR-0007 | 3 仓独立 commit 不互推:server/develop、uniapp+docs/main | ACCEPTED | R45-R71 | 2026-10-01 |
| ADR-0008 | 慢 SQL 监控走 starter 模块统一埋点 | ACCEPTED | R93 | 2026-10-06 |
| ADR-0009 | Tomcat 线程池走 starter 集中配置 | ACCEPTED | R94 | 2026-10-06 |
| ADR-0010 | 灰度试水时间窗:10 分钟 → 30 分钟 | PROPOSED | R80.1 | 2026-10-06 |

## 历史决策来源(回填候选)

- R62.1 — CI 现状盘点(决策候选清单)
- R63.1 — CI 默认推荐落地
- R64.1 — R63.1 决策拍板回执
- R71 — 二期收官决策
- R179(MEMORY 提及的 docs 仓 commit fb6e43f) — 首次实战应用

## 怎么写新 ADR

1. 复制 [[_TEMPLATE]] 到 `ADR-NNNN-<slug>.md`
2. 填齐 6 段,NNNN 取下一个顺序号
3. 在本文档"已落 ADR 登记"表加一行
4. 在对应 R 编号的 changelog 里 `## 相关 ADR` 段加回链
