```sh

1. 命令行直接拉取（免配置推荐）

无需更改服务器任何底层配置文件，直接在镜像名称前拼接加速前缀即可极速拉取：


```sh
# 1. 官方 Docker Hub 基础镜像 (library/ 默认分组)
docker pull gh-proxy.org/docker/nginx:latest
docker pull gh-proxy.org/docker/ubuntu:22.04

# 2. 带系统架构前缀镜像
docker pull gh-proxy.org/docker/amd64/nginx:latest

# 3. Docker Hub 第三方开源镜像
docker pull gh-proxy.org/docker/cleverest/crproxy
docker pull gh-proxy.org/docker/adguard/adguardhome
docker pull gh-proxy.org/docker/docker.io/adguard/adguardhome

# 4. Google 容器注册表 (GCR)
docker pull gh-proxy.org/docker/gcr.io/kaniko-project/executor:debug

# 5. GitHub 容器注册表 (GHCR)
docker pull gh-proxy.org/docker/ghcr.io/openfaas/queue-worker

# 6. 新版 Kubernetes 镜像仓库 (registry.k8s.io)
docker pull gh-proxy.org/docker/registry.k8s.io/kube-apiserver:v1.30.0

# 7. 旧版 Kubernetes 镜像仓库 (k8s.gcr.io)
docker pull gh-proxy.org/docker/k8s.gcr.io/etcd:3.5.7-0

# 8. Red Hat Quay 镜像库 (quay.io)
docker pull gh-proxy.org/docker/quay.io/calico/cni

# 9. Microsoft 容器注册表 (MCR)
docker pull gh-proxy.org/docker/mcr.microsoft.com/powershell

# 10. Elastic 镜像注册表
docker pull gh-proxy.org/docker/docker.elastic.co/elasticsearch/elasticsearch:8.1.0

# 11. NVIDIA GPU NGC 注册表
docker pull gh-proxy.org/docker/nvcr.io/nvidia/cuda:12.1.0-runtime-ubuntu20.04

# 12. AWS ECR Public 镜像
docker pull gh-proxy.org/docker/public.ecr.aws/nginx/nginx:latest

# 13. GitLab 容器注册表
docker pull gh-proxy.org/docker/registry.gitlab.com/gitlab-org/cli:v1.45.0

# 14. Red Hat Universal Base Images (UBI)
docker pull gh-proxy.org/docker/registry.access.redhat.com/ubi8/ubi:latest

# 15. Oracle 容器注册表
docker pull gh-proxy.org/docker/container-registry.oracle.com/os/oraclelinux:8

# 16. SUSE / openSUSE 镜像
docker pull gh-proxy.org/docker/registry.suse.com/suse/sle15:latest
docker pull gh-proxy.org/docker/registry.opensuse.org/opensuse/tumbleweed:latest

