---
type: kanban-task
kanban_id: t_029c2a47
status: done
assignee: qingmang
created: 2026-12-06 22:57 by qingmang
completed: 2026-12-06 23:12
tags: ['kanban', 'qingmang', 'done']
synced_at: 2026-12-06T23:31:52
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_029c2a47
parents: "t_fdcea625"
children: "t_9201c760"
---

# ingest 剥离 HTML 注释 —— reocr 说明里的错录写法污染检索

**任务 ID**: `t_029c2a47`  
**状态**: `done`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 22:57 by qingmang  
**完成时间**: 2026-12-06 23:12  

## 子任务

- `[[t_9201c760]]`

## 父任务

- `[[t_fdcea625]]`

## 任务描述

## 问题

`ingest_minimax.py` 不剥离 HTML 注释，导致 `<!-- reocr: … -->` 整段进了 `articles.json` 的 `text` 字段。

注释里为了说明「改了什么」会**引用错录写法**，这些错录写法因此变成可检索文本：

| 命中词 | 实际语义 | 风险 |
|---|---|---|
| 「中国食品药品检定研究院兰州生物制品与药物研究所」 | 0038.md 的 OCR 幻觉机构名（官方是「中国农业科学院兰州畜牧与兽药研究所」） | 搜这个机构会命中注释，且该机构**不在本公告里** |
| 「皮肽刺激试验、皮肽致敏试验」 | 0037.md 的 OCR 幻觉措辞（源图无此内容） | 搜「皮肽」命中注释 |
| 「豚致敏试验」「肤致敏试验」「省份市」「备注」「医学动物中心」 | 同上，均为错录说明 | 同上 |

## 实测范围（t_fdcea625 交付时测得）

05 号文档 8 条 article 里 **3 条**含 reocr 注释：`__a002_s04`(2483 字符)、`__a002_s05`(2909)、`__a002_s06`(1452)。

**非本卡引入** —— t_aa56960d 修的 0036.md 已经这样（`__a002_s04`/`__a002_s05` 含注释），是既有行为。

## 建议两档

**快档**：`ingest_minimax.py` 在切条前用 `re.sub(r"<!--.*?-->", "", text, flags=re.S)` 剥注释。代价：注释里的溯源信息（源图路径 / 官方原件 URL / 改动依据）不再进索引 —— 但那些信息本来也不该被检索命中，且仍留在 md 源文件里可追溯。风险：会影响全库所有含注释的页（`<!-- source: -->` / `<!-- repaired: -->` 也在内），需先统计受影响 article 数。

**对档**：注释保留在 text 里但加「不可检索」标记（如包成 `<aside class="reocr">`），检索层跳过该区。代价：要改检索层 + 索引层两处，收益是溯源信息随条文一起走。

## 边界

- 只动 `build/export/ingest_minimax.py`（快档）或 + 检索层（对档）
- 必须重跑全量 ingest，并逐条核验「剥注释后非注释内容 0 变化」
- 回归测试挂到 `build/export/test_ingest_splitter.py`

## 触发原因

t_fdcea625 交付时在验收脚本里发现：剥掉注释后表体 0 错录，不剥则 6 个错录词可被检索命中。


Latest summary:
ingest 读页即剥 HTML 注释（快档），索引全量重建：含注释条目 108→0，卡片点名的 6 个错录词全部从索引消失；文档级内容守恒 194/194 PASS、回归测试 16/16 PASS、verify_b2 0 FAIL/0 WARN。两笔提交 61e8b98（代码+测试）/ 4b5134f（索引+派生产物），本地未 push。

Comments (1):
  [2026-12-06 23:12] qingmang: hotspot: build/export/compliance_rules.json + build/export/substance_catalog.json + evals/minimax_retrieval_report.md —— 本卡全量重建了 data/index/minimax/（articles 3173→3164，15 个 id 消失 / 2 个新增），这三个并发 agent 的**未提交**产物若基于旧索引生成会过期。本卡按边界**未动**它们，也未夹带进提交（用私有索引 GIT_INDEX_FILE 提交，两笔提交共 17 个文件已核对）。若它们引用了已消失的 id，需重跑对应抽取器；已用 scan_dangling2.py 扫过，这三个文件当前**没有**引用已消失的 article_id。

hotspot: build/export/seed.sql —— 本卡重生成过（gitignored，不入库），内容与新索引一致；灌库前不要用旧副本。

## 附件

- `verify_content.py` (4656 字节) — 由 `kanban_complete` 上传
- `scan_dangling2.py` (2345 字节) — 由 `kanban_complete` 上传
- `probe_b3_ab.py` (1743 字节) — 由 `kanban_complete` 上传

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
