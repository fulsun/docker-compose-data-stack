# Arcane Docker Compose 项目

基础设施 Docker Compose 项目，通过 [Arcane](https://getarcane.app) 管理。

## 项目结构

```
arcane/
├── compose.yaml                # Arcane 管理面板 (3552)
├── data/                       # Arcane 本地持久化数据
└── projects/
    ├── mysql/                  # MySQL 8 (3306)
    ├── redis/                  # Redis 7 (6379)
    ├── nacos/                  # Nacos 2.3.2 (8848)
    ├── rocketmq/               # RocketMQ 5.2.0 (9876/10909/10911)
    │   └── broker.conf
    └── xxl-job/                # XXL-Job Admin 2.4.1 (18081)
```

## 网络

所有服务共享 `arcane` 网络，通过容器名互通。

## 启动顺序

```bash
# 1. 启动 MySQL（首次会初始化 nacos / xxl_job 库和表）
cd projects/mysql && docker compose up -d

# 2. 启动其余服务
cd projects/redis   && docker compose up -d
cd projects/nacos   && docker compose up -d
cd projects/rocketmq && docker compose up -d
cd projects/xxl-job && docker compose up -d

# 3. 启动 Arcane 管理面板
cd ../.. && docker compose up -d
```

## 服务详情

### MySQL
| 配置 | 值 |
|------|-----|
| 端口 | 3306 |
| root 密码 | 123456 |
| 字符集 | utf8mb4 |
| lower_case_table_names | 1 |
| 远程连接 | 已放通 root@% |

预建数据库：
- `nacos` — Nacos 配置中心
- `xxl_job` — XXL-Job 调度中心

### Redis
| 配置 | 值 |
|------|-----|
| 端口 | 6379 |

### Nacos
| 配置 | 值 |
|------|-----|
| 端口 | 8848 |
| 模式 | standalone（MySQL 持久化） |
| 认证 | 已启用 |

### RocketMQ
| 组件 | 端口 |
|------|------|
| NameServer | 9876 |
| Broker | 10909 / 10911 |
| Dashboard | 8082 |

> Dashboard 容器的前端编译时写死了 API 地址 `http://localhost:8082`，因此容器端口 8082 必须直接映射到 host 同一端口（不能改映射），否则浏览器 JS 无法正确请求后端 API。

### XXL-Job
| 配置 | 值 |
|------|-----|
| 访问地址 | http://localhost:18081/xxl-job-admin |
| 默认账号 | admin |
| 默认密码 | 123456 |

数据库连接等参数通过 `projects/xxl-job/.env` 配置。修改后需重启：

```bash
cd projects/xxl-job && docker compose up -d
```

## 镜像下载与加速

- 搜索/下载镜像：https://docker.aityp.com/
- 镜像加速（registry mirror）：`https://docker.1ms.run`

```bash
# 配置 Docker 镜像加速
echo '{"registry-mirrors":["https://docker.1ms.run"]}' | sudo tee /etc/docker/daemon.json
sudo systemctl restart docker
```

## 初始化说明

### 首次部署
MySQL init 脚本只在**数据目录为空**时执行一次。如需重新初始化：

```bash
# 删除 MySQL 数据卷（会丢失数据！）
docker compose -f projects/mysql/compose.yaml down -v
docker compose -f projects/mysql/compose.yaml up -d
```

### MySQL init 脚本
- `init/init.sql` — 创建 `nacos` 数据库
- `init/tables_xxl_job.sql` — 创建 `xxl_job` 数据库及其全部表结构和默认数据
- `init/remote.sql` — 放通 root 远程连接

## .gitignore

- `data/` — Arcane 本地持久数据，不提交
- `.env` — 环境变量（含密码等敏感信息），不提交
