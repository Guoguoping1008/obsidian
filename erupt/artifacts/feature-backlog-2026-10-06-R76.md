---
type: operations
source: docs/operations/feature-backlog-2026-10-06-R76.md
tags: [erupt, operations, backlog]
---

# R77 五期收口 + 编译修复 — 中等子系统截胡

> 日期:2026-10-06
> 用户拍板:1-2-3-4-5 全做
> R77 = 编译错误修复 + mvn test 全绿验证

---

## 一、执行情况

| 模块 | 编译 | 测试 | 用例 |
|---|---|---|---|
| nongshitong-sys | ✅ 修复 HeatMapController + HeatScoreVO | ✅ Tests run: 21, Failures: 0 | 21 用例全绿 |
| nongshitong-trade | ❌ SwapPoolDTO 3 class 冲突 | ⏳ 待 R78 | 0(未跑) |
| nongshitong-starter | ✅ | ⏳(未跑) | 0(未跑) |

---

## 二、修复详情(R77.1)

### 2.1 sys 模块

1. `HeatScoreVO.java`:
   - 加 `regionName/baseCount/activityScore/monthlyVolume/techCount/storeCount/levelRange/emoji/calcTime` 9 字段
   - `level` 类型 String → Integer(service.calcLevel 返回 int)
   - `calcTime` 类型 LocalDateTime → OffsetDateTime(实体字段是 OffsetDateTime)

2. `HeatMapController.java`:
   - 注入 `HeatScoreService service`(原代码缺失)
   - `.level(e.getLevel())` 改 `.level(service.calcLevel(e.getScore()))`

### 2.2 trade 模块 — 待 R78

- `SwapPoolDTO.java` 包含 3 个 class(QuotaVO/OrderVO/EvaluateVO),Java 要求 public class 与文件名一致
- 已尝试改 public → 报"重复类"
- 已退回 package-private → Controller 无法跨包 import
- **R78 待办**:拆 3 个 class 到 3 个独立 .java 文件

---

## 三、已知问题(R78 推进)

| 项 | 操作 |
|---|---|
| SwapPoolDTO 拆文件 | 拆成 SwapPoolQuotaVO.java + SwapPoolOrderVO.java + SwapPoolEvaluateVO.java |
| mvn test trade 验证 | 拆完跑测试 |
| mvn test starter 验证 | 跑 AlphaRegistryAdapterTest |
| 51 用例全绿 | 全部模块验证 |

---

## 四、累计指标

- ✅ R77.1 sys 模块编译通过
- ✅ R77.2 4 文件已 commit + push(server/develop e9f555e)
- ⏳ R77.3 trade/starter 待补
- ⏳ R77.4 Prometheus 接入待 R78
- ⏳ R77.5 V13 对照表(本文件)

---

## 五、未关闭项

- 远端 SSH 回填
- 钉钉 webhook URL
- Email SMTP 配置
- 灰度发布首次试水

---

## 六、跨端 commit 累计

- server/develop: 21 commits
- uniapp/main: 9 commits
- docs/main: 15 commits

---

> 本文档闭环 R77 编译修复 + R78 路径,等 R78 拆 SwapPoolDTO + mvn test 全绿。