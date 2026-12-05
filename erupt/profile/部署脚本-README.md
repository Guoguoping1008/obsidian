---
type: doc
source: docs/部署脚本/README.md
tags: [erupt, doc, 部署脚本]
---

# 部署脚本说明（R38 #2）

> 日期: 2026-10-03

## 文件清单

| 文件 | 用途 | 服务器部署位置 |
|---|---|---|
| `start.sh` | 启动脚本（source .env + java 启动） | `/opt/project/nongshitong-server/start.sh` |
| `.env` | 环境变量模板（含 R38 #2 全部 21 个变量） | `/opt/project/nongshitong-server/.env` |

## start.sh 使用方式

```bash
# 部署（首次）
cd /opt/project/nongshitong-server
chmod +x start.sh
sh start.sh 17
# 输出: Started PID XXXXX

# 重启（先杀旧进程）
pkill -9 -f nongshitong-starter
sleep 3
sh start.sh 17

# 验证
sleep 30
grep -aE "Started Nongshitong|APPLICATION FAILED" nohup.out | tail -3
# 期望: Started NongshitongApplication in X seconds
```

## .env 字段说明

### 必须设（即使空值）

yml 删 fallback 后，**所有 21 个变量必须设**，否则启动报：
```
Could not resolve placeholder 'WX_MP_APP_ID' in value "${WX_MP_APP_ID}"
```

### 当前模板（生产环境）

| 变量 | 当前值 | 说明 |
|---|---|---|
| MYSQL_USER | root | RDS 用户名 |
| MYSQL_PASSWORD | b3KF... | RDS 密码（生产环境必须改） |
| REDIS_PASSWORD | S6jao... | Redis 密码（生产环境必须改） |
| RABBITMQ_USER | guest | RabbitMQ 用户名 |
| RABBITMQ_PASSWORD | guest | RabbitMQ 密码 |
| WX_MINIAPP_ENABLED | false | mock 模式；切真实改 true |
| WX_MINIAPP_APP_ID | （空） | 切真实时填真实 appid |
| WX_MINIAPP_SECRET | （空） | 切真实时填真实 secret |
| WX_MP_ENABLED | false | 公众号 mock |
| WX_MP_APP_ID | （空） | |
| WX_MP_SECRET | （空） | |
| WX_MP_TOKEN | （空） | |
| WX_MP_AES_KEY | （空） | |
| WX_PAY_ENABLED | false | 微信支付 mock |
| WX_PAY_APP_ID | （空） | |
| WX_PAY_MCH_ID | （空） | |
| WX_PAY_MCH_KEY | （空） | |
| WX_PAY_CERT_SERIAL | （空） | |
| WX_PAY_CERT_PATH | （空） | |
| WX_PAY_KEY_PATH | （空） | |
| APP_AES_KEY | MDEyMzQ1... | R37 P1 PII 加密密钥（32 字节 Base64） |

## 为什么需要这个 .env

R38 #2 commit `c1cb289` 删除了 application-prod.yml 中所有 `${KEY:fallback}` 形式。
后果：缺失任一环境变量 → Spring 启动失败（PlaceholderResolutionException）。

`set -a` + `source .env` 是 bash 自动 export 所有变量的标准做法：
- `set -a`：标记所有后续赋值的变量自动 export
- `source .env`：读取 .env 文件中的 KEY=VALUE 行
- `set +a`：关闭自动 export

## 历史问题回顾

| 时间 | 问题 | 解决 |
|---|---|---|
| R37 #1 部署 | 服务器 maven 路径缺失（maven.sh typo） | 手动 export PATH |
| R37 #2 部署 | emoji icon 在生产 MySQL utf8mb3 列写失败 | patch icon 改 iconify 类名 |
| R38 #2 部署 | yml 删 fallback + 启动命令 export 不全 → PlaceholderResolutionException | 创建 .env + start.sh 加载 |
