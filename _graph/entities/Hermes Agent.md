---
type: entity
category: tool
created: 2026-08-28
tags: [agent, hermes, shared]
---

# Hermes Agent

[Hermes Agent](https://hermes-agent.nousresearch.com/) 是 Nous Research 开发的自主 AI 代理框架,本文 2 个公司 profile 都基于它。

## 角色

在本文 2 个公司架构里,Hermes Agent 是**执行引擎层**,2 个 profile(玄穹 / 青芒)是它的**业务身份层**。

## 核心能力

- 多模型路由(OpenAI / Claude / OpenRouter / MiniMax 等)
- 持久化记忆 + 跨会话检索
- 73+ 内置 skill
- 子 Agent 委托 + parallel workstreams
- 定时任务(cron)
- 多端入口(CLI / Telegram / Discord / Slack / Web)

## 相关

- [[Kanban 系统]] —— 跨 profile 协作机制
- [[LLM Wiki 规范]] —— 知识库规范
- [[multi-agent]] —— 多 Agent 协作模式
- [[Orchestrator-Worker 模式]]

## 在 2 个公司 profile 中

- 玄穹 CEO orchestrator 用 Hermes 委派给 SEO/GEO/内容 specialists
- 青芒 CTO orchestrator 用 Hermes 委派给 AI/Prompt/Backend specialists
