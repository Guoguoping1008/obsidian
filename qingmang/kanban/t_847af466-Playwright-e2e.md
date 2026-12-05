---
type: kanban-task
kanban_id: t_847af466
status: done
assignee: qingmang
created: 2026-08-29 01:00 by user
completed: 2026-08-29 01:30
synced_at: 2026-08-29T01:30:00
tags: ['kanban', 'qingmang', 'done']
workspace: E:\workspace\siliao
parents: "t_847af451"
children: ""
---

# [阶段三] Playwright e2e(Mock 模式)

**任务 ID**: `t_847af466`
**状态**: `done`
**负责人**: `[[qingmang]]`
**父任务**: `[[t_847af451]]`

## 任务描述

plan G 端到端验证缺口:有单元测试 + 检索 eval,但没 UI 端到端测试。
加 Playwright 真浏览器测试,跑 mock 模式(不依赖 wrangler dev)。

## 任务清单

1. **装 Playwright**(`@playwright/test` + Chromium)
2. **写 5 条核心 e2e 用例**:
   - 首页加载 → 显示法规列表
   - 点击文档 → 进入章节目录
   - 点击章节 → 渲染 markdown + 锚点定位
   - 搜索框输入 "审定" → 跳转搜索页 + 显示结果
   - AI 问答页输入 → 显示 mock 流式答案
3. **Playwright config**(`playwright.config.ts`)
   - webServer: 自动起 `npm run dev`
   - baseURL: `http://localhost:5173`
   - reporter: html + list
4. **CI 加 e2e job**(只在 mock 模式跑,避免要 wrangler)
5. **截图 + trace**(失败时给诊断)

## 验收标准

- 5 个 e2e 用例本地通过
- playwright.config.ts 配 webServer 自动起 vite
- CI 跑 e2e 不依赖 Cloudflare(纯 mock)
- 失败用例有 trace + screenshot 供诊断

## 关联文件

- 新增 `E:\workspace\siliao\playwright.config.ts`
- 新增 `E:\workspace\siliao\web\e2e\*.spec.ts`
- 修改 `E:\workspace\siliao\.github\workflows\ci.yml`

---

> 此笔记由 kanban_sync.py 自动同步,不要手工编辑 kanban_id 等 frontmatter 字段。
