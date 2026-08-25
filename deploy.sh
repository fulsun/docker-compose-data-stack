#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# Arcane 一键部署脚本
# 功能：创建 Docker 网络、拉取所有镜像、启动 Arcane 面板
# ============================================================

NETWORK_NAME="arcane"

# 所有项目需要的镜像
IMAGES=(
  ghcr.io/getarcaneapp/arcane:latest
  mysql:8.4.8
  redis:7
  mongo:8.0
  nacos/nacos-server:v2.3.2
  clickhouse/clickhouse-server:25.5.6
  apache/flink:1.20.1-scala_2.12-java17
  apache/rocketmq:5.2.0
  apacherocketmq/rocketmq-dashboard:2.1.0
  xuxueli/xxl-job-admin:3.4.0
  linshellfeng/datax_web:3.0.1
  ghcr.milu.moe/lehhair/opencodeui-frontend:latest
)

cd "$(dirname "$0")"

# ----------------------------------------------------------
# 1. 创建 Docker 网络
# ----------------------------------------------------------
echo ">>> [1/3] 创建 Docker 网络: ${NETWORK_NAME}"
if docker network inspect "${NETWORK_NAME}" &>/dev/null; then
  echo "    网络 '${NETWORK_NAME}' 已存在，跳过创建"
else
  docker network create "${NETWORK_NAME}"
  echo "    网络 '${NETWORK_NAME}' 创建成功"
fi

# ----------------------------------------------------------
# 2. 拉取所有项目镜像
# ----------------------------------------------------------
echo ""
echo ">>> [2/3] 拉取项目镜像..."
for img in "${IMAGES[@]}"; do
  echo "    拉取: ${img}"
  docker pull "${img}"
done
echo "    所有镜像拉取完成"

# ----------------------------------------------------------
# 3. 启动 Arcane 面板
# ----------------------------------------------------------
echo ""
echo ">>> [3/3] 启动 Arcane 面板..."
docker compose up -d arcane
echo "    Arcane 已启动，访问地址: http://localhost:3552"

echo ""
echo ">>> 部署完成！"
