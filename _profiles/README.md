---
type: meta
created: 2026-12-27T23:01:11
tags: [meta, profiles]
---

# Hermes Profiles 快照

> 2 个公司 profile 的实时快照,由 `export_profiles.py` 生成。

## 2 个 Profile

| Profile | 中文名 | 角色 | 业务 |
|---|---|---|---|
| `xuanqiong` | **玄穹** | CEO | specialists=22, tasks=5 |
| `qingmang` | **青芒** | CTO(RAG) | specialists=10, tasks=37 |


## 各 profile 详情

- `_profiles/xuanqiong/` —— [[玄穹]] CEO,独立站/SEO/社媒
- `_profiles/qingmang/` —— [[青芒]] CTO,RAG 业务

每个 profile 目录包含:
- `summary.md` —— 一页纸总览
- `SOUL.md` —— 公司身份(从 Hermes 复制)
- `config.md` —— 配置(脱敏)
- `orchestrator.md` —— 编排者 SKILL.md
- `specialists.md` —— specialists 清单(名字+简介)
- `kanban-stats.md` —— 当前任务状态
- `cross-refs.md` —— 跨公司引用关系

## 重新生成

```bash
python E:/workspace/home-config/scripts/export_profiles.py
```

## 相关

- [[Hermes Agent]]
- [[Kanban 系统]]
- [[Specialists 桥接索引]]
