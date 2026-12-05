---
type: doc
tags: [erupt, deployment, ops, server]
source: profiles/erupt/memories/MEMORY.md + USER.md (2026-10-06)
---

# 部署服务器 · 47.108.112.118

> 农事通 PC H5 正式生产环境运维事实。
> 数据来源:HERMES MEMORY/USER,最近核对 2026-10-06。

---

## 主机

| 项 | 值 |
|---|---|
| 公网 IP | `47.108.112.118` |
| 角色 | 农事通 PC H5 部署(nginx + nongshitong-server jar) |
| 登录方式 | `root` 免密 SSH(已直连验证) |
| 域名 | `nong.hbnongfengyuan.cn` |

> 与 `47.108.208.25`(Redis/RabbitMQ host)**不是同一台**,别混。

## 端口

| 端口 | 服务 | 备注 |
|---|---|---|
| 80 | nginx HTTP | 监听公网 |
| 443 | nginx HTTPS | SSL 终止 |
| 7777 | nongshitong-server (Spring Boot) | 后端 API 端口,详见 [[architecture-deployment]] |
| 3306 | MySQL | **不在本机**,走阿里云 RDS(凭据不进 vault) |
| 6379 | Redis | **不在本机**,在 `47.108.208.25` |
| 5672 | RabbitMQ | **不在本机**,在 `47.108.208.25`(可选) |

## nginx

| 项 | 值 |
|---|---|
| nginx 实际生效路径 | `/usr/local/nginx/conf/` |
| nginx 主配置 | `/usr/local/nginx/conf/nginx.conf` |
| vhost 配置 | `/usr/local/nginx/conf/conf.d/nong.hbnongfengyuan.cn.conf` |
| **不要写到** | `/etc/nginx/conf.d/` ← 后者被注释掉,写了不生效 |
| 静态文件目录(H5) | `/usr/local/nginx/html/nong/` |
| H5 部署 base | `/nong/`(即 URL 前缀 `/nong/...`) |

### reload 命令(避开默认路径陷阱)

默认 `nginx -t` 会走 `/etc/nginx/nginx.conf` 报 `worker_processes` 错误。**必须显式指定路径**:

```bash
nginx -t -c /usr/local/nginx/conf/nginx.conf \
  && nginx -s reload -c /usr/local/nginx/conf/nginx.conf
```

## nongshitong-server (Spring Boot jar)

| 项 | 值 |
|---|---|
| 服务部署根 | `/opt/project/nongshitong-server/` |
| jar 路径 | `/opt/project/nongshitong-server/nongshitong-starter-1.0.0-SNAPSHOT.jar` |
| 启动脚本 | `/opt/project/nongshitong-server/start.sh`(用根目录的 start.sh,**不是 target/**) |
| 进程特征 | `nongshitong-starter`,可用 `pkill -9 -f nongshitong-starter` 杀旧进程 |
| 端口 | `7777`(本机内网,经 nginx 反代对外) |
| 框架 | Spring Boot 3.5.16 + Erupt 2.3.0 + MySQL 8 + DDD |
| 部署模式 | 单机无 Docker |

### 启动流程

```bash
# 首次部署
cd /opt/project/nongshitong-server
chmod +x start.sh
sh start.sh 17   # 17 = 构建号 / 版本参数

# 重启
pkill -9 -f nongshitong-starter
sleep 3
sh start.sh 17
```

详见 [[部署脚本-README]]。

## 关联资料

- 架构图 / 集群 / 灾备 → [[architecture-deployment]]
- 启动脚本细节 → [[部署脚本-README]]
- Redis 部署手册 → [[部署脚本-REDIS部署手册]]
- 项目工作目录:`E:/workspace/nongshitong/`(`nongshitong/` docs + `nongshitong-server/` + `nongshitong-uniapp/`)

## 凭据(不在本文件)

以下凭据类信息**不写入 vault**,如需访问回查 Hermes MEMORY/USER:

- 阿里云 RDS endpoint / 密码
- 微信公众号 AppID / 校验文件路径
- SSH key(免密,无密码字段)

## 维护注意

- 不要把 nginx 配置写到 `/etc/nginx/conf.d/`,写了不生效
- `nginx -t` / `nginx -s reload` 必须 `-c /usr/local/nginx/conf/nginx.conf`,否则走错配置
- `start.sh` 用 `/opt/project/nongshitong-server/start.sh`,**不是 `target/` 下的同名文件**
- 改本服务器前必须先和 `47.108.208.25` 区分清楚(那台跑 Redis/RabbitMQ)
