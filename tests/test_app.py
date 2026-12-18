from app import app


def client():
    return app.test_client()


def test_health():
    res = client().get("/health")
    assert res.status_code == 200
    body = res.get_json()
    assert body["status"] == "ok"
    assert "version" in body


def test_seats_only_available():
    res = client().get("/seats")
    assert res.status_code == 200
    body = res.get_json()
    ids = [s["id"] for s in body["seats"]]
    assert ids == ["A1", "A3", "B1", "B3"]
    assert body["count"] == 4
