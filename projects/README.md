# Docker Compose 项目

这是一个基于 Docker Compose 的多服务项目，包含以下服务：

- ClickHouse Server
- Flink 1.20
- MySQL
- Nacos
- Redis
- RocketMQ
- XXL-Job
- OpenCodeUI

## 项目结构

```
├── clickhouse-server/
│   ├── .env                # ClickHouse 环境变量
│   ├── compose.yaml        # ClickHouse Docker Compose 配置
│   ├── config/             # ClickHouse 配置文件
│   ├── data/               # ClickHouse 数据目录
│   └── logs/               # ClickHouse 日志目录
├── flink120/
│   ├── .env                # Flink 环境变量
│   ├── compose.yaml        # Flink Docker Compose 配置
│   ├── flink-conf/         # Flink 配置文件
│   ├── flink-data/         # Flink 数据目录
│   └── flink-logs/         # Flink 日志目录
├── mysql/
│   ├── .env                # MySQL 环境变量
│   ├── compose.yaml        # MySQL Docker Compose 配置
│   ├── conf/               # MySQL 配置文件
│   ├── data/               # MySQL 数据目录
│   └── logs/               # MySQL 日志目录
├── nacos/
│   ├── .env                # Nacos 环境变量
│   └── compose.yaml        # Nacos Docker Compose 配置
├── redis/
│   ├── compose.yaml        # Redis Docker Compose 配置
│   └── redis.conf          # Redis 配置文件
├── rocketmq/
│   ├── .env                # RocketMQ 环境变量
│   ├── compose.yaml        # RocketMQ Docker Compose 配置
│   ├── broker.conf         # Broker 配置文件
│   └── rmq-proxy.json      # RocketMQ Proxy 配置
├── xxl-job/
│   ├── .env                # XXL-Job 环境变量
│   └── compose.yaml        # XXL-Job Docker Compose 配置
├── opencodeui/
│   └── compose.yaml        # OpenCodeUI Docker Compose 配置
├── metapi/
│   └── data/               # MetaAPI 数据目录
├── .env.global             # 全局环境变量
├── .gitignore              # Git 忽略文件
└── README.md               # 项目说明文件
```

## 快速开始

### 前提条件

- Docker 已安装并运行
- Docker Compose 已安装

### 运行服务

1. **运行 ClickHouse 服务**
   ```bash
   cd clickhouse-server
   docker-compose -f compose.yaml up -d
   ```

2. **运行 Flink 服务**
   ```bash
   cd flink120
   docker-compose -f compose.yaml up -d
   ```

3. **运行 MySQL 服务**
   ```bash
   cd mysql
   docker-compose -f compose.yaml up -d
   ```

### 停止服务

1. **停止 ClickHouse 服务**
   ```bash
   cd clickhouse-server
   docker-compose -f compose.yaml down
   ```

2. **停止 Flink 服务**
   ```bash
   cd flink120
   docker-compose -f compose.yaml down
   ```

3. **停止 MySQL 服务**
   ```bash
   cd mysql
   docker-compose -f compose.yaml down
   ```

## 服务配置

### ClickHouse Server
- **配置文件**：`clickhouse-server/config/`
- **数据目录**：`clickhouse-server/data/`
- **日志目录**：`clickhouse-server/logs/`
- **环境变量**：`clickhouse-server/.env`

### Flink 1.20
- **配置文件**：`flink120/flink-conf/`
- **数据目录**：`flink120/flink-data/`
- **日志目录**：`flink120/flink-logs/`
- **环境变量**：`flink120/.env`

### MySQL
- **配置文件**：`mysql/conf/`
- **数据目录**：`mysql/data/`
- **日志目录**：`mysql/logs/`
- **环境变量**：`mysql/.env`

### Nacos
- **端口**：8848 (主端口), 9848 (gRPC 端口)
- **镜像**：nacos/nacos-server:v2.3.2
- **环境变量**：`nacos/.env`

### Redis
- **端口**：6379
- **镜像**：redis:7
- **配置文件**：`redis/redis.conf`

### RocketMQ
- **组件**：NameServer, Broker, Console
- **镜像**：apache/rocketmq:5.2.0
- **端口**：9876 (NameServer), 10909/10911 (Broker), 18082 (Console)
- **配置文件**：`rocketmq/broker.conf`, `rocketmq/rmq-proxy.json`
- **环境变量**：`rocketmq/.env`

### XXL-Job
- **端口**：18081
- **镜像**：xuxueli/xxl-job-admin:3.4.0
- **依赖**：MySQL (需要配置数据库连接)
- **环境变量**：`xxl-job/.env`

### OpenCodeUI
- **端口**：3000
- **镜像**：ghcr.milu.moe/lehhair/opencodeui-frontend:latest
- **网络模式**：host

## 环境变量

项目使用以下环境变量文件：
- `.env.global` - 全局环境变量
- 每个服务目录下的 `.env` - 服务特定的环境变量

## 注意事项

1. **数据持久化**：所有服务的数据都存储在各自的 `data/` 目录或 Docker 卷中，确保这些目录有适当的权限。

2. **配置修改**：修改配置文件后，需要重启相应的服务以应用更改。

3. **端口冲突**：确保服务使用的端口未被其他应用程序占用。

4. **安全**：在生产环境中，建议修改默认密码和配置以提高安全性。

5. **资源限制**：根据服务器资源情况，可能需要调整 Docker Compose 配置中的资源限制。

6. **网络**：所有服务都连接到 `arcane` 外部网络，确保该网络已创建：
   ```bash
   docker network create arcane
   ```

## 故障排查

### 查看服务日志

1. **查看 ClickHouse 日志**
   ```bash
   cd clickhouse-server
   docker-compose -f compose.yaml logs
   ```

2. **查看 Flink 日志**
   ```bash
   cd flink120
   docker-compose -f compose.yaml logs
   ```

3. **查看 MySQL 日志**
   ```bash
   cd mysql
   docker-compose -f compose.yaml logs
   ```

### 检查服务状态

```bash
docker ps
```

## 贡献

欢迎提交问题和改进建议！

## 许可证

本项目使用 MIT 许可证。