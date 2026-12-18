#!/usr/bin/env bash
# 한 번만 실행: nginx 설정을 깔고 블루를 활성으로 둔다.
set -euo pipefail
cd "$(dirname "$0")"
source ./config.sh

$SUDO cp nginx/seat.conf /etc/nginx/conf.d/seat.conf
echo "server 127.0.0.1:${BLUE_PORT};" | $SUDO tee "$ACTIVE_FILE" >/dev/null
$SUDO nginx -t
$SUDO nginx -s reload 2>/dev/null || $SUDO service nginx start
echo "nginx 설정 완료: :${PROXY_PORT} -> 블루(:${BLUE_PORT})"
