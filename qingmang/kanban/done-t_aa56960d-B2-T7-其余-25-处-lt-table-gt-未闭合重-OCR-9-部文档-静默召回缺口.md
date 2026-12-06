---
type: kanban-task
kanban_id: t_aa56960d
status: done
assignee: qingmang
created: 2026-12-06 21:17 by qingmang
completed: 2026-12-06 22:37
tags: ['kanban', 'qingmang', 'done']
synced_at: 2026-12-06T22:58:47
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_aa56960d
parents: "t_9ec90aeb"
children: "t_fdcea625"
---

# B2-T7 其余 25 处 &lt;table&gt; 未闭合重 OCR（9 部文档）—— 静默召回缺口

**任务 ID**: `t_aa56960d`  
**状态**: `done`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 21:17 by qingmang  
**完成时间**: 2026-12-06 22:37  

## 子任务

- `[[t_fdcea625]]`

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

Latest summary:
根因不是 OCR 丢表，是索引器 split_long_text 在 3000 字符处切断表格：前片缺 </table> 被 parse_tables 静默丢弃，后片成连 <table> 都没有的孤儿片段（卡片只数未闭合，漏了这 26 条）。改切分器为表格感知 + 重录 0036.md（表头幻觉/缺 2 行/幻觉循环）+ 核验 attempt 1 遗留的 27_ 0186/0187。独立扫全语料未闭合 23→0、孤儿片段 26→0，抽取器 exit 0 且 corpus_gaps 空，verify_b2 0 FAIL/0 WARN。提交 424097d 本地未 push；另派 t_fdcea625 收 05号附件2 剩余 3 页错录。

Comments (1):
  [2026-12-06 22:16] qingmang: ## 根因判定：卡片前提不成立 —— 不是 OCR 丢表，是索引器切分截断

独立扫 `articles.json`（3158 条）+ 回读 8 个源 md 后，**23 处未闭合里 22 处是 `ingest_minimax.py` 的 `split_long_text()` 在 3000 字符处切断表格造成的**，源图/源 md 的表格完好无损：

- 证据 1：22 条未闭合 article 的 `len(text)` 全部落在 **2831–2999**，贴着 `MAX_CHUNK_CHARS = 3000`（`build/export/ingest_minimax.py:192`）
- 证据 2：同 doc 下一条 article 的开头是 `<td>…` / `<tr>…` —— 即表格被拦腰切断后的**续片**
- 证据 3：8 个源 md（0030/0101/0178/0250/0425/0530/0624/0649）本身 `<table>` 与 `</table>` **计数相等**，无源级损坏

### 卡片漏掉的第二个缺口（更严重）
只看「`<table>` 多于 `</table>`」会漏掉**续片**：26 条 article 有 `<td>`/`<tr>` 但完全没有 `<table>` 包裹（86号 16 / 126号 6 / 116号 3 / 05号 1）。这些同样被 `parse_tables()` 静默丢弃，且**连告警都不触发**。真实缺口 = 23 未闭合 + 26 孤儿片段 = **49 条**。

### 第 23 处是第三种病灶（唯一真源级损坏）
`27_ 公告__a015_s02`（len 1427，未贴 3000）：OCR 模型把**自述文本**写进了页面 —— 正文开头是「1. 使用 \`<table border="1">\` 包裹表格 / 2. 每个表格都有正确的标题行…」这类元叙述，其中的字面量 `<table border="1">` 被解析器当成真表格开标签。这页需要清元文本，不是重 OCR。

### 46_ 已由并发卡还清
`46_饲料添加剂安全使用规范` 的 2 处已不在扫描结果里 —— t_f301916a 提交 f23baa3 + 07f94e0 重建索引时已解决。实际剩余 **23 处 / 8 部文档**。

### 归属认领
`27_` 的 0186.md / 0187.md 有未提交改动（补空白表单行数 + 表5 colspan 7→8 + `<!-- reocr: -->` 证据注释），与本卡决策 1 的写法一致，判断为**本卡 attempt 1 被中断（exit 130）时的遗留**。我先核验其内容与源图是否对得上，确认后再决定纳入，不盲目把中间态扫进索引。

### 计划调整（不重选决策，只换实现手段）
决策 1 说「先重 OCR 源图」——对 22/23 处**重 OCR 无效**，源图本来就没坏。改为：修 `split_long_text()` 使其不在 `<table>…</table>` 内部下刀（表内切点回退到表尾），再按决策 2 的方式（全量产物作事实源 + 只移植目标文档条目）刷索引。

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
