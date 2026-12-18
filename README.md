# swdesign-hw2-243315: 좌석 예약 API의 릴리스 자동화와 블루그린 배포

SW설계 과제 2. 작은 좌석 예약 API(Flask)를 태그로 릴리스하고, nginx 프록시로 블루그린 전환·되돌리기를 하는 저장소입니다.

| 경로 | 내용 |
|---|---|
| `app.py` | `GET /health` (상태, 판 번호, 기능 깃발 상태), `GET /seats` (빈 좌석 목록) |
| `tests/` | pytest 테스트 |
| `Dockerfile` | gunicorn으로 8000번 포트 실행. 판 번호는 빌드 인자 `APP_VERSION` |
| `.github/workflows/release.yml` | `v*` 태그 push → 테스트 → 통과 시에만 이미지 빌드·ghcr.io push |
| `deploy/` | 블루그린 배포 스크립트와 nginx 설정 |

이미지: `ghcr.io/cyk050617/swdesign-hw2-243315:<판 번호>` (예: `0.1.0`, `0.2.0`)

## 1. 릴리스

```bash
git tag -a v0.1.0 -m "v0.1.0"
git push origin v0.1.0
```

- Actions의 `release` 워크플로가 시작됩니다. `test` 잡이 먼저 돌고, `build-and-push` 잡은 `needs: test`라서 테스트가 통과했을 때만 실행됩니다.
- 태그 `v0.1.0`은 이미지 태그 `0.1.0`이 됩니다.
- 결과는 저장소의 **Packages**에서 확인합니다.

판 번호별 차이:

| 판 | 내용 |
|---|---|
| v0.1.0 | 빈 좌석 목록 |
| v0.2.0 | 환경 변수 `FEATURE_FLOOR`로 켜고 끄는 기능 깃발 추가 (켜면 `/seats`에 `floor` 표시) |

## 2. 컨테이너 실행 (가상머신, Ubuntu + Docker + nginx)

```bash
git clone https://github.com/cyk050617/swdesign-hw2-243315.git
cd swdesign-hw2-243315/deploy
# 패키지가 비공개라면: echo <PAT> | docker login ghcr.io -u cyk050617 --password-stdin
docker pull ghcr.io/cyk050617/swdesign-hw2-243315:0.1.0
docker pull ghcr.io/cyk050617/swdesign-hw2-243315:0.2.0

sudo ./setup.sh     # nginx 설정 설치. 프록시 :8080 -> 블루
./run.sh            # 블루 v0.1.0 -> :8081, 그린 v0.2.0 -> :8082
curl localhost:8080/health
```

| 포트 | 역할 |
|---|---|
| 8080 | nginx 프록시 (블루그린). 손님이 부르는 주소 |
| 8081 | 블루 컨테이너 (v0.1.0) |
| 8082 | 그린 컨테이너 (v0.2.0) |
| 8088 → 8090 | 비교 실험용: 같은 포트 교체 방식 |

## 3. 전환

```bash
./switch.sh green
```

`switch.sh`의 동작:
1. 대상(그린)의 `/health`를 확인합니다. 0.5초 간격으로 최대 5번 시도하고, 정상이 아니면 **전환하지 않고 멈춥니다**.
2. `/etc/nginx/seat-active.conf`의 `server 127.0.0.1:<포트>;` 한 줄을 바꾸고 `nginx -t`로 검사한 뒤 `nginx -s reload`합니다. 검사에 실패하면 원래 설정으로 복구합니다.
3. 프록시 `/health`의 판 번호가 바뀌었는지 확인하고, 걸린 시간을 출력합니다.

실패 응답 수 측정 (0.1초 간격 요청, 15초):

```bash
./experiment.sh bluegreen   # 블루 -> 그린 전환 중 :8080 측정
./experiment.sh inplace     # :8090 컨테이너를 stop 후 새 판으로 run 하는 동안 :8088 측정
```

결과는 `deploy/results/`에 저장됩니다.

## 4. 되돌리기

```bash
./switch.sh blue            # 블루(v0.1.0)로 되돌리기. 걸린 시간 출력
```

## 기능 깃발

이미지를 다시 빌드하지 않고 컨테이너 실행 설정만 바꿉니다.

```bash
FEATURE_FLOOR=1 ./run.sh green   # 켜기
curl localhost:8082/seats        # {"seats":[{"floor":1,"id":"A1"},...]}
FEATURE_FLOOR=0 ./run.sh green   # 끄기
curl localhost:8082/seats        # {"seats":[{"id":"A1"},...]}
```

## 로컬 테스트

```bash
pip install -r requirements-dev.txt
pytest -v
```
