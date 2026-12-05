---
type: project-status
company: xuanqiong
project: Phoenix 独立站(geo)
repo: E:/workspace/geo
verified: 2026-10-26
status: build-green / deploy-unknown
tags: [xuanqiong, phoenix, geo, astro, seo, geo-optimization, verified]
---

# Phoenix 独立站 · 状态卡

> **一句话**:**build 全绿,部署状态未知。** 站点代码与 GEO 三层资产(Astro 5 + schema-dts + astro-robots-txt)已验证可用;**没有 upstream,域名是否解析/是否上线,本期无证据**。
> **建立原因**:W43 周报翻案 —— W42 周报写「`E:/workspace/geo/` 存在但空」,实为误判。本卡固化真实状态,防止下期再误判。

---

## 1. 代码状态(2026-10-26 实测)

| 项 | 值 | 验证方式 |
|---|---|---|
| 构建工具 | Astro 5 + `astro:content` Content Layer + schema-dts | `package.json` / `src/content.config.ts` |
| `astro check` | ✅ **0 errors / 0 warnings / 5 hints**(29 files) | `npx astro check` 实跑,exit 0 |
| 构建产物 | ✅ **32 个 HTML 页** | `find dist -name "*.html" \| wc -l` = 32 |
| 内容 | **25 篇 content**(`authors`/`case-studies`/`cluster-pillars`/`comparisons`/`faq`/`lists`/`product`/`tutorials`) | `find src/content -name "*.md*"` |
| 页面路由 | 19 个(`index`/`product`/`tutorials`/`comparisons`/`case-studies`/`lists`/`topics`/`faq`/`contact`/`404` + 各 `[slug]` + `llms.txt.ts`/`llms-full.txt.ts`/`mcp-actions.json.ts`/`rss.xml.ts`) | `find src/pages -type f` |
| Git | 最后 commit **2026-10-07**(`c52ea03` CI hardening),**本周未动**,工作区 clean | `git log` / `git status` |
| **Remote** | ❌ **`git remote -v` 为空 —— 无 upstream** | 实测 |

## 2. GEO 三层资产(全部齐全 ✅)

| 资产 | 路径 | 大小 | 状态 |
|---|---|---|---|
| llms.txt | `dist/llms.txt` | 4452 B | ✅ |
| llms-full.txt | `dist/llms-full.txt` | 3659 B | ✅ |
| mcp-actions.json | `dist/mcp-actions.json` | 4707 B | ✅ |
| robots.txt | `dist/robots.txt` | 629 B | ✅ |
| sitemap-index.xml → sitemap-0.xml | `dist/sitemap-index.xml` | 235 B | ✅ |

### robots.txt 策略核对

- **AI 训练爬虫 Disallow: /**:`GPTBot` / `Google-Extended` / `ClaudeBot` / `CCBot` / `Meta-ExternalAgent` / `Bytespider` ✅
- **检索型爬虫 Allow: /**:`ChatGPT-User` / `OAI-SearchBot` / `PerplexityBot` / `Perplexity-User` / `Claude-User` / `Googlebot` / `Bingbot` ✅
- `Sitemap: https://phoenix.xuanqiong.com/sitemap-index.xml` · `Host: phoenix.xuanqiong.com`

### JSON-LD `sameAs` handle 一致性

实测 `dist/index.html`:
```
["https://twitter.com/xuanqiong",
 "https://www.linkedin.com/company/xuanqiong",
 "https://github.com/xuanqiong",
 "https://www.youtube.com/@xuanqiong"]
```
四平台 handle 与站点主体一致 ✅ —— 但**社媒端实际注册 handle 是否与这四个完全一致(含 IG / FB / LinkedIn / Twitter 的 @ 后缀大小写与 _ 变体)需 CEO 核对**,老板红线:跨平台 handle 不一致 → Meta 算法识别不出同一家 → Lookalike/Custom Audience 质量打折 30~50%。

## 3. 🔴 未决(阻塞上线)

| # | 项 | 状态 | 需要的动作 |
|---|---|---|---|
| 1 | **无 git remote** | ❌ | CEO 提供 upstream URL + token。**skill 明令禁止凭空造 remote** —— 首推是不可逆公开动作 |
| 2 | **域名解析** | ❓ 未知 | 查 `phoenix.xuanqiong.com` 是否解析到部署环境 |
| 3 | **部署目标** | ❓ 未知 | 是 Cloudflare Pages / Netlify / 自有服务器?需确认 |
| 4 | **WP 侧对接** | ❓ 未知 | 仓库描述为 "Headless WP + Astro",WP 端 CMS 状态未验证 |
| 5 | **社媒 handle 一致性审计** | ❓ 未做 | 站点 sameAs vs 各平台实际 handle 逐个核对 |

## 4. 验证脚本(可复现)

```bash
cd E:/workspace/geo
npx astro check                 # 期望:0 errors
ls dist/                        # 期望:含 llms.txt llms-full.txt mcp-actions.json robots.txt sitemap-index.xml
find dist -name "*.html" | wc -l   # 期望:32
cat dist/robots.txt
grep -o 'sameAs[^]]*]' dist/index.html
git remote -v                  # 期望:W44 有值
```

---

> 创建:2026-10-26 · 玄穹 CEO(编排者)
> 关联:[[weekly-report-2026-08-28]] §3.1 EX-1 / EX-3 · [[delivery-ledger]] D-2026-1043-11
> 验证 skill:`xuanqiong-astro-site-verifier`(本期按其 GEO 三层清单逐项核对)
