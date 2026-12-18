#!/usr/bin/env bash
# 주어진 주소에 0.1초 간격으로 계속 요청을 보내고, 실패한 응답 수를 센다.
#   ./measure.sh <URL> <초> [로그파일]
# 실패 = 연결 실패, 1초 초과, 또는 200이 아닌 응답
set -uo pipefail
url="${1:?URL}"; secs="${2:?초}"; log="${3:-/dev/null}"
interval=0.1

total=0; fail=0
end=$(( $(date +%s) + secs ))
: > "$log"
while [ "$(date +%s)" -lt "$end" ]; do
  code=$(curl -s -o /tmp/measure_body.$$ -w '%{http_code}' --max-time 1 "$url" 2>/dev/null)
  [ -z "$code" ] && code=000
  total=$((total + 1))
  ver=$(grep -o '"version": *"[^"]*"' /tmp/measure_body.$$ 2>/dev/null | head -1)
  if [ "$code" != 200 ]; then fail=$((fail + 1)); fi
  ts=$(date +%T.%N); echo "${ts:0:12} $code $ver" >> "$log"
  sleep "$interval"
done
rm -f /tmp/measure_body.$$
echo "요청 ${total}개 중 실패 ${fail}개 ($url)"
