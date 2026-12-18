# 공통 설정. 다른 스크립트가 source 한다.
IMAGE="${IMAGE:-ghcr.io/cyk050617/swdesign-hw2-243315}"
BLUE_VERSION="${BLUE_VERSION:-0.1.0}"
GREEN_VERSION="${GREEN_VERSION:-0.2.0}"
BLUE_PORT=8081
GREEN_PORT=8082
INPLACE_PORT=8090          # 같은 포트 교체 방식 비교용
PROXY_PORT=8080            # 블루그린 프록시 (손님이 부르는 주소)
INPLACE_PROXY_PORT=8088    # 같은 포트 교체 방식 프록시
ACTIVE_FILE=/etc/nginx/seat-active.conf   # 지금 살아 있는 쪽을 가리키는 한 줄짜리 파일

if [ "$(id -u)" -ne 0 ]; then SUDO=sudo; else SUDO=; fi
