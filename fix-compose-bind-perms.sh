#!/usr/bin/env bash

# 自动修复 docker compose bind mount 权限
# 挂载目录 775、文件 664，兼容 Arcane (PUID:PGID=1000:1000) 与容器内非root用户同时访问

PROJECTS_DIR="/root/Arcane/projects"
cd "$PROJECTS_DIR" || exit 1

echo "[INFO] 开始扫描并修复 bind mount 权限..."
echo "--------------------------------------------"

ARCANE_GID=1000

fix_file() {
  local file="$1"
  local c_uid="$2"
  local c_gid="$3"
  local desc="$4"

  if [ -f "$file" ]; then
    chown "${c_uid}:${ARCANE_GID}" "$file"
    chmod 664 "$file"
    echo "[FIXED] $desc -> $file (${c_uid}:${ARCANE_GID}, 664)"
  else
    echo "[SKIP]  $desc -> $file (文件不存在)"
  fi
}

fix_dir() {
  local dir="$1"
  local c_uid="$2"
  local c_gid="$3"
  local desc="$4"

  if [ -d "$dir" ]; then
    chown -R "${c_uid}:${ARCANE_GID}" "$dir"
    find "$dir" -type d -exec chmod 775 {} \;
    find "$dir" -type f -exec chmod 664 {} \;
    echo "[FIXED] $desc -> $dir (${c_uid}:${ARCANE_GID}, 775/664)"
  else
    echo "[SKIP]  $desc -> $dir (目录不存在)"
  fi
}

# RocketMQ
fix_file "./rocketmq/broker.conf" 3000 3000 "RocketMQ broker.conf"
fix_file "./rocketmq/rmq-proxy.json" 3000 3000 "RocketMQ rmq-proxy.json"

# Redis
fix_file "./redis/redis.conf" 999 999 "Redis redis.conf"

# MySQL
fix_file "./mysql/my.cnf" 999 999 "MySQL my.cnf"
fix_dir "./mysql/init" 999 999 "MySQL init 目录"

# MongoDB
fix_dir "./mongodb/init" 999 999 "MongoDB init 目录"

# Flink (user: root)
fix_dir "./flink120/flink-data" 0 0 "Flink flink-data"
fix_dir "./flink120/flink-logs" 0 0 "Flink flink-logs"
fix_dir "./flink120/flink-conf" 0 0 "Flink flink-conf"

# RocketMQ 5
fix_dir "./rocketmq5/data/namesrv/logs" 3000 3000 "RocketMQ5 namesrv logs"
fix_dir "./rocketmq5/data/broker/logs" 3000 3000 "RocketMQ5 broker logs"
fix_file "./rocketmq5/data/broker/conf/broker.conf" 3000 3000 "RocketMQ5 broker.conf"

# ClickHouse
if [ -f "./clickhouse-server/.env" ]; then
  source ./clickhouse-server/.env 2>/dev/null
fi
if [ -n "$CLICKHOUSE_CONFIG" ]; then
  case "$CLICKHOUSE_CONFIG" in
    /*) cfg="$CLICKHOUSE_CONFIG" ;;
    ./*) cfg="./clickhouse-server/${CLICKHOUSE_CONFIG#./}" ;;
    *) cfg="./clickhouse-server/$CLICKHOUSE_CONFIG" ;;
  esac
  fix_file "$cfg" 101 101 "ClickHouse config"
else
  for cfg in ./clickhouse-server/*.xml ./clickhouse-server/config.d/*.xml; do
    [ -f "$cfg" ] && fix_file "$cfg" 101 101 "ClickHouse $(basename "$cfg")"
  done
fi

echo "--------------------------------------------"
echo "[DONE] 权限修复完成（挂载目录 775、文件 664）"
