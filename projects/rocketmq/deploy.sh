#!/bin/bash
set -e

# ============ 配置区 ============
BROKER_IP="192.168.61.10"          # 宿主机 IP（Broker 对外广播地址）
NETWORK="arcane"                    # 使用的 docker 网络
BASE_DIR="/usr/local/rocketmq"      # 数据/日志/配置目录
RMQ_IMAGE="apache/rocketmq:5.2.0"
CONSOLE_IMAGE="apacherocketmq/rocketmq-dashboard:2.1.0"
ENABLE_PROXY="true"                 # 是否启用 5.x proxy（8081）
# ===============================

NAMESRV_NAME="mqnamesrv"
BROKER_NAME="mqbroker"
CONSOLE_NAME="mqconsole"

# 1. 创建网络
docker network inspect "$NETWORK" >/dev/null 2>&1 || docker network create "$NETWORK"

# 2. 创建目录
mkdir -p "$BASE_DIR"/nameserver/logs
mkdir -p "$BASE_DIR"/broker/logs
mkdir -p "$BASE_DIR"/broker/store
mkdir -p "$BASE_DIR"/broker/conf

# 3. 创建 Broker 配置文件
cat > "$BASE_DIR"/broker/conf/broker.conf <<EOF
brokerClusterName=DefaultCluster
brokerName=broker-a
brokerId=0
brokerIP1=$BROKER_IP
namesrvAddr=$NAMESRV_NAME:9876
listenPort=10911
autoCreateTopicEnable=true
autoCreateSubscriptionGroup=true
brokerRole=ASYNC_MASTER
flushDiskType=ASYNC_FLUSH
deleteWhen=04
fileReservedTime=48
storePathRootDir=/home/rocketmq/store
storePathCommitLog=/home/rocketmq/store/commitlog
storePathConsumeQueue=/home/rocketmq/store/consumequeue
storePathIndex=/home/rocketmq/store/index
storeCheckpoint=/home/rocketmq/store/checkpoint
abortFile=/home/rocketmq/store/abortFile
EOF

# 4. 权限修复
# apache/rocketmq:5.2.0 容器内默认用户为 rocketmq(uid=3000,gid=3000)
chown -R 3000:3000 "$BASE_DIR"
chmod -R u+rwX,go+rX "$BASE_DIR"
chmod 644 "$BASE_DIR"/broker/conf/broker.conf

# 5. 清理同名旧容器
docker rm -f "$NAMESRV_NAME" "$BROKER_NAME" "$CONSOLE_NAME" >/dev/null 2>&1 || true

# 6. 启动 NameServer
docker run -d --name "$NAMESRV_NAME" \
  --network "$NETWORK" \
  -p 9876:9876 \
  -v "$BASE_DIR/nameserver/logs:/home/rocketmq/logs" \
  -e "JAVA_OPT_EXT=-server -Xms256m -Xmx256m" \
  "$RMQ_IMAGE" nameserver

# 等待 NameServer 启动
sleep 8

# 7. 启动 Broker
PROXY_ARG=""
[ "$ENABLE_PROXY" = "true" ] && PROXY_ARG="--enable-proxy"

docker run -d --name "$BROKER_NAME" \
  --network "$NETWORK" \
  -p 10909:10909 -p 10911:10911 -p 8081:8081 \
  -v "$BASE_DIR/broker/logs:/home/rocketmq/logs" \
  -v "$BASE_DIR/broker/store:/home/rocketmq/store" \
  -v "$BASE_DIR/broker/conf/broker.conf:/home/rocketmq/conf/broker.conf" \
  -e "JAVA_OPT_EXT=-server -Xms512m -Xmx512m" \
  -e "NAMESRV_ADDR=$NAMESRV_NAME:9876" \
  "$RMQ_IMAGE" broker -c /home/rocketmq/conf/broker.conf $PROXY_ARG

# 等待 Broker 启动
sleep 12

# 8. 启动 Console（host 网络）
docker run -d --name "$CONSOLE_NAME" \
  --network host \
  -e "JAVA_OPTS=-Xmx256M -Xms256M -Xmn128M -Drocketmq.namesrv.addr=127.0.0.1:9876 -Dcom.rocketmq.sendMessageWithVIPChannel=false" \
  "$CONSOLE_IMAGE"

echo "========== 部署完成 =========="
echo "NameServer : $BROKER_IP:9876"
echo "Broker     : $BROKER_IP:10911"
echo "Proxy      : $BROKER_IP:8081 (enable-proxy=$ENABLE_PROXY)"
echo "Console    : http://$BROKER_IP:8082"
echo "============================"
echo "查看日志: docker logs -f $BROKER_NAME"
echo "集群状态: docker exec $NAMESRV_NAME sh -c 'cd /home/rocketmq/rocketmq-5.2.0/bin && ./mqadmin clusterList -n 127.0.0.1:9876'"
