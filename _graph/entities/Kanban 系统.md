---
type: entity
category: system
created: 2026-08-28
tags: [kanban, shared, hermes]
---

# Kanban 系统

Hermes 自带的 `kanban` 子命令,是 2 个公司 profile **跨公司协作**的原生机制。

## 关键命令

- `hermes kanban create --assignee <profile> "<任务>"` —— 创建任务
- `hermes kanban show <id>` —— 查看任务
- `hermes kanban list` —— 列出任务
- `hermes kanban complete <id> --result "..."` —— 完成任务
- `hermes kanban swarm --worker ... --verifier ... --synthesizer ...` —— 多 profile 并行 swarm

## 在 2 个公司中的应用

- [[玄穹]] → [[青芒]]:跨公司 RAG 顾问任务
- [[Phoenix Launch Plan]]:多公司并行 swarm 的经典案例

## 相关

- [[Hermes Agent]]
- [[multi-agent]]
- [[Orchestrator-Worker 模式]]
