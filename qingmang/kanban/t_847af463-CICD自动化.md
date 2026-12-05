---
type: kanban-task
kanban_id: t_847af463
status: done
assignee: qingmang
created: 2026-08-28 23:40 by user
completed: 2026-08-28 23:55
synced_at: 2026-08-28T23:55:00
tags: ['kanban', 'qingmang', 'done']
workspace: E:\workspace\siliao
parents: "t_847af451"
children: ""
---

# [阶段三] CI/CD 自动化

**任务 ID**: `t_847af463`
**状态**: `done`
**负责人**: `[[qingmang]]`
**父任务**: `[[t_847af451]]`

## 任务描述

DEPLOY.md §九 写了 `.github/workflows/deploy.yml` 的模板,但仓库没真写。
补完整套 CI/CD:

1. **`.github/workflows/ci.yml`** — PR/push 时跑:
   - web: `npm ci` + `tsc` + `npm run build`
   - worker: `npm ci` + `tsc`
   - eval: 跑 retrieval + faithfulness 两个评测
   - python: lint(可选 ruff)

2. **`.github/workflows/deploy.yml`** — main push 时跑:
   - 前端 build → Pages 自动部署(如果 Pages project 配了 GitHub 集成)
   - Worker 部署:`wrangler deploy`(需要 CF API token 秘密)

3. **`.github/dependabot.yml`** — 依赖自动升级 PR

4. **`.github/PULL_REQUEST_TEMPLATE.md`** — PR 描述模板

## 验收标准

- ci.yml 在 push 时触发,所有 step 通过(本地用 act 或复制 step 手跑验证)
- deploy.yml 用 secrets.CLOUDFLARE_API_TOKEN + ACCOUNT_ID
- README 加 CI 状态徽章(可选)
- eval 脚本能在 GitHub Actions 跑(注意 Python 版本、sqlite 依赖)

## 不做

- 真实部署(无 Cloudflare 账号)
- 自动创建 GitHub Release(过工程化,本项目不需要)

## 关联文件

- `E:\workspace\siliao\DEPLOY.md` §九(deploy.yml 模板)
- `E:\workspace\siliao\web\package.json`
- `E:\workspace\siliao\query\worker\package.json`
- `E:\workspace\siliao\evals\*.py`

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。

