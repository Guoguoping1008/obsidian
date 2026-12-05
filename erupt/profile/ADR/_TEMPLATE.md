# ADR-NNNN: <一句话标题>

> 日期:YYYY-MM-DD  
> 状态:`PROPOSED` / `ACCEPTED` / `DEPRECATED` / `SUPERSEDED by ADR-XXXX`  
> 关联 R 编号:R<n>  
> 决策者:用户(简指令拍板) / Agent(默认推荐,待回执)

---

## 一、背景

<决策触发的上下文,1-3 段。引用相关 changelog / commit / 待办编号(DEBT-XXX)>

## 二、决策项

| 编号 | 问题 | 选项 | 说明 |
|---|---|---|---|
| A | <问题> | A. 选项1<br>B. 选项2<br>C. 选项3 | <每选项一句话理由> |
| B | ... | ... | ... |

## 三、用户拍板 / 默认推荐

| 项 | 选择 | 备注 |
|---|---|---|
| A | **A/B/C** | <用户原话 / 拍板轮次> |

> 决策依据:<1-3 句话讲为什么这么选,引用工程现状或约束>

## 四、影响范围

- **代码:** <文件列表 / 无>
- **文档:** <changelog 编号 / 对照表 V 版本 / 无>
- **运维:** <部署 / 配置 / 凭据 / 无>
- **回退方案:** <如何撤回决策 / 无回退>

## 五、闭环证据

- **拍板回执:** R<n>.1 changelog 链接
- **代码 commit:** <hash + 主题>
- **对照表:** docs/operations/feature-backlog-YYYY-MM-DD-R<n>.md(V<n>)

## 六、相关 ADR

- **前置:** ADR-XXXX
- **后续:** ADR-XXXX
- **替代:** ADR-XXXX
