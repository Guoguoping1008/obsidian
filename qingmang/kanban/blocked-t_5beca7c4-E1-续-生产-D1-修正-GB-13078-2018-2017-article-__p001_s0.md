---
type: kanban-task
kanban_id: t_5beca7c4
status: blocked
assignee: assistant
created: 2026-12-06 16:51 by qingmang
completed: 
tags: ['kanban', 'assistant', 'blocked']
synced_at: 2026-12-28T04:20:20
parents: "t_c24d9f25"
---

# E1 续：生产 D1 修正 GB 13078—2018 → 2017（article __p001_s01，含 R2 + 向量重算）

**任务 ID**: `t_5beca7c4`  
**状态**: `blocked`  
**负责人**: `[[assistant]]`  
**创建时间**: 2026-12-06 16:51 by qingmang  

## 父任务

- `[[t_c24d9f25]]`

## 任务描述

## 背景（E1 复核发现，非原文档结论）

E1 原结论「生产 D1 已是 2017，不是生产数据缺陷」**只对 `__p001_s00` 成立**。
2026-12-06 本次实测（经 Pages 代理 `https://siliao-web.pages.dev/api/article/<urlencoded id>`，HTTP 200）：

| article | body 片段 | 判定 |
|---|---|---|
| `04标准及标准目录_02_饲料卫生标准_02_饲料卫生标准__p001_s00` | `# 饲料卫生标准\n\n# GB 13078—2017\n\n前言…` | ✅ 正确（来自 0949.md） |
| `04标准及标准目录_02_饲料卫生标准_02_饲料卫生标准__p001_s01` | `…前言续…\n\n# 饲料卫生标准\n\nGB 13078—2018\n\n## 1 范围` | ❌ **2018，错误** |

错误来源：commit `43568c2`（nongshi-cto，2026-10-25 20:55「ocr: 重生成 0953 饲料卫生标准首页」）把 0953.md 页眉标准号 OCR 成 2018；该 md 已被灌进生产的 s01。
书内 4 处独立佐证正确值是 **2017**：0949.md（`# GB 13078—2017` + 前言「本标准代替 GB 13078—2001…」）、0984.md（标准目录表 `<td>GB 13078—2017</td>`）、001目录/00010.md、02制度文件/0440.md（判定依据「按照《饲料卫生标准》（GB 13078—2017）判定」）。

## 本地侧已完成（commit `6ad7f9c`，未 push）

- `minimax/04标准及标准目录/02_饲料卫生标准/0953.md`：2018 → 2017
- `data/index/minimax/{articles,chapters,search-corpus}.json`：s01 副本同步（防止用旧索引重灌回退）
- 未跟踪产物同步（未提交）：`data/index/minimax/articles/…__p001_s01__3299eef7.md`、`data/index/minimax/chapters/…__section__98b4ac55.md`、`build/export/seed.sql`（2 处）
- 全仓复扫（36792 文件）：语料侧 `GB 13078—2018` 已 0 命中；剩余 8 文件命中均为描述性文字/临时脚本/eval 缓存（`docs/unfinished-features-2026-12-06.md|html`、`_fix_0953.py`、`_fix_0956_0959.py`、`evals/articles_cache.json`、3 份合同冲突清单 html），不需改

## 待办（本卡范围，需人拍板后执行）

生产 D1 一条 article 修正 + 两处副本同步。SQL 已写好但**未执行**，全文见下（也可从 scratch 取：`C:/Users/Administrator/AppData/Local/hermes/profiles/qingmang/cache/scratch/e1_prod_fix_s01.sql`）。

```sql
-- 0) 取证
SELECT article_id, substr(body, 1, 200) FROM articles
WHERE article_id = '04标准及标准目录_02_饲料卫生标准_02_饲料卫生标准__p001_s01';
SELECT COUNT(*) FROM articles WHERE body LIKE '%GB 13078—2018%';   -- 期望 1

-- 1) 正文
UPDATE articles SET body = replace(body, 'GB 13078—2018', 'GB 13078—2017')
WHERE article_id = '04标准及标准目录_02_饲料卫生标准_02_饲料卫生标准__p001_s01';

-- 2) FTS（若 articles_fts 是 FTS5 external content 表，UPDATE 会报错 → DELETE+INSERT 或 rebuild）
UPDATE articles_fts SET text = replace(text, 'GB 13078—2018', 'GB 13078—2017')
WHERE article_id = '04标准及标准目录_02_饲料卫生标准_02_饲料卫生标准__p001_s01';

-- 3) 验证
SELECT substr(body, instr(body,'GB 13078'), 16) FROM articles
WHERE article_id = '04标准及标准目录_02_饲料卫生标准_02_饲料卫生标准__p001_s01';  -- 期望 GB 13078—2017
SELECT COUNT(*) FROM articles WHERE body LIKE '%GB 13078—2018%';                   -- 期望 0
```

SQL 之外还有两处同一 article 的副本：
1. **R2 对象** `d260983a6c2/articles/04标准及标准目录_02_饲料卫生标准_02_饲料卫生标准__p001_s01__3299eef7.md` → 用本地已修正副本覆盖上传
2. **向量**：article 带 `vector_id`，body 变更后 bge embedding 需重算并 upsert Vectorize

## 阻塞原因（为什么这张卡是 blocked）

1. **写生产需拍板**：这是生产数据变更（articles + articles_fts + R2 + Vectorize 四处），不可逆性中等（可反向 UPDATE 复原，但向量与 FTS 重建有副作用），按硬边界必须人工拍板。
2. **无 D1 写权限 token**：现有 secret `CLOUDFLARE_API_TOKEN` 为最小权限（仅 Workers/Pages），D1 写返 401/403；需另建带 **D1 Edit** 的 API Token（TTL 留空）存为 `CLOUDFLARE_D1_TOKEN`。

## 验收标准

- 生产 `GET /api/article/…__p001_s01` 返回 body 含 `GB 13078—2017`、不含 `2018`
- `SELECT COUNT(*) FROM articles WHERE body LIKE '%GB 13078—2018%'` = 0
- `GET /api/search?q=GB 13078` 命中摘要无 2018
- R2 对象与 Vectorize 已同步（记录 vector_id 与重算批次）
- 变更前后各留一份 body 备份（可回滚）

## 不要做

- 不要 push `deploy/c-b-hybrid`（deploy.yml 为 push 触发，推送即生产部署）
- 不要在本卡内改 `minimax/` 语料或 docs（已由 E1 卡完成）

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
