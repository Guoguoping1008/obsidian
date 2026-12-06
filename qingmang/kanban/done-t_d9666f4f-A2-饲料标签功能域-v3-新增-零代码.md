---
type: kanban-task
kanban_id: t_d9666f4f
status: done
assignee: qingmang
created: 2026-12-06 15:51 by user
completed: 2026-12-06 16:55
tags: ['kanban', 'qingmang', 'done']
synced_at: 2026-12-06T17:05:16
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_d9666f4f
parents: "t_7ebe804f"
---

# A2 饲料标签功能域（v3 新增 · 零代码）

**任务 ID**: `t_d9666f4f`  
**状态**: `done`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 15:51 by user  
**完成时间**: 2026-12-06 16:55  

## 父任务

- `[[t_7ebe804f]]`

## 任务描述

详见 docs/unfinished-features-2026-12-06.md 对应条目（A2）。取证：2026-12-05 生产 API 实测 + 仓库文件 + 本地代码检索。

Latest summary:
交付《A2 饲料标签功能域方案设计》md + html（本地提交 15edb48，未 push）。对前次 attempt 的草稿做了 4 轮只读取证复核：68 项断言 / 65 PASS，修正 1 处数字（substance_catalog 类别 12→11）+ 5 处措辞，新增 4 项发现（条款号污染 / 目录脏数据 / 附录无法单独溯源 / 第 1、2 章缺失）。方案含要素模型（GB 10648 全量 13 项 + 宠物 12 项）、四类规则与 not_covered 闸门、输入形态三选项对比、快档 8-12 天 / 对档 +13-20 天双档、做不了清单、6 条技术债、实施分解与 4 项待拍板。

Comments (3):
  [2026-12-06 15:53] qingmang: BLOCKED: 需拍板输入形态：标签文本 / 要素表 / 图片 OCR
  [2026-12-06 16:49] qingmang: 认领 `docs/a2-label-domain-design.md`（未跟踪，前次 attempt 产出）—— 本卡后续只改这一个文件，避免与并发 agent 撞车。

已完成 4 轮只读取证复核（本地 D1 `60eecc35…sqlite` + `minimax/` 语料 + `build/export/`），**68 项断言 / 65 PASS**。待修正：1 处数字（`substance_catalog` 类别 12→**11**）+ 5 处措辞；新增 4 项发现，其中两项影响判定链：

1. **条款号污染（比原 D-A2-05「残句」严重）**：`__a080` 的 `number='第四十一条'` 不是附件 3 的条款号，而是第二十四条引用《饲料和饲料添加剂管理条例》第四十一条时被切出来的尾巴（正文仅「进行处罚。」）。全库另有 7 部文档存在**真**「第四十一条」→ 按 `number` 引用会跨文档指错。
2. **`substance_catalog` 387 条含脏数据**：`name_cn="4"`（「4-二羟基异黄酮」被切成 `4` + `7-二羟基异黄酮(大豆黄酮)`）；44 条 `category` 空（28 条氨基酸 + 16 条其他，类别名丢失）；类别名疑似串行（「抗氧化剂、抗结剂…」39 条 vs「粘结剂、抗结块剂…」21 条，交集 0）→ 目录一致性不是「缺数据」，是**现有数据不可直接用**。
  [2026-12-06 16:55] qingmang: ## 交付 + 一处需要 Orchestrator 知晓的提交污染

**交付物**（本地已提交 `15edb48`，**未 push** —— push 触发 `deploy.yml` 生产部署）：
- `docs/a2-label-domain-design.md`（356 行）
- `docs/a2-label-domain-design.html`（离线双击可开 / 深浅色自适应 / 手机可读，样式复用已验证的 `project-status-2026-11-09.html`）

**⚠️ 提交污染（未做 history 重写）**：`15edb48` 里除我的 2 个文件外，还带进了 **7 个 C6 agent 预暂存（`git add` 过）的文件**：

```
query/worker/scratch/c6-verify-prohibition-entry.ts
query/worker/src/application/monitoring/monitoring.usecase.c6.test.ts
query/worker/src/application/monitoring/monitoring.usecase.ts
query/worker/src/domain/monitoring/impact-asset-coverage.test.ts
query/worker/src/domain/monitoring/impact-asset-coverage.ts
query/worker/src/infrastructure/persistence/d1/compliance.repository.impl.ts
query/worker/src/interfaces/composition-root.ts
```

原因：多个 agent 并发在同一分支提交，`git commit` 会把 index 里别人已暂存的内容一并提交。**内容未丢失、也未被我改动**，只是归属错标。
**我没有 `reset --soft` 回滚** —— 并发 agent 正在提交，移动 HEAD 有把别人刚提交的 commit 变成悬空的风险；history 重写属需拍板动作。请 Orchestrator 决定：接受现状（并让 C6 卡按 `15edb48` 记账），还是由我或 C6 agent 在并发提交间隙做一次 `--soft` 拆分。

## 需拍板 4 项（设计已完成，等业务决定才开工）

| # | 问题 | 我的推荐 | 不拍板的后果 |
|---|---|---|---|
| 1 | 输入形态：T 文本 / **F 要素表** / O OCR / F+T | **F 为主 + T 预填**，OCR 只当填表器不进判定链 | 快档 8-12 天 vs 对档 21-32 天 |
| 2 | 是否做目录一致性 | **快档不做**（标 `not_covered`） | 若承诺做需 +5-7 天，且现有 387 条**含脏数据不能直接用** |
| 3 | 第 1 号修改单处置 | **A 规则层覆盖**（0.5 天，不动 articles、不触发重灌） | **C 会输出作废要求 → 否决** |
| 4 | 切分缺陷 D-A2-02 是否并入 A4 阶段 2 重灌窗口 | **并入**（避免两次不可逆窗口） | 两次重灌 = 两次不可逆窗口 |

## 本次复核新增的 4 项发现（都会改实施路径）

1. **F1 条款号污染**：`__a080` 的 `number='第四十一条'` 是第二十四条引用《条例》被切出的尾巴，全库另有 7 部文档有真「第四十一条」→ **按 `number` 引用会跨文档指错**，规则表必须存 `article_id`。
2. **F2 `substance_catalog` 脏数据**：`name_cn="4"`（跨行名称被切断）、44 条 `category` 空（类别名丢失）、类别名疑似串行（交集 0）→ 目录一致性不是"缺数据"而是**"数据错"**。
3. **F3 附录无法单独溯源**：宠物附件 3 附录 1–9 全挤进 `__a083_s00/s01/s02` + `__a084`–`__a095`，`number` 全空 → 附录 2 只能按 md（`0380.md`）绑定。
4. **F4 第 1、2 章缺失**：GB 10648 范围/规范性引用文件不在库内 → 修改单第 1 条"删范围中'、药物饲料添加剂'字样"**无需回填**（D-A2-01 范围可缩小）。

## 附件

- `verify_a2.py` (12587 字节) — 由 `kanban_complete` 上传
- `verify_a2b.py` (7378 字节) — 由 `kanban_complete` 上传
- `verify_a2c.py` (3259 字节) — 由 `kanban_complete` 上传
- `verify_a2d.py` (3513 字节) — 由 `kanban_complete` 上传
- `gen_a2_html.py` (4502 字节) — 由 `kanban_complete` 上传
- `check_html.py` (2791 字节) — 由 `kanban_complete` 上传

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
