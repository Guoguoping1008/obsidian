---
type: kanban-task
kanban_id: t_aa56960d
status: running
assignee: qingmang
created: 2026-12-06 21:17 by qingmang
completed: 
tags: ['kanban', 'qingmang', 'running']
synced_at: 2026-12-06T21:37:35
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_aa56960d
parents: "t_9ec90aeb"
---

# B2-T7 其余 25 处 &lt;table&gt; 未闭合重 OCR（9 部文档）—— 静默召回缺口

**任务 ID**: `t_aa56960d`  
**状态**: `running`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 21:17 by qingmang  

## 父任务

- `[[t_9ec90aeb]]`

## 任务描述

## 问题

全语料 **25 处** `<table>` 未闭合，涉 **9 部**文档（250号 已在 t_9ec90aeb 清零）。未闭合 → 抽取器 `parse_tables()` 用 `<table>…</table>` 匹配不到，整页**静默丢弃且零告警**，是系统性召回缺口。

实测分布（独立扫 `data/index/minimax/articles.json`，2026-12-06，不依赖抽取器）：

| 文档 | 未闭合 article 数 |
|---|---|
| 86_饲料中风险物质的目标物筛查与确认_液相色谱-高分辨质谱法 | 16 |
| 46_饲料添加剂安全使用规范 | 2 |
| 44_饲料原料目录 | 1 |
| 05_关于确定25家有能力承担饲料和饲料添加剂有效性试验机构… | 1 |
| 14_植物提取物类饲料添加剂申报指南 | 1 |
| 27_关于单一饲料生产许可申报材料要求的公告 | 1 |
| 59_农业农村部关于印发饲料质量安全监督抽查检测工作要求… | 1 |
| 116_国家食品药品监督管理局办公室关于印发餐饮服务环节"瘦肉精"… | 1 |
| 126_农业农村部办公厅关于开展"瘦肉精"专项整治行动的通知 | 1 |

## 决策（已定，子卡勿重选）

1. 先按文档批量重 OCR 源图（`Images/02制度文件/*.jpg`），失败再人工补录；**每页必须留证据链**（源图裁图逐字比对 + 原件/官方页面核对），补录页在 md 头部写 `<!-- reocr: … -->` 说明
2. 索引刷新**禁止用全量 `ingest_minimax.py` 覆盖仓库索引**（并发 agent 常有未提交改动）—— 用 scratch 全量产物作事实源，只移植目标文档条目并重排 `_ord`，写回后用 `git show HEAD:data/index/minimax/articles.json` 逐条核验「仅目标文档变化」
3. ⚠️ `46_饲料添加剂安全使用规范`（0325/0329/0331/0332/0333.md）当前有并发 agent 的**未提交改动**，动之前先认领归属，别把别人的中间态扫进索引

## 验收标准

1. 9 部文档的 `<table>` 全部闭合
2. 独立扫 `articles.json`：未闭合 article 数 = **0**
3. 重跑 `python build/export/extract_prohibition_rules.py`（exit 0、`corpus_gaps` 空）+ `python build/export/verify_b2.py`（0 FAIL）
4. 不灌库、不提升 `review_status`、不 push

## 边界

- 只动这 9 部文档的语料 + 对应索引条目；不改抽取器逻辑、不灌库、不 push
- 参考：`docs/b2-prohibition-extraction-2026-12-06.md` §五 T7

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
