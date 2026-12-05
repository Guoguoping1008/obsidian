# ADR-0001: CI/CD 默认推荐 — 不引入 CD + lint 工具链

> 日期:2026-10-06  
> 状态:`ACCEPTED`  
> 关联 R 编号:R62.1 → R63.1 → R64.1  
> 决策者:用户(1-2-3-4-5 全做拍板)

---

## 一、背景

R62.1 盘点 docs 仓 `.github/workflows/` 现状:已有 `ci.yml`(push develop/main → 后端编译+测试 / 前端构建)+ `deploy.yml`(部署脚本)。需评估:
- A. CI 现状是否够用?
- C. 是否引入 CD 自动 deploy?
- D. 是否引入 prettier / eslint / markdownlint?

## 二、决策项

| 编号 | 问题 | 选项 | 说明 |
|---|---|---|---|
| A | CI 现状是否够用 | A. 够用无需改动<br>B. 重写更轻量 | ci.yml + deploy.yml 已存在且覆盖关键步骤 |
| C | 是否引入 CD 自动 deploy | A. 引入 GitHub Actions deploy<br>B. 不引入,保留手动 deploy.sh | 避免 SSH key 入仓 + 生产风险 |
| D | 是否引入 prettier / eslint / markdownlint | A. 引入<br>B. 不引入 | 保持手工节奏,降低工具链复杂度 |

## 三、用户拍板

| 项 | 选择 | 备注 |
|---|---|---|
| A | **A. 够用无需改动** | R62.1 默认推荐 |
| C | **B. 不引入,保留手动 deploy.sh** | 避免 SSH key 入仓 |
| D | **B. 不引入** | 保持手工节奏 |

> 决策依据:项目当前为单机部署 + 手动节奏 + 小团队,过度自动化反而引入复杂度。

## 四、影响范围

- **代码:** 无(零代码改动)
- **文档:** changelog `2026-10-06-R63.1-CI决策落地.md`、`2026-10-06-R64.1-决策拍板回执.md`
- **运维:** deploy.sh 维持手工触发,不入仓 SSH key
- **回退方案:** 如未来需自动化,把 `deploy.yml` 拆出 staging/prod 两套,SSH key 走 GitHub Secrets(不进仓)

## 五、闭环证据

- **拍板回执:** docs/changelog/2026-10-06-R64.1-决策拍板回执.md
- **代码 commit:** docs 仓 `ba0d1f5` R63.1+R63.2+R63.5 决策与对照表
- **对照表:** docs/operations/feature-backlog-2026-10-06-R63.md(V5)

## 六、相关 ADR

- **替代:** 无
- **后续:** ADR-0009(Tomcat 线程池,集中化配置)
- **反向依赖:** 无
