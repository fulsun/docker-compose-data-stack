# Arcane Docker Compose 项目

基础设施 Docker Compose 项目，通过 [Arcane](https://getarcane.app) 管理。
```sh
# # You can use OpenSSL in your terminal to generate the secrets
# echo "      - ENCRYPTION_KEY=$(openssl rand -hex 32)"
# echo "      - JWT_SECRET=$(openssl rand -hex 32)
# 默认用户名密码： arcane/arcane-admin

> **密码安全提示**：各项目 `.env` 默认使用弱密码 `123456`（mysql/mongodb/nacos/xxl-job 等），生产环境请务必先修改 `.env` 中的密码后再启动，并保持各项目引用（如 nacos、xxl-job 指向 MySQL）一致。

docker create network arcane

sudo usermod -aG docker $USER && getent group docker && newgrp docker
```

## 项目结构

```
arcane/
├── compose.yaml                # Arcane 管理面板 (3552)
├── data/                       # Arcane 本地持久化数据
└── projects/
    ├── mysql/                  # MySQL 8 (3306)
    ├── redis/                  # Redis 7 (6379)
    ├── mongodb/                # MongoDB 8.0 (27017)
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
cd projects/mongodb && docker compose up -d
cd projects/datax   && docker compose up -d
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

### MongoDB
| 配置 | 值 |
|------|-----|
| 端口 | 27017 |
| root 账号 | admin（`.env` 中 `MONGO_INITDB_ROOT_USERNAME`） |
| root 密码 | 123456（`.env` 中 `MONGO_INITDB_ROOT_PASSWORD`） |
| 镜像 | mongo:8.0 |

连接串示例：

```
mongodb://admin:123456@localhost:27017/?authSource=admin
```

> `init/` 目录下的 `.js`/`.sh` 脚本仅在数据目录为空时执行一次，可用于预建数据库和用户。

### DataX-Web
| 配置 | 值 |
|------|-----|
| 访问地址 | http://localhost:9527/index.html |
| 默认账号 | admin |
| 默认密码 | 123456 |
| 镜像 | linshellfeng/datax_web:3.0.1（内置 DataX 3.0 + DataX-Web 2.1.2） |

依赖 MySQL 中的 `datax_web_db` 库，连接信息在 `config/bootstrap.properties`。首次部署需先导入表结构：

```bash
docker exec -i mysql mysql -uroot -p123456 < projects/datax/init-datax_web.sql
cd projects/datax && docker compose up -d
```

> 任务 json 存放在 `jobs/` 目录（挂载到容器 `/home/jobs`），命令行手动执行任务：
> `docker exec datax-web bash -c "cd /home/datax/datax && python bin/datax.py /home/jobs/xxx.json"`

### Nacos
| 配置 | 值 |
|------|-----|
| 端口 | 8848（HTTP）, 9848（gRPC） |
| 模式 | standalone（MySQL 持久化） |
| 认证 | 已启用（默认账号密码 `nacos`/`nacos`） |

> Nacos v2.x 客户端注册使用 gRPC（9848 端口），Docker 需一并暴露 9848。

### RocketMQ
| 组件 | 端口 |
|------|------|
| NameServer | 9876 |
| Broker（Remoting） | 10909 / 10911 |
| Proxy（gRPC） | 8081 |
| Dashboard | 8082 |

> RocketMQ 5.x Java 客户端（`rocketmq-client-java`）默认通过 gRPC 连接 Proxy 端口 8081，非传统 Remoting 端口。

关键配置点：

1. **`mqbroker` 启动必须加 `--enable-proxy`** — 否则 Broker 不会启动内嵌 Proxy。
2. **`broker.conf` 开启 `proxyEnable=true`** — 启用 Proxy 能力。
3. **Proxy TLS** — 客户端默认开启 TLS，需服务端配合：
   - 生成自签证书挂载到容器 `certs/`
   - `broker.conf` 配置 `proxyTlsEnable=true`、`tlsConfigServerCertPath`、`tlsConfigServerKeyPath`
4. **端口 8081** 必须在 compose 中暴露，供宿主机客户端访问。

```bash
# 生成自签证书
cd projects/rocketmq
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout certs/server.key -out certs/server.crt \
  -subj "/CN=rocketmq" \
  -addext "subjectAltName=DNS:localhost,DNS:rmq-broker,IP:127.0.0.1"
```

> Dashboard 容器的前端编译时写死了 API 地址 `http://localhost:8082`，因此容器端口 8082 必须直接映射到 host 同一端口（不能改映射），否则浏览器 JS 无法正确请求后端 API。

### XXL-Job
| 配置 | 值 |
|------|-----|
| 访问地址 | http://localhost:18081/xxl-job-admin |
| 默认账号 | admin |
| 默认密码 | 123456 |
| accessToken | 通过 `.env` 中 `ACCESS_TOKEN` 配置 |

> 执行器注册时，客户端和服务端的 `accessToken` 必须一致，否则返回 500 `The access token is wrong.`。

数据库连接、accessToken 等参数通过 `projects/xxl-job/.env` 配置。修改后需重启：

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
