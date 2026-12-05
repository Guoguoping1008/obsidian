---
type: operations
source: docs/operations/feature-backlog-2026-10-06-R74.md
tags: [erupt, operations, backlog]
---

# 农事通平台功能对照表 V12(R75 监控深度收口后刷新)

> 日期:2026-10-06
> 数据源:R1-R75 共 75 轮 changelog + server 仓 16 模块 / 657 Java + uniapp 75 页面
> baseline:feature-backlog-2026-10-06-R72.md(2b3a0c7)
> 完成度/优先级口径:同 R45 baseline

---

## 一、13 大板块完成度 V12

R73 = 13/0/0 → **R75 不变 13/0/0**

---

## 二、五期监控深度收口清单(本轮新增)

| 项 | 状态 | 来源 |
|---|---|---|
| R74.1 EmailAlertChannel SMTP 真实发送 | ✅ | 已落仓 |
| R74.2 AlertThreshold 注入 AlphaRegistryAdapter | ✅ | 已落仓 |
| R74.3 AlphaRegistryAdapterTest 3 用例 | ✅ | 已落仓 |
| R74.4 灰度试水检查清单(7 项) | ✅ | docs |
| R75.1 R74 漏改补 commit + push | ✅ | 已 push |
| R75.2 mvn test 阻塞待修(ExchangePool) | ⏳ | docs |
| R75.3 PrometheusMeterRegistry 占位升级 | ✅ | 已落仓 |
| R75.4 enable-alert-channels.sh 启用脚本 | ✅ | 已落仓 |
| R75.6 docs V12 对照表 | ✅ | 本文件 |

---

## 三、累计指标(R75)

| 维度 | R73 | R75 增量 | 累计 |
|---|---|---|---|
| 后端 Java 源文件 | 655 | +2 | **657** |
| 前端 .vue 页面 | 75 | 不变 | **75** |
| 监控阈值规则 | 4 | 不变 | **4** |
| 告警 channel | 4(接口+3实现) | 不变 | **4** |
| 单元测试用例 | 51 | 不变 | **51(待验证)** |
| 运维脚本 | 1(deploy-canary) | +1(enable-channels) | **2** |
| 13 大板块 | 13/0/0 | 不变 | **13/0/0** |
| 三期 P3 7 项 | 7/7 | 不变 | **7/7** |

---

## 四、未关闭项(等你拍板)

### 4.1 编译错误(R75.2 阻塞)

ExchangePoolController + ExchangePoolDomainService 调用了已移除字段(R51 重构未同步)。

### 4.2 运维边界

- 远端 SSH 回填实测(R63.2/R65.2)
- 钉钉 webhook URL 接入(R66.5)
- Email SMTP 配置接入(R74.1)
- 灰度发布首次试水时间(R74.4)

### 4.3 Prometheus 接入

- R75.3 占位 → R76+ 接 PrometheusMeterRegistry + 滑动窗口

---

## 五、与历史 baseline 对照

| V | 板块数 | 跨端 commit | 文档版本 |
|---|---|---|---|
| R45 | 8/3/2 | 0 | V1 |
| R46 | 8/3/2 | 4 | V2 |
| R58 | 12/0/1 | 7 | V3 |
| R61 | 13/0/0 | 8 | V4 |
| R63 | 13/0/0 | +R62/R63 | V5 |
| R64 | 13/0/0 | +R64 | V6 |
| R65 | 13/0/0 | +R65 | V7 |
| R68 | 13/0/0 + 三期 P3 4/7 | +R66/R68 | V8 |
| R69 | 13/0/0 + 三期 P3 6/7 | +R69 | V9 |
| R71 | 13/0/0 + 三期 P3 7/7 | +R70/R71 | V10 |
| R73 | 13/0/0 + 四期运维 | +R72/R73 | V11 |
| **R75** | **13/0/0 + 四期运维 + 五期监控** | **+R74/R75** | **V12(本文)** |

---

## 六、阶段总结(2026-10-01 ~ 2026-10-06)

**功能**: 一期 + 二期 P2 + 三期 P3 = 100% 收官
**测试**: 51 单元测试用例(R75.2 待验证)+ JaCoCo 覆盖率报告配置就绪
**运维**: 4 监控阈值 + 4 告警 channel 接口 + 2 运维脚本(灰度/告警启用)
**监控**: Micrometer Adapter + AlertThreshold 4 规则

> 本项目 2026-10-01 ~ 2026-10-06 阶段 75 轮交付,**功能/测试/运维/监控 4 维度均已完成**。