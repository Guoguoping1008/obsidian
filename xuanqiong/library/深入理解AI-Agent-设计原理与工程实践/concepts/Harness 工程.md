---
title: Harness 工程
type: concept
category: methodology
created: 2026-10-26
company: xuanqiong
tags: [concept, harness-engineering, ai-agent, xuanqiong]
source: 深入理解AI-Agent-设计原理与工程实践
---

# Harness 工程

> **一句话**:Agent 边界内、模型之外的运行与治理层 —— 从"能做事"到"可靠地做事"的全部工程实践。

---

## 定义

```
Agent = Model + Harness
Harness = 上下文管理 + 工具接口 + 约束 + 验证 + 纠正
```

**最精确的边界划法**(这是全书最有价值的定义):

| 属于 Harness | 属于 Environment |
|---|---|
| 工具定义 | 沙箱内随行动变化的文件与进程 |
| 调用适配器 | 外部数据库 |
| 沙箱的权限与重置机制 | 网页、用户、物理世界 |

> ⚠️ **物理部署位置不能决定概念归属** —— 即使仿真环境与 Agent 运行在同一进程中,它仍然是 Environment。

---

## 五个要素

| 功能 | 职责与核心原则 | 实际例子 |
|---|---|---|
| **Context** | 信息要充分,每个决策点都基于足够信息判断 | 系统提示词、知识库、Agent 状态栏、Sidecar 旁路查询 |
| **Tools** | 接口清晰,命名直观、参数有例子、边界有说明 | MCP 工具、代码解释器、搜索工具 |
| **Constrain** | **故障安全默认值,所有能力默认关闭,必须显式开放** | Claude Code 中每个工具默认需用户授权才能执行 |
| **Verify** | **只看结构化数据**(如工具返回的 JSON 字段),不看模型自由生成的文本 —— 后者可能已被提示注入操纵 | Linter 检查、类型系统、工具调用结果校验 |
| **Correct** | 确认无法恢复之前不暴露中间态 | 静默重试、接续生成、连续失败时回退到人工(熔断) |

---

## 为什么是核心竞争力

> **行业正在从"能做事"向"可靠地做事"转变,Harness 工程因此成为 Agent 系统的核心竞争力。**

早期框架重"能做事"(上下文 + 工具);生产级系统重心已转向"可靠地做事"(约束 + 验证 +纠正)。

**实证**:Claude Code 的 Harness 中**绝大部分代码都是约束、验证与纠正**,而非上下文与工具。核心机制:流程状态管理、多层上下文压缩、权限分类、**熔断器**(错误连续发生时自动"断电"停止重试)、错误恢复机制(捕获异常、回滚到上一稳定状态、重试或交还人类)。

**实证 2**:LangChain 在 Terminal Bench 2.0 上从 52.8% → 66.5%(30 名开外 → 前 5),**改的不是模型而是 Harness**。

---

## 工程范式的五层演进(层层包含,非替代)

```
提示工程 ⊂ 上下文工程 ⊂ Harness 工程 ⊂ Loop 工程 ⊂ Graph 工程
```

**Graph 工程**(2026-07 起):把 Agent 循环、确定性程序、人工审批组织成显式执行图 —— 节点承担具体能力,边规定路由与依赖,结构化状态沿边传递并在关键边界持久化。

> **当各家模型能力越来越接近、不再是决定性差异因素时,竞争优势就转移到了模型之外的工程实践。**

---

## Harness 会随模型变强被"内化" ★

**Harness 里那些给模型能力短板打补丁的部分,会随着模型变强被模型自己内化。每一轮内化,消灭的都是"翻译"和"脚手架"这类适配层代码。**

| 曾经的 Harness 补丁 | 被谁内化 |
|---|---|
| few-shot 示例、"让我们一步一步思考" | 指令微调 + 推理模型 |
| 输出格式修复、JSON 解析容错 | 结构化输出 + 原生工具调用 |
| 文生图的提示词改写 | 模型原生多模态理解与生成 |

**产品含义**:任何"帮客户补模型短板"的工具(如 Siliao 的 bge 代理),要预设"模型自己会做"的时点。

---

## 模型控制循环骨架

```python
observation = Environment.observe()
trajectory = [observation]
while true:
    actions = Model(Harness.build_context(trajectory))
    if len(actions) == 0: break
    allowed_actions = Harness.constrain(actions)
    observation = Environment.apply(allowed_actions)
    if not Harness.verify(Environment):
        observation = Harness.correct(Environment)
    trajectory.append(allowed_actions, observation)
```

---

## 关联

- [[深入理解AI-Agent-设计原理与工程实践]] —— 来源
- [[Ch01-AI-Agent-入门]] —— 首次提出
- [[上下文工程]]
- [[工具设计的防呆原则]]
- [[Agent 评估四环节]]
- [[Hermes Agent]]
- [[玄穹]]
