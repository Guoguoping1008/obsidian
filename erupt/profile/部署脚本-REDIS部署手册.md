---
type: doc
source: docs/部署脚本/REDIS部署手册.md
tags: [erupt, doc, 部署脚本]
---

# Redis 安装 + 配置 + 启动手册

> 日期: 2026-10-03
> 目标服务器: 47.108.112.118
> Redis 配置: host=47.108.112.118, port=6379, password=***

## 1. 安装 Redis

```bash
ssh root@47.108.112.118

# 检查系统版本（CentOS / Ubuntu / Debian）
cat /etc/os-release | head -3

# Ubuntu / Debian
apt-get update
apt-get install -y redis-server

# CentOS / RHEL
yum install -y epel-release
yum install -y redis
```

## 2. 配置 Redis 密码

```bash
# 编辑 Redis 配置
vi /etc/redis/redis.conf

# 找到 # requirepass foobared 这一行
# 改为：
requirepass ***
# （其他配置建议保留默认）
# bind 127.0.0.1 → 如果应用和 Redis 同服务器，保持 127.0.0.1 即可
# 你的应用 host=47.108.112.118 是表示本机（不是远端 Redis）
```

## 3. 启动 Redis

```bash
# CentOS / RHEL
systemctl start redis
systemctl enable redis

# Ubuntu / Debian
service redis-server start
# 或
systemctl start redis-server
```

## 4. 验证 Redis

```bash
# 本地 ping
redis-cli -h 127.0.0.1 -p 6379 ping
# 应该返回：PONG

# 带密码测试
redis-cli -h 127.0.0.1 -p 6379 -a '***' ping
# 应该返回：PONG

# 监听端口
netstat -tlnp 2>&1 | grep 6379
# 应该看到  redis-server ... LISTEN
```

## 5. 如果应用和 Redis 不同服务器

如果你的 host=47.108.112.118 不是 Redis 所在服务器而是**应用所在**：

```bash
# 在 Redis 服务器（不是 47.108.112.118）安装 Redis + 配置 + 启动
# 在 47.108.112.118 上让 Redis 监听 0.0.0.0
# 编辑 redis.conf：bind 0.0.0.0
# 在 Redis 服务器防火墙放行 6379 端口
# 在 47.108.112.118 上编辑 .env：REDIS_HOST=<真实 Redis IP>

# 如果 Redis 就在 47.108.112.118 上，bind 127.0.0.1 即可，应用 host=47.108.112.118 写法是错的
# （正确应该是 host=127.0.0.1 或者 bind 0.0.0.0）
```

## 6. 防火墙放行

```bash
# 如果 Redis 监听 0.0.0.0（接受外部连接），需要放行
firewall-cmd --permanent --add-port=6379/tcp
firewall-cmd --reload

# Ubuntu / Debian UFW
ufw allow 6379/tcp
```

## 7. 测试连接

Redis 服务起来后，应用无需重启（Sa-Token 延迟连接）：
```bash
# 验证应用能连上 Redis
curl http://127.0.0.1:7777/api/v1/notify/heartbeat
# 应该返回 200 + 健康状态
```

## 后续动作（agent 做）

1. 把 application-prod.yml 改成 ${REDIS_HOST:127.0.0.1}（带默认）
2. 改 .env 加 REDIS_HOST=127.0.0.1（或 47.108.112.118）
3. 重新 build + 重启应用
4. 验证 Sa-Token 鉴权 + 限流 + 缓存都正常工作

---