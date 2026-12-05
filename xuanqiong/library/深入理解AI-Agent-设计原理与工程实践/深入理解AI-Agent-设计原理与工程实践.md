---
title: 深入理解 AI Agent：设计原理与工程实践
title:en: AI Agents in Depth — Design Principles and Engineering Practice
type: book
author: 李博杰 (Bojie Li)
source: https://github.com/bojieli/ai-agent-book
license: 开源仓库，详见 LICENSE
company: xuanqiong
created: 2026-10-26
status: 已学习(第1-10章 + 后记)
tags: [book, ai-agent, harness-engineering, context-engineering, xuanqiong]
---

# 深入理解 AI Agent：设计原理与工程实践

> **一句话**:Agent = LLM + 上下文 + 工具;生产形态下 Agent = Model + Harness(上下文管理 + 工具接口 + 约束 + 验证 + 纠正)。
> 这是当前公开材料里**最完整、最工程化**的一本 AI Agent 中文教材 —— 10 章正文 + 109 个可复现实验,全部开源。
> **玄穹 CEO 评级:S 级外部输入** —— 不是"读来启发",是"读完能直接改架构"。

---

## 0. 为什么玄穹要读这本书

| 玄穹的痛点 | 本书对应章节 | 直接收益 |
|---|---|---|
| Siliao RAG 召回率卡 53.7%(hybrid 上不去) | 第3章 RAG + 第2章上下文 | 召回瓶颈可能在**上下文构造**而非 embedding |
| Phoenix 独立站/内容线的 Agent 化 | 第1章 Harness 工程 | 我们自己的 Harness 就是产品 |
| 评估体系缺失(有 evals 但非 Agent 评估) | 第7章(全章) | 直接可抄 τ²-bench 方法论 |
| 上下文成本(每次会话重读) | 第2章 KV Cache | 直接省 token 的硬规则 |
| 多 Agent 编排(Multi-Agent Swarm) | 第10章 | 失败模式清单,避免踩坑 |

---

## 1. 全书主线(必须记住的一张图)

```
第一部分「构建」——如何造出一个 Agent
  Ch1 Agent 基础 + Harness 工程   ← 核心理论
  Ch2 上下文工程                   ← 全书技术密度最高
  Ch3 用户记忆和知识库             ← RAG 系统性
  Ch4 工具                         ← MCP / Skill / 工具设计
  Ch5 Coding Agent 与通用 Agent     ← 代码 = 元能力
  Ch6 交互:观察与动作空间的扩展      ← 语音 / Computer Use / 机器人

第二部分「提升」——如何让它更强
  Ch7 Agent 的评估                 ← 决策的度量地基
  Ch8 模型后训练                   ← SFT / RL / 蒸馏
  Ch9 Agent 的持续进化             ← 从轨迹到学习信号
  Ch10 多 Agent 协作               ← 集体智能
```

**四个层次的递进关系(作者原话,极其重要):**

> 提示工程 ⊂ 上下文工程 ⊂ Harness 工程 ⊂ Loop 工程 ⊂ Graph 工程

每一层都在前一层基础上**扩展了工程师的关注范围**。当模型能力趋同,**竞争优势转移到模型之外的工程实践**。

---

## 2. 核心公式速查

### 2.1 Agent = LLM + 上下文 + 工具

| 组件 | 隐喻 | 职责 |
|---|---|---|
| LLM | 大脑 | 理解、推理、决策 |
| 上下文 | 眼睛 | 每个决策点能看到的全部信息 |
| 工具 | 手脚 | 感知环境、执行动作、与外界交互 |

### 2.2 Agent = Model + Harness(生产形态)

> **Harness = 上下文管理 + 工具接口 + 约束 + 验证 + 纠正**

| 功能 | 职责与核心原则 | 实际例子 |
|---|---|---|
| Context | 信息要充分,每个决策点都基于足够信息判断 | 系统提示词、知识库、状态栏 |
| Tools | 接口清晰,命名直观、参数有例子、边界有说明 | MCP 工具、代码解释器、搜索 |
| Constrain | 故障安全默认值,**所有能力默认关闭,必须显式开放** | Claude Code 每个工具默认需授权 |
| Verify | 只看结构化数据(如工具返回 JSON),不看模型自由文本 | Linter、类型检查、结果校验 |
| Correct | 确认无法恢复前不暴露中间态 | 静默重试、接续生成、熔断回退人工 |

**Harness 边界的精确划法**(本书最有价值的定义之一):
- **属于 Harness**:工具定义、调用适配器、沙箱权限与重置机制
- **属于 Environment**:沙箱内的文件与进程、外部数据库、网页、用户、物理世界
- **物理部署位置不决定概念归属** —— 即使仿真环境与 Agent 同进程,它仍是 Environment

### 2.3 模型控制循环(全书骨架伪代码)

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

## 3. 章节笔记索引

| 章 | 标题 | 一句话收获 | 笔记 |
|---|---|---|---|
| 1 | AI Agent 入门 | Harness 工程 = 模型之外的真正竞争力 | [[Ch01-AI-Agent-入门]] |
| 2 | [[上下文工程]] | 前缀稳定 = 成本可控;上下文学习是**检索**不是推理 | [[Ch02-上下文工程]] |
| 3 | 用户记忆和知识库 | RAG 的瓶颈常在知识组织,不在 embedding | [[Ch03-用户记忆和知识库]] |
| 4 | 工具 | 工具设计的目的是**让错误无法发生** | [[Ch04-工具]] |
| 5 | Coding Agent 与通用 Agent | 代码是 Agent 的元能力,可运行时造工具 | [[Ch05-Coding-Agent与通用Agent]] |
| 6 | 交互:观察与动作空间的扩展 | 语音 / Computer Use / 机器人的工程现状 | [[Ch06-交互观察与动作空间扩展]] |
| 7 | Agent 的评估 | 评估对象是**模型 + Harness 的组合体** | [[Ch07-Agent的评估]] |
| 8 | 模型后训练 | SFT 是"换数据的预训练",RL 贵在样本效率 | [[Ch08-模型后训练]] |
| 9 | Agent 的持续进化 | 经验四路沉淀:知识/指令/程序/参数 | [[Ch09-Agent的持续进化]] |
| 10 | 多 Agent 协作 | 多 Agent 的六种失败模式比收益更值得记 | [[Ch10-多Agent协作]] |
| — | 后记 | 回到 Agent = LLM + 上下文 + 工具 | 原文见 library 目录 |

---

## 4. 概念卡片(跨章提炼,可独立复用)

> **[[五个设计模式]] 是全书的脊椎** —— 建议先读它,再读各章。

- [[五个设计模式]] —— ★ 全书脊椎:提议者—审核者/渐进式披露/只增不改/边界集+保留集/最小 diff
- [[Harness 工程]] —— 本书最核心的新概念
- [[上下文工程]] —— 决定 Agent 能力上限
- [[KV Cache 与前缀稳定性]] —— 成本与延迟的硬约束
- [[Agent 状态栏]] —— 把隐式状态显式化
- [[Agent Skills]] —— 渐进式披露的能力单元
- [[工具设计的防呆原则]] —— Poka-yoke
- [[Agent 评估四环节]] —— 成功定义/任务来源/验证者/分数转决策
- [[模型替换实验]] —— 区分"模型不行"还是"Harness 不行"
- [[Ch03-用户记忆和知识库]] —— 把检索工具化
- [[上下文腐化]] —— 装得下但找不到了
- [[多Agent六种失败模式]] —— 并发冲突/级联放大/同质趋同/互相扯皮/循环失控/理解债

---

## 5. 对玄穹的直接可执行结论(CEO 拍板级)

| # | 结论 | 落地动作 | 负责 |
|---|---|---|---|
| 1 | Siliao 召回瓶颈可能在上下文构造而非 embedding | 按 [[Ch03-用户记忆和知识库]] 的"知识组织"章节重审 Siliao 的 chunking + 混合检索 | 待派 |
| 2 | 我们自己的 Hermes Harness 要按五要素自审 | 逐条对照 Context/Tools/Constrain/Verify/Correct,列出缺口 | 待派 |
| 3 | 评估必须先建,再谈优化 | 用 [[Ch07-Agent的评估]] 的四环节框架重建 evals | 待派 |
| 4 | 上下文成本优化是纯收益 | 审计所有系统提示词,把动态信息移到末尾 | 待派 |
| 5 | 多 Agent 编排先看失败模式 | 现有 Swarm 架构对照六种失败模式自查 | 待派 |

---

## 6. 原始资料位置

- 全文原文:`library/深入理解AI-Agent-设计原理与工程实践/chapter1..10.md` + `afterword.md`
- 上游仓库:https://github.com/bojieli/ai-agent-book
- 在线阅读:https://bojieli.github.io/ai-agent-book/
- 姊妹篇:《深入理解 AI Infra》https://github.com/bojieli/ai-infra-book

---

## 关联

- [[玄穹]]
- [[Hermes Agent]]
- [[玄穹 specialists 清单]]
- [[LLM Wiki 规范]]
