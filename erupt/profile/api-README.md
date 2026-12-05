---
type: doc
source: docs/api/README.md
tags: [erupt, doc, api]
---

# 农事通 API 文档（#R18-2 — API 文档化）

> 本文档说明如何使用农事通后端 API。

---

## 一、文档资源

| 文件 | 用途 |
|---|---|
| `openapi.yaml` | OpenAPI 3.0 规范（Swagger / Knife4j / Stoplight 兼容） |
| `postman-collection.json` | Postman 集合（导入即跑 — 自动登录 + 自动设置 token） |

---

## 二、鉴权流程

```
1. 客户端 → POST /api/v1/user/loginByWx {"code":"<wx_code>"}
2. 服务端 → 返回 {token: {accessToken, expiresIn, name, role}, user: {id, ...}}
3. 客户端 → 后续请求头 X-Access-Token: <accessToken>
4. 服务端 → Sa-Token 拦截器校验（@SaCheckLogin / @SaCheckRole）
```

**示例（curl）**：
```bash
TOKEN=$(curl -X POST http://127.0.0.1:7777/api/v1/user/loginByWx \
  -H "Content-Type: application/json" \
  -d '{"code":"test_code"}' | jq -r '.data.token.accessToken')

curl http://127.0.0.1:7777/api/v1/referral/report/overview \
  -H "X-Access-Token: $TOKEN"
```

---

## 三、Postman 使用

1. 打开 Postman → Import → 选 `postman-collection.json`
2. 双击 "00-Auth > 微信登录（Mock）" → Send
3. 自动执行脚本：把 `accessToken` 存到 collection variable
4. 其他接口自动使用该 token

**WebSocket 接口**：Postman 不直接支持 — 用浏览器 DevTools 或客户端工具（参考 WebSocket Client）。

---

## 四、Swagger / Knife4 UI

项目**暂未集成** Knife4j（依赖较重）。如需 UI 文档：

```bash
# 添加 knife4j 依赖（暂未引入）
# <dependency>
#     <groupId>com.github.xiaoymin</groupId>
#     <artifactId>knife4j-spring-boot-starter</artifactId>
#     <version>4.5.0</version>
# </dependency>
```

替代：**用 Stoplight Elements**（CDN 直接渲染 OpenAPI 3.0）：
```html
<script src="https://unpkg.com/@stoplight/elements/web-components.min.js"></script>
<elements-api apiDescriptionUrl="/docs/api/openapi.yaml" />
```

---

## 五、API 模块清单（17 大类 ~228 endpoints）

| Tag | 模块 | 主要 endpoints |
|---|---|---|
| 01-用户认证 | Sa-Token | loginByWx / logout / currentUser |
| 02-系统管理 | Sys | role / config / oplog / message |
| 03-任务管理 | Task | main / bid / evaluation / complaint / dashboard |
| 04-全民推荐 | Referral | bind / team / commissions / trigger / report / snapshot |
| 05-集销商城 | Mall | order / payment / delivery / evaluate / wxpay |
| 06-服务中心 | ServiceCenter | region / center / dispatch |
| 08-采购商 + 代办 | Trade | match / agent |
| 09-农事劳务 | Labor | finishService / start / review |
| 10-无人机 | Fly | liftMission / submit |
| 11-政企协同 | Gov | policy / subsidy |
| 12-培训商学院 | Training | course / enrollment / certificate |
| 13-农资集采 | Agri | sku / purchase |
| 14-冷链物流 | ColdChain | create / start / deliver / temp/report |
| 15-保险 | Insurance | purchase / claim / list |
| 16-碳积分 | Carbon | grant / exchange / ledger / mall-exchange |
| 17-通知 + 性能 | Notify + Perf | list / unread / push / formId / top-slow |

---

## 六、TraceId 追踪

每个请求：
- 请求头：`X-Trace-Id: <custom>`（无则自动生成 UUID 16 字符）
- 响应头：服务端回写 `X-Trace-Id`
- 日志：`logs/nongshitong.log` 中每条记录含 `[traceId] [path] [userId]`
- 慢接口：`logs/slow.log` 单独记录

**示例**：
```bash
curl http://127.0.0.1:7777/api/v1/perf/overview \
  -H "X-Access-Token: $TOKEN" \
  -H "X-Trace-Id: MY_TRACE_001" -v
# < X-Trace-Id: MY_TRACE_001
```

---

## 八、错误码

| code | 含义 |
|---|---|
| 0 | 成功 |
| 401 | 未登录（Sa-Token 无 token） |
| 403 | 无权限 |
| 500 | 系统异常（业务异常 + 通用异常） |
| 1100-1199 | 集销商城业务异常 |
| 1300-1399 | 二期异常 |

---

## 十、更新方式

新增接口时：
1. 在 controller 加方法 + Swagger 注解（未来）
2. **更新 `openapi.yaml`** —— 保持文档与代码同步
3. **更新 Postman 集合** —— 添加新 case

或用脚本自动生成（待）：
```bash
# 未来：扫描 @PostMapping + @RequestMapping 自动生成 openapi.yaml
```