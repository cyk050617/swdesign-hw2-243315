#!/usr/bin/env bash
# 블루그린 전환 스크립트.
#   ./switch.sh green   그린으로 전환
#   ./switch.sh blue    블루로 되돌리기
# 대상의 /health를 먼저 확인하고, 정상일 때만 nginx가 가리키는 곳을 바꾼 뒤 reload 한다.
set -euo pipefail
cd "$(dirname "$0")"
source ./config.sh

color="${1:?사용법: $0 blue|green}"
case "$color" in
  blue)  port=$BLUE_PORT ;;
  green) port=$GREEN_PORT ;;
  *) echo "blue 또는 green 만 됩니다" >&2; exit 2 ;;
esac

t0=$(date +%s%N)

# 1) 대상 health 확인 (최대 5번, 0.5초 간격)
ok=0
for i in 1 2 3 4 5; do
  body=$(curl -fsS --max-time 1 "http://127.0.0.1:${port}/health" 2>/dev/null) || body=""
  if echo "$body" | grep -q '"status": *"ok"'; then ok=1; break; fi
  sleep 0.5
done
if [ "$ok" -ne 1 ]; then
  echo "[중단] ${color}(:${port}) /health 비정상 -> 전환하지 않음" >&2
  exit 1
fi
echo "[확인] ${color}(:${port}) /health = ${body}"

# 2) nginx 설정 변경 -> 문법 검사 -> reload (실패하면 이전 설정으로 복구)
backup=$(mktemp)
$SUDO cp "$ACTIVE_FILE" "$backup"
echo "server 127.0.0.1:${port};" | $SUDO tee "$ACTIVE_FILE" >/dev/null
if ! $SUDO nginx -t -q; then
  $SUDO cp "$backup" "$ACTIVE_FILE"
  echo "[중단] nginx 설정 오류 -> 원래대로 복구" >&2
  exit 1
fi
$SUDO nginx -s reload

# 3) 프록시를 통해 실제로 바뀌었는지 확인
want=$(echo "$body" | grep -o '"version": *"[^"]*"')
for i in $(seq 1 20); do
  now=$(curl -fsS --max-time 1 "http://127.0.0.1:${PROXY_PORT}/health" 2>/dev/null || true)
  if echo "$now" | grep -qF "$want"; then break; fi
  sleep 0.1
done
t1=$(date +%s%N)
echo "[완료] 프록시(:${PROXY_PORT}) /health = ${now}"
echo "[시간] ${color} 전환에 걸린 시간: $(( (t1 - t0) / 1000000 )) ms"
