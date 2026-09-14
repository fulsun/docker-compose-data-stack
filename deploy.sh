#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# Arcane 一键部署脚本
# 功能：创建 Docker 网络、解析并拉取所有镜像、启动 Arcane 面板
# 说明：镜像信息读取各项目的 compose.yaml，不在此写死
# ============================================================

NETWORK_NAME="arcane"

# ============================================================
# 国内镜像映射（可选）：键 = compose.yaml 中的镜像名
# 配置后脚本优先从国内地址拉取，再 docker tag 回源镜像名
# ============================================================
declare -A MIRRORS=(
  ["clickhouse/clickhouse-server:25.5.6"]="swr.cn-north-4.myhuaweicloud.com/ddn-k8s/docker.io/clickhouse/clickhouse-server:25.5.6"
  ["redis:7"]="swr.cn-north-4.myhuaweicloud.com/ddn-k8s/docker.io/redis:7.4.7-alpine"
  ["mongo:8.0"]="swr.cn-north-4.myhuaweicloud.com/ddn-k8s/docker.io/mongo:8.0.9"
  ["nacos/nacos-server:v2.3.2"]="swr.cn-north-4.myhuaweicloud.com/ddn-k8s/docker.io/nacos/nacos-server:v2.3.2-slim"
  ["apache/flink:1.20.1-scala_2.12-java17"]="swr.cn-north-4.myhuaweicloud.com/ddn-k8s/docker.io/apache/flink:1.20.1-scala_2.12-java17"
  ["apache/rocketmq:5.2.0"]="swr.cn-north-4.myhuaweicloud.com/ddn-k8s/docker.io/apache/rocketmq:5.2.0"
  ["apacherocketmq/rocketmq-dashboard:2.1.0"]="swr.cn-north-4.myhuaweicloud.com/ddn-k8s/docker.io/apacherocketmq/rocketmq-dashboard:2.1.0"
  ["xuxueli/xxl-job-admin:3.4.0"]="swr.cn-north-4.myhuaweicloud.com/ddn-k8s/docker.io/xuxueli/xxl-job-admin:3.4.0"
  ["mysql:8.4.8"]="swr.cn-north-4.myhuaweicloud.com/ddn-k8s/docker.io/mysql:8.4.8"
)

cd "$(dirname "$0")"

# 拉取单个镜像：有国内地址则优先，失败回退官方源
pull_image() {
  local img="$1"
  local mirror="${MIRRORS[$img]:-}"
  if [[ -n "$mirror" ]]; then
    echo "    国内镜像: ${mirror}"
    if docker pull "${mirror}" && docker tag "${mirror}" "${img}"; then
      echo "    已 tag 为: ${img}"
      docker rmi "${mirror}" >/dev/null 2>&1 || true
      return 0
    fi
    echo "    [警告] 国内镜像拉取失败，回退官方源"
  fi
  docker pull "${img}"
}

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
# 2. 解析 compose 并拉取镜像
# ----------------------------------------------------------
echo ""
echo ">>> [2/3] 解析 compose.yaml 并拉取镜像..."
declare -A SEEN=()
for file in compose.yaml projects/*/compose.yaml; do
  [[ -f "$file" ]] || continue
  while IFS= read -r img; do
    [[ -z "$img" || -n "${SEEN[$img]:-}" ]] && continue
    SEEN[$img]=1
    echo "    拉取: ${img}"
    pull_image "${img}"
  done < <(grep -E '^[[:space:]]*image:' "$file" | sed -E 's/^[[:space:]]*image:[[:space:]]*//')
done
echo "    共 ${#SEEN[@]} 个镜像，全部就绪"

# ----------------------------------------------------------
# 3. 启动 Arcane 面板
# ----------------------------------------------------------
echo ""
echo ">>> [3/3] 启动 Arcane 面板..."
docker compose up -d arcane
echo "    Arcane 已启动，访问地址: http://localhost:3552"

echo ""
echo ">>> 部署完成！"