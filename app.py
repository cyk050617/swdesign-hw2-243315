import os

from flask import Flask, jsonify

app = Flask(__name__)

# 판 번호는 이미지 빌드 때 태그에서 넣어 준다 (Dockerfile의 APP_VERSION).
VERSION = os.environ.get("APP_VERSION", "dev")

SEATS = [
    {"id": "A1", "available": True},
    {"id": "A2", "available": False},
    {"id": "A3", "available": True},
    {"id": "B1", "available": True},
    {"id": "B2", "available": False},
    {"id": "B3", "available": True},
]


@app.get("/health")
def health():
    return jsonify(status="ok", version=VERSION)


@app.get("/seats")
def seats():
    free = [{"id": s["id"]} for s in SEATS if s["available"]]
    return jsonify(seats=free, count=len(free))


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.environ.get("PORT", "8000")))
