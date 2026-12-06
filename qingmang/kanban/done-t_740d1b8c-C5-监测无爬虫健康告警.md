---
type: kanban-task
kanban_id: t_740d1b8c
status: done
assignee: qingmang
created: 2026-12-06 15:52 by user
completed: 2026-12-06 21:36
tags: ['kanban', 'qingmang', 'done']
synced_at: 2026-12-06T21:38:56
workspace: scratch @ C:\Users\Administrator\AppData\Local\hermes\kanban\boards\siliao\workspaces\t_740d1b8c
parents: "t_7ebe804f"
---

# C5 监测无爬虫健康告警

**任务 ID**: `t_740d1b8c`  
**状态**: `done`  
**负责人**: `[[qingmang]]`  
**创建时间**: 2026-12-06 15:52 by user  
**完成时间**: 2026-12-06 21:36  

## 父任务

- `[[t_7ebe804f]]`

## 任务描述

详见 docs/unfinished-features-2026-12-06.md 对应条目（C5）。取证：2026-12-05 生产 API 实测 + 仓库文件 + 本地代码检索。

Latest summary:
C5 完成（提交 88551bf，本地未 push）：判定逻辑原本是孤岛——领域层文件早已存在但零测试零接线零端点。补齐 7 类 reason code 判定 + GET /api/monitoring/health（200 健康 / 503 不健康，状态码即语义让外部监控不必解析 JSON）+ 44 测试（每个 reason code 正反两面，锁死漏判与误判）。全量回归 646/646 PASS、tsc 零错误、生产真实数据回放判定健康。遗留：外部监控服务需人工配账号，属运维配置非代码缺口。

Comments (2):
  [2026-12-06 15:53] qingmang: BLOCKED: 需接外部监控告警
  [2026-12-06 21:36] qingmang: ## C5 完成 —— 提交 88551bf（本地，未 push）

**结论与卡片原述不同**：原述「失败只写表 + console.error，没有外部监控在盯」只说了一半。真正的缺口是**判定逻辑是孤岛** —— `crawler-health.service.ts` 早就存在于工作区（16:24 写入），但**零测试、零接线、零端点**，等于没交付。外部监控只能盯它能问的东西，而当时没有任何东西可问。

### 真正危险的不是抓取抛错
Workers 错误日志抓得到抛错。危险的是三种**不抛错的静默失效**：

| 静默失效 | 现在的表现 | 日志级告警能抓到吗 |
|---|---|---|
| ① Cron 根本没跑 | 一条 run 都不新增 | ❌ 无任何日志 |
| ② 站点改版，列表页链接模式失效 | run `status='ok'` 但 `found=0` | ❌ 不抛错 |
| ③ 上次 run 卡在 `running` 永不结束 | 并发闸门**永久拒绝**后续所有抓取 | ❌ 只 console.warn |

③ 最致命：Worker 若在「写了 running」和「写回最终状态」之间被杀（超时/OOM），那行记录永远是 running → 爬虫从此永久停摆，**而且每次都正常返回**。

### 交付
- `domain/monitoring/crawler-health.service.ts` —— 零 I/O 纯函数，7 类 reason code
  - 阈值 **12h**：故意给一次容错（漏 1 次 6~12h 属政府网站抽风常态，告警天天响比不告警更糟）
  - 卡死阈值 **20min**：生产实测单次 12~15s，留足余量避免误判
- `GET /api/monitoring/health` —— **200 健康 / 503 不健康**
  - 状态码即语义：外部监控只看状态码就能告警，不必解析 JSON（配错就等于没监控）
  - 503 响应体仍带完整报告 + 阈值 → 告警消息自解释
- **44 测试**（领域 26 / 路由 18），每个 reason code 都有**正反两面**用例 —— 锁死「漏判」与「误判」两个方向

### 验证（全部实跑）
- 隔离 worktree @52c6d4f：44/44 PASS，router 真实分发可达（返 503 而非 404）
- 落地主分支后复跑：44/44 PASS
- **全量回归 646/646 PASS（49 文件）** —— 零回归
- `tsc --noEmit` 零错误
- 生产真实数据回放：最新 run `run_20261206120013`（95 分钟前，found=5/bodiesOk=5）→ 判定 ok → 端点将返 **200**

### 并发事故与处置（重要）
1. **索引被并发 agent 清空** —— 我构造的精确索引被他们 amend 冲掉，改用独立 worktree 提交后 cherry-pick
2. **误清别人的未提交改动** —— `git checkout --` 清掉 router.ts 时连带清掉了并发 agent 的 calendar/limits 接线（4 处）。**已从备份完整恢复并复跑验证**
3. 全程未 push（本地领先 origin 34 个 commit，push 触发 deploy.yml 生产部署，须人工拍板）

### 遗留（未做，需拍板）
- **外部监控服务未接** —— 端点已就绪，但 UptimeRobot / BetterStack / Cloudflare Health Checks 配一个盯 `GET /api/monitoring/health` 需要账号凭据，属人工动作。**这不是代码缺口，是运维配置**
- 生产未部署 → 端点目前 404，需 push 后生效

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
