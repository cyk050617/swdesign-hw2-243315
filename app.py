import os

from flask import Flask, jsonify

app = Flask(__name__)

# 판 번호는 이미지 빌드 때 태그에서 넣어 준다 (Dockerfile의 APP_VERSION).
VERSION = os.environ.get("APP_VERSION", "dev")

SEATS = [
    {"id": "A1", "floor": 1, "available": True},
    {"id": "A2", "floor": 1, "available": False},
    {"id": "A3", "floor": 1, "available": True},
    {"id": "B1", "floor": 2, "available": True},
    {"id": "B2", "floor": 2, "available": False},
    {"id": "B3", "floor": 2, "available": True},
]


def flag_on(name):
    """기능 깃발: 환경 변수가 1/true/on/yes면 켜짐. 기본은 꺼짐."""
    return os.environ.get(name, "0").strip().lower() in ("1", "true", "on", "yes")


@app.get("/health")
def health():
    return jsonify(
        status="ok",
        version=VERSION,
        features={"floor": flag_on("FEATURE_FLOOR")},
    )


@app.get("/seats")
def seats():
    # 요청마다 환경 변수를 읽으므로, 이미지를 다시 빌드하지 않고
    # 컨테이너를 FEATURE_FLOOR 값만 바꿔 다시 띄우면 기능이 켜지고 꺼진다.
    show_floor = flag_on("FEATURE_FLOOR")
    free = []
    for s in SEATS:
        if not s["available"]:
            continue
        item = {"id": s["id"]}
        if show_floor:
            item["floor"] = s["floor"]
        free.append(item)
    return jsonify(seats=free, count=len(free))


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.environ.get("PORT", "8000")))
