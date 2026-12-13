---
type: profile-snapshot
section: kanban-stats
company: qingmang
created: 2026-12-13T23:05:21
source: "hermes kanban list"
tags: [meta, profile, kanban]
---

# 青芒(qingmang) · Kanban 任务状态

> 实时快照(从 `hermes kanban list` 拉取)。

## 状态汇总

| 状态 | 数量 |
|---|---|
| `ready` | 0 |
| `running` | 0 |
| `todo` | 1 |
| `blocked` | 5 |
| `review` | 2 |
| `done` | 29 |
| **总计** | **37** |

## 进行中任务

### todo

- `t_f275849f` (qingmang @ siliao) —— eval_citation_accuracy.py --update-baseline 缺失败守卫 —— API 挂时静默写坏基线且 error=None

### blocked

- `t_1babd3f1` (qingmang @ siliao) —— A3 后续 · 四元关联库 + 按化合物查询入口 + 判定打通（161 条限量灌库）
- `t_0ff6f5a6` (qingmang @ siliao) —— A4 版本底座 ADR-007 阶段 2（重灌 D1 · 不可逆）
- `t_987863ca` (qingmang @ siliao) —— C2 监测无推送通道
- `t_c8994dd1` (qingmang @ siliao) —— D1 推送 8 个未 push commit 到生产
- `t_9201c760` (qingmang @ siliao) —— 灌库后重跑引用准确率基线 —— citation_accuracy_baseline.json 记录的是旧索引 article_id

### review

- `t_a7bbce59` (qingmang @ siliao) —— B1 37 条规则人工校核（等人）
- `t_f8b05a17` (qingmang @ siliao) —— B5 合规日历（标准生效日）

## 已完成任务

- `t_aaf76b60` (qingmang @ default) —— [玄穹→青芒] 为玄穹独立站设计 RAG 知识库架构(顾问任务)
- `t_e9e081ac` (qingmang @ default) —— RAG 智能客服架构
- `t_847af454` (qingmang:orchestrator @ default) —— Verify swarm outputs
- `t_f301916a` (qingmang @ siliao) —— E4 前置 · 《饲料添加剂安全使用规范》13 张表 OCR 修复（硫酸铜限量丢失）
- `t_e0b33d69` (qingmang @ siliao) —— B2-T2 匹配层扩别名/类目 + 整串物质名拆分 —— 灌库前置
- `t_9ec90aeb` (qingmang @ siliao) —— B2-T1 250号清单 9 项缺失 —— 重 OCR 0359.jpg 或人工补录
- `t_aa56960d` (qingmang @ siliao) —— B2-T7 其余 25 处 &lt;table&gt; 未闭合重 OCR（9 部文档）—— 静默召回缺口
- `t_7a4b59f0` (qingmang @ siliao) —— eval_citation_accuracy.py --update-baseline 缺失败守卫 —— API 挂时静默写坏基线且 error=None（t_f275849f 的可执行替代）
- `t_7ebe804f` (qingmang @ siliao) —— siliao 未完成功能清单 17 项（2026-12-06 实测）
- `t_fa5c760a` (qingmang @ siliao) —— A1 政策答疑与办理流程功能域（v3 新增 · 零代码）
- `t_d9666f4f` (qingmang @ siliao) —— A2 饲料标签功能域（v3 新增 · 零代码）
- `t_6d4bd873` (qingmang @ siliao) —— A3 化合物检测与标准功能域 —— GB 13078 限量结构化抽取器
- `t_3a124b97` (qingmang @ siliao) —— B2 禁用规则抽取 prohibition
- `t_e2b7d3d8` (qingmang @ siliao) —— B3 组合与条件规则抽取
- `t_e48bd01d` (qingmang @ siliao) —— B4 C2 配方批量审查
- `t_94774713` (qingmang @ siliao) —— B6 领域标记 domain 字段
- `t_ebe99437` (qingmang @ siliao) —— B7 版本追溯 status 与 supersedes
- `t_15cd795b` (qingmang @ siliao) —— C1 监测事件无消费者（ingestRelease 未开）
- `t_68b88eb3` (qingmang @ siliao) —— C3 监测只到公告级 diff（缺条文级）
- `t_b93f4cc0` (qingmang @ siliao) —— C4 监测关键词表需人工维护

...还有 9 个

## 相关

- `[[qingmang]]`
- `[[qingmang-orchestrator]]`
- [[Kanban 系统]]
