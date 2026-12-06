---
type: kanban-task
kanban_id: t_7f0859a2
status: running
assignee: qingmang
created: 2026-12-06 15:52 by user
completed: 
tags: ['kanban', 'qingmang', 'running']
synced_at: 2026-12-06T17:09:35
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_7f0859a2
parents: "t_7ebe804f"
---

# E2 补 effective_date 与 doc_number 抽取

**任务 ID**: `t_7f0859a2`  
**状态**: `running`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 15:52 by user  

## 父任务

- `[[t_7ebe804f]]`

## 任务描述

详见 docs/unfinished-features-2026-12-06.md 对应条目（E2）。取证：2026-12-05 生产 API 实测 + 仓库文件 + 本地代码检索。

Comments (2):
  [2026-12-06 15:55] qingmang: 已派发子任务执行（deleg_61bf0c8c，模型 minimax-m2.7，2026-12-06）。约束：不得 git 写操作、不得写生产、不得改既有文件（E1 除外其指定的 0953.md）、必须真跑验证并回读。结果回来后由 minimax-m4 独立复核，通过后本卡才 complete。
  [2026-12-06 17:02] qingmang: 父会话复核（任务因 minimax-m2.7 HTTP 429 Token Plan 限流标记 failed，但产物已落盘）：doc_dates_v2.json 196 条记录，real_documents 177（跳过 19 个目录/封面伪文档）；doc_number 165/177（基线 53）、effective_date 148/177（基线 0）、publish_date 146。三个问题需拍板：① 78 条 effective_date 为 low 置信度，basis 是『公告类未写具体日期，以文末落款成文日期回填』——成文日期不等于生效日，属语义冒充，不能直接当 effective_date 用；② 48 条缺失未标注原因（任务要求第 4 项未满足）；③ 与 documents.json 现有 doc_number 冲突 18 部，抽查显示现有值是脏数据（如『日中华人民共和国农业部令2017年第8号』），抽取值更干净。

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
