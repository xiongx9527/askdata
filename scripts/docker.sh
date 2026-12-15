#!/usr/bin/env bash
set -euo pipefail
# askdata-server Docker 部署：build / up / down / restart / status / log
# 用法: ./scripts/docker.sh {build|up|down|restart|status|log}
#   build    构建 askdata-server:latest 镜像（前置：web/dist 已构建、m2repo 可用）
#   up       启动 compose 全部服务（应用 + MySQL + Redis + MinIO + Qdrant）
#   down     停止并移除 compose 服务（保留数据卷）
#   restart  重启 compose 服务
#   status   查看 compose 服务状态
#   log      实时跟踪应用日志
# 可覆盖变量：
#   M2REPO   宿主 Maven 本地仓库（默认读 ~/.m2/settings.xml 的 localRepository，否则 ~/.m2/repository）
#   IMAGE    镜像名（默认 askdata-server:latest）
APP_HOME="$(cd "$(dirname "$0")/.." && pwd)"
COMPOSE_FILE="$APP_HOME/deploy/docker/docker-compose.yml"
DOCKERFILE="$APP_HOME/deploy/docker/Dockerfile"
IMAGE="${IMAGE:-askdata-server:latest}"

# 解析宿主 Maven 仓库：优先 settings.xml 的 localRepository，回退默认路径
if [ -z "${M2REPO:-}" ]; then
  if [ -f "$HOME/.m2/settings.xml" ]; then
    M2REPO="$(sed -n 's:.*<localRepository>\([^<]*\)</localRepository>.*:\1:p' "$HOME/.m2/settings.xml" | head -1)"
  fi
  if [ -z "${M2REPO:-}" ]; then M2REPO="$HOME/.m2/repository"; fi
fi

compose() { docker compose -f "$COMPOSE_FILE" "$@"; }

build() {
  if [ ! -d "$APP_HOME/askdata-server/web/dist" ]; then
    echo "前端产物缺失：请先执行 cd askdata-server/web && npm install && npm run build" >&2
    exit 1
  fi
  echo "==> building $IMAGE (M2REPO=$M2REPO)"
  cd "$APP_HOME"
  DOCKER_BUILDKIT=1 docker buildx build \
    -f "$DOCKERFILE" \
    --build-context "m2repo=$M2REPO" \
    -t "$IMAGE" .
}

case "${1:-}" in
  build)   build ;;
  up)      compose up -d ;;
  down)    compose down ;;
  restart) compose down; compose up -d ;;
  status)  compose ps ;;
  log)     compose logs -f askdata ;;
  *) echo "用法: $0 {build|up|down|restart|status|log}"; exit 1 ;;
esac
