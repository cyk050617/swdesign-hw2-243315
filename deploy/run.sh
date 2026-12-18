#!/usr/bin/env bash
# 블루(v0.1.0)와 그린(v0.2.0) 컨테이너를 서로 다른 포트로 함께 띄운다.
#   ./run.sh                     블루, 그린 모두 실행
#   FEATURE_FLOOR=1 ./run.sh green   그린만 다시 띄우며 기능 깃발 켜기 (이미지 재빌드 없음)
set -euo pipefail
cd "$(dirname "$0")"
source ./config.sh

FLAG="${FEATURE_FLOOR:-0}"

start() { # 이름 판번호 포트 [추가 인자...]
  local name=$1 ver=$2 port=$3; shift 3
  docker rm -f "$name" >/dev/null 2>&1 || true
  docker run -d --name "$name" --restart unless-stopped \
    -p "${port}:8000" "$@" "${IMAGE}:${ver}" >/dev/null
  echo "$name  ${IMAGE}:${ver}  -> :${port}  $*"
}

target="${1:-all}"
if [ "$target" = all ] || [ "$target" = blue ]; then
  start seat-blue "$BLUE_VERSION" "$BLUE_PORT"
fi
if [ "$target" = all ] || [ "$target" = green ]; then
  start seat-green "$GREEN_VERSION" "$GREEN_PORT" -e "FEATURE_FLOOR=${FLAG}"
fi
