---
type: kanban-task
kanban_id: t_68b88eb3
status: done
assignee: qingmang
created: 2026-12-06 15:52 by user
completed: 2026-12-06 21:31
tags: ['kanban', 'qingmang', 'done']
synced_at: 2026-12-06T21:38:46
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_68b88eb3
parents: "t_7ebe804f"
children: "t_251f6a11"
---

# C3 监测只到公告级 diff（缺条文级）

**任务 ID**: `t_68b88eb3`  
**状态**: `done`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 15:52 by user  
**完成时间**: 2026-12-06 21:31  

## 子任务

- `[[t_251f6a11]]`

## 父任务

- `[[t_7ebe804f]]`

## 任务描述

详见 docs/unfinished-features-2026-12-06.md 对应条目（C3）。取证：2026-12-05 生产 API 实测 + 仓库文件 + 本地代码检索。

Latest summary:
C3 条文级 diff 已实现并提交（52c6d4f，12 文件/+1932 行，本地未 push）：领域层切分+三趟对齐（renumbered 单列，避免中间插一条导致后面全部误报）、窄端口可选注入、D1 仓储（先写新再清旧）、只增不改的 migration、composition-root 降级接线。真 SQL 端到端 7 项全绿 + 独立复核 41 改数字/97 删除用例零漏报，提交树隔离实跑 61/61。复核中修掉 3 个问题（仓储测试 fake 非泛型致提交树 typecheck 报 TS2322、独立复核测试绝对路径致 CI ENOENT、4 个调试脚本清出仓库）。真正剩下的缺口是「只写不读」—— regulation_release_diffs 无任何 API 暴露，人还看不到「哪一条变了」，已派卡 t_251f6a11。生产 D1 未跑 migration（token 缺失）；未 push（push 即生产部署）。

Comments (2):
  [2026-12-06 15:53] qingmang: BLOCKED: 需条文级 diff 设计
  [2026-12-06 21:30] qingmang: ## C3 完成 —— 但结论与卡片原述不同，且我在共享文件上制造过一次污染（已修正）

### 1. 结论修正：不是「未做」，是「写了但没人能看见」

卡片原述「`fingerprint(release.body)` 全文哈希，只能判 `unchanged`/`revised`；条文级未做」——**前半句成立，后半句已被推翻**。

工作区里已有一套完整实现（并发 agent 产出，未提交）。我不采信其自述，做了独立复核后提交：**commit `52c6d4f`**，12 文件 / +1932 行，**本地未 push**。

### 2. 真正剩下的缺口：没有读端点

`regulation_release_diffs` **只写不读** —— `monitoring.routes.ts` 实读 0 处 diff handler，`router.ts` 无对应路由。

条文级 diff 的价值是「把读全文降成读一条」。现在数据落库了，人还是拿不到 → **业务价值未兑现**。已派卡 `t_251f6a11`。

### 3. 复核中我修掉的 3 个问题

| 问题 | 后果 | 修法 |
|---|---|---|
| 仓储测试 fake 的 `all()`/`first()` 非泛型 | **提交树 typecheck 报 TS2322**（工作区因混着别人的改动看不出来） | 改泛型签名 |
| 独立复核测试用绝对路径读 fixture | CI / 他人机器 ENOENT | 改相对路径 |
| 4 个 `__c3_debug*` / `__c3_fixcheck` 定位脚本 | 一次性脚本进仓库 | 已删 |

### 4. ⚠️ hotspot: `composition-root.ts` —— 我污染过一次，已修正

**经过**：我用 `git commit --only` 提交，但 `--only` 从**工作区**取文件内容，把并发 agent 的 B5（calendar）/ A3（limits）接线一并带走（提交版 40 行，我只想提交 10 行）。这正是 C6 卡踩过的坑的变体——`--only` 不是外科手术刀。

**修法**：`git hash-object -w` + `git update-index --cacheinfo` 把 C3-only blob 换进 index，再 `--amend`。核对结果：

- 提交版 `D1CalendarRepository`/`D1LimitsRepository` = **0 处**（纯 C3）
- 工作区别人的在途改动 = **4 处完整保留**（`wt-backup.ts` 另存了一份）

**给下一张卡的规则**：`--only` 会连带工作区内容，**不是**选择性提交的正确工具。共享文件上只能用 `hash-object` + `update-index`，且提交后必须 `git show HEAD -- <file>` 回读核对。

### 5. 验证（全部在提交树隔离实跑，非工作区）

工作区混着并发 agent 改动，typecheck 绿不代表提交树绿。所以我用 `git archive HEAD | tar -x` 展开纯净树再跑：

- **C3 42 tests 全绿**（domain 22 + 独立复核 9 + 用例接线 6 + 仓储 5）+ 架构门禁 19/19 = **61/61**
- **提交树 typecheck 零新增错误**。剩 1 个 `calendar.routes.ts` 错误——我单独展开 **HEAD 纯树**对照确认：B5 的 `f6963fe` 提交自述「composition-root / router 的 calendar 接线未随本 commit 提交」，HEAD 本身就有这错，**不是 C3 引入**
- **真 SQL 端到端**（`scratch/c3-e2e-real-sql.ts`：node:sqlite + 真 migration SQL + 真仓储 + 真用例）7 项全绿：
  - 首次只建基线零谎报 / 未变不重写（写放大防护）/ **改一个数字精确落到 1 条 modified**（第1083号「推荐添加量 4%→5%」，before/after 摘录逐字对得上）/ 旧基线已清 / 幂等 / 表不存在时公告级照常
- **独立复核零漏报**：41 个逐条改数字用例 + 97 个逐条删除用例

独立复核还推翻了我方算子自己的 2 个 bug（单空格→双空格恰好命中实现方的边界锚，等于制造新段落；尾部追加断言口径错），已改正——**实现方对这两处的判定是对的，错的是我的算子**。

### 6. 未做 / 需拍板

- **读端点** → 已派 `t_251f6a11`
- **生产 D1 未跑 `migrate_monitoring_article_diff.sql`**（写权限 token 缺失）→ 不跑不会打挂生产（接线是可选能力，仓储抛错只记 error、公告级照常），但拿不到「哪一条变了」
- **未 push**（push 触发 deploy.yml = 生产部署，须人工拍板）

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
