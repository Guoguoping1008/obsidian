---
type: index
profile: erupt
created: 2026-10-06
tags: [erupt, index, obsidian]
---

# erupt vault 总索引

> 本目录是 `erupt` profile(软件系统全生命周期编排师)的工作目录。  
> 把项目相关数据从工作目录 `E:/workspace/nongshitong/` 同步到 vault,便于 Obsidian 浏览。

## 目录结构

| 目录 | 内容 | 文件数 |
|---|---|---|
| `projects/` | 需求文档(.md + .docx 转 md,共 7 份) | 7 |
| `changelog/` | changelog(100 篇索引 + 最近 10 篇副本) | 11 |
| `artifacts/` | feature-backlog 对照表(28 份全副本) | 29 |
| `profile/` | docs 仓手册 + Hermes profile 信息 | 23 |

## 入口

- **需求文档(7 份)** → [[projects/农事通平台功能需求清单]] · [[projects/农事服务平台功能需求7.0]] · [[projects/农事服务平台6.0]] · [[projects/农服通2.0]] · [[projects/农服通1.3]] · [[projects/功能界面排版布局]] · [[projects/_archived_农事服务平台功能需求_v5.0]]
- **变更历史** → [[changelog/INDEX]]
- **对照表** → [[artifacts/BACKLOG-INDEX]]
- **架构/模块手册** → [[profile/PROGRESS]] / [[profile/architecture-deployment]] / [[profile/deployment-server]] / [[profile/OCR-使用指南]]
- **Hermes profile 信息** → [[profile/SOUL]] / [[profile/USER]] / [[profile/MEMORY]]
- **3 仓 git log** → [[profile/GIT-LOG-INDEX]]
- **DEBT 跟踪表** → [[profile/DEBT-TRACKER]]
- **ADR 决策记录** → [[profile/ADR/README]]

## 数据来源

- 工作目录:`E:/workspace/nongshitong/`
  - `nongshitong/` = docs 仓(主仓),`nongshitong-server/` = 后端,`nongshitong-uniapp/` = 前端
- 根目录需求文档 7 份(.md 1 + .docx 6)全部已同步,pandoc 不可用,用 python-docx 转换(标题/段落/表格粗转,够浏览)

## 更新策略

- 每次会话收尾时,如果有新 commit,可执行一次"vault 同步"
- 触发:用户说"同步到 obsidian" / "刷一下 vault"
- 默认只刷 changelog(最近 10 篇) + operations(全量)+ profile(增量)
- 需求文档只在用户明确要求时重转(python-docx 转一次约 5 秒)
