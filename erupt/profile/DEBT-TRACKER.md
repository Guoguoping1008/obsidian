---
type: debt-tracker
profile: erupt
updated: 2026-10-06
tags: [erupt, debt, tracking]
---

# 农事通 DEBT 跟踪表

> 来源:会话上下文(MEMORY 笔记 + 最近 R 编号交付评注),非 git 显式条目。  
> 状态标识:`OPEN` = 待办 / `CLOSED` = 已闭环 / `WIP` = 进行中。

## DEBT-008:线程池待补 —— 业务线程池指标采集

- 状态:CLOSED(R92 已闭环)
- 闭环证据:R94 commit `7c1b97f` feat(mall + starter) Tomcat 线程池补全
- 关联:R90 GC 暂停 → R92 线程池接入

## DEBT-009:业务埋点路径阻塞 —— ApiCallMetrics 阻塞问题

- 状态:CLOSED(R81 闭环)
- 闭环证据:R81.1 修复 `ApiCallMetrics` 路径阻塞 changelog
- 关联:R80.4 metric 埋点接入 → R81.1 修复阻塞 → R83.1 批量埋点指南

## DEBT-032:决策记录实战应用

- 状态:WIP
- 说明:把 ADR(架构决策记录)从一次性 commit 转成每次 R 编号交付必填字段
- 关联:R179 commit `fb6e43f` 首次实战应用
- 下一步:模板化,落到 docs 仓根目录 ADR/ 子目录

## 历史债务回顾(R17-R71)

| 编号 | 主题 | 状态 | 闭环 R |
|---|---|---|---|
| DEBT-001 | Erupt 启动类注解缺失 @EruptScan | CLOSED | R1 |
| DEBT-002 | MySQL RDS 无客户端 | CLOSED(改用 .env 凭据外部管理) | R5 |
| DEBT-003 | nginx 配置路径错误 | CLOSED(走 /usr/local/nginx/conf/) | R5 |
| DEBT-004 | H5 静态文件目录 | CLOSED(/usr/local/nginx/html/nong/) | R5 |
| DEBT-005 | 公众号校验文件 | CLOSED | R5 |
| DEBT-006 | Erupt 2.x ChoiceEnum 废除 | CLOSED(改 VL) | R10 |
| DEBT-007 | Edit.readonly 类型变化 | CLOSED(@Readonly) | R10 |
| DEBT-008 | 线程池指标采集 | CLOSED | R94 |
| DEBT-009 | ApiCallMetrics 阻塞 | CLOSED | R81.1 |
| DEBT-032 | ADR 实战应用 | WIP | — |

## 待办(无 DEBT 编号)

- 农事通第一期1.1 文档补全(根目录缺,需用户提供)
- 3 仓 git push 累积(R71 后均未 push,等用户拍板)
- docs 仓 ADR 模板化(DEBT-032 子项)
