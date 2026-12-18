#!/usr/bin/env bash
# 실패 응답 수 비교 실험.
#   ./experiment.sh bluegreen   블루 -> 그린 전환 중 측정 (프록시 :8080)
#   ./experiment.sh inplace     같은 포트(:8090)에서 v0.1.0을 멈추고 v0.2.0을 새로 띄우는 중 측정 (프록시 :8088)
# 측정은 전환 3초 전에 시작해 전환이 끝나고 5초 뒤까지 이어진다.
set -euo pipefail
cd "$(dirname "$0")"
source ./config.sh
mkdir -p results
mode="${1:?사용법: $0 bluegreen|inplace}"
SECS=15

case "$mode" in
  bluegreen)
    ./switch.sh blue >/dev/null          # 시작 상태를 블루로 맞춤
    ./measure.sh "http://127.0.0.1:${PROXY_PORT}/health" $SECS "results/bluegreen.log" > results/bluegreen.txt &
    mpid=$!
    sleep 3
    ./switch.sh green | tee results/bluegreen_switch.txt
    ;;
  inplace)
    docker rm -f seat-inplace >/dev/null 2>&1 || true
    docker run -d --name seat-inplace -p "${INPLACE_PORT}:8000" "${IMAGE}:${BLUE_VERSION}" >/dev/null
    sleep 2
    ./measure.sh "http://127.0.0.1:${INPLACE_PROXY_PORT}/health" $SECS "results/inplace.log" > results/inplace.txt &
    mpid=$!
    sleep 3
    t0=$(date +%s%N)
    docker stop seat-inplace >/dev/null && docker rm seat-inplace >/dev/null
    docker run -d --name seat-inplace -p "${INPLACE_PORT}:8000" "${IMAGE}:${GREEN_VERSION}" >/dev/null
    t1=$(date +%s%N)
    echo "[교체] docker stop/rm/run 에 걸린 시간: $(( (t1 - t0) / 1000000 )) ms" | tee results/inplace_switch.txt
    ;;
  *) echo "bluegreen 또는 inplace" >&2; exit 2 ;;
esac

wait "$mpid"
echo "== ${mode} 결과 =="
cat "results/${mode}.txt"
echo "실패한 줄:"
grep -v ' 200 ' "results/${mode}.log" || echo "(없음)"
