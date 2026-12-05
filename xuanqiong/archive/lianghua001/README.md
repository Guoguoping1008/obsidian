---
type: index
company: xuanqiong
project: LiangHua001
purpose: LiangHua001 项目周报归档索引(2026-12-05 从仓库 docs/reports/weekly/ 补入)
generated: 2026-12-05
status: v1
tags: [lianghua001, weekly-report, archive, vault-recovery]
---

# LiangHua001 项目周报归档 · W46~W52

> **这个目录是什么**:LiangHua001 项目的周报与专项验证报告的**快照归档**。
> 内容来自仓库 `E:/workspace/LiangHua001/docs/reports/weekly/`,于 2026-12-05 补入 vault。
>
> **为什么不只引用仓库路径**:仓库那份是活文档,随代码演进;这里这份固定住
> 「2026-12-05 当时是什么样」。两处并存是有意的。
>
> **与 `../weekly-report-Wxx-*.md` 的区别**:那是**玄穹综合周报**(CEO 多业务线:
> SEO/GEO/独立站/红狐/青芒/老严/siliao/kaogong…),由 cron 自动生成;
> 这里的是**LiangHua001 单项目周报**。不是一类文件,不要混读。

---

## 索引

| 周 | 文件 | 主题 | 大小 |
|---|---|---|---|
| W46 | `lianghua001-weekly-W46-低延迟量化性能周报.md` | 低延迟量化系统性能周报(首期) | 9.3 KB |
| W47 | `lianghua001-weekly-W47-BaselineV1-性能基线报告.md` | Baseline V1 性能基线 | 14.5 KB |
| W47 | `lianghua001-weekly-W47-低延迟量化性能周报.md` | 低延迟量化研发/模拟交易系统性能周报 | 15.0 KB |
| W48 | `lianghua001-weekly-W48-P0B-故障注入与恢复验证报告.md` | P0-B 故障注入与恢复验证 | 27.2 KB |
| W48 | `lianghua001-weekly-W48-低延迟量化性能周报.md` | 低延迟量化研发/模拟交易系统性能周报 | 7.6 KB |
| W49 | `lianghua001-weekly-W49-P1-策略引擎与FFI边界验证报告.md` | P1 策略引擎与 FFI 边界验证 | 16.7 KB |
| W49 | `lianghua001-weekly-W49-磁盘重装恢复与风险引擎修复报告.md` | 磁盘重装恢复 + 风险引擎修复 | 20.7 KB |
| W49 | `lianghua001-weekly-W49-交易所接入选型与币安合约测试网.md` | 交易所接入选型实测 | 16.6 KB |
| W49 | `lianghua001-weekly-W49-低延迟量化性能周报.md` | LiangHua001 低延迟量化研发周报 | 14.2 KB |
| W50 | `lianghua001-weekly-W50-执行网关接入与服务器实测验证报告.md` | P2 执行网关接入 C ABI | 13.6 KB |
| W50 | `lianghua001-weekly-W50-交易所选型实测与第二行情源.md` | 交易所选型实测与第二行情源 | 13.8 KB |
| W51 | `lianghua001-weekly-W51-真实行情长录制与多策略参数研究.md` | P2 真实行情长录制与多策略参数研究 | 17.5 KB |
| W52 | `lianghua001-weekly-W52-恢复链路暴露给Python.md` | P2 恢复链路暴露给 Python | 14.7 KB |

**共 13 份。**

---

## 这条周报线上的关键结论

按周读下来,能看到三件事的演化:

1. **基线 → 验证 → 暴露 → 恢复**
   W46/W47 建立性能基线 → W48 用故障注入验证 → W49 发现「执行网关未暴露给 Python」
   这个刺眼缺口 → W49 同周经历 11-27 磁盘迁移 + 11-29 磁盘重装 → W50~W52
   把执行网关、恢复链路依次接回 Python。

2. **每次周报都抓到真缺陷,且都是「缺失的检查」型**
   FFI 越界读、市价单不按方向取价、定点标度错 1e8 倍、i64 溢出、
   录制顺序错、Windows `.exe` 后缀致 6 个 parity 测试静默 skip、空簿跳过风控。
   > **缺失的检查比错误的检查更危险** —— 错误的检查至少会让某个测试失败,
   > 缺失的检查永远不会失败。

3. **交易所选型的归因被推翻过**
   ADR-0003 记「451 是 IP 辖区限制」,ADR-0006 实测证明是**平台资格策略**
   (`b. Eligibility`),换机器解不开。

---

## 相关

- 项目主页:`../entities/LiangHua001.md`
- 项目索引与缺陷台账:`../launches/project-index.md`
- 决策 memo:`../launches/lianghua001-baseline-v1-decision-memo.md`
- 玄穹综合周报:`../archive/weekly-report-W43-2026-10-25.md` 起
