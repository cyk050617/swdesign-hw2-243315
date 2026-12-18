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
    assert body["count"] == 5  # 일부러 틀린 기대값: 릴리스가 막히는지 확인용


def test_floor_flag_off_by_default(monkeypatch):
    monkeypatch.delenv("FEATURE_FLOOR", raising=False)
    body = client().get("/seats").get_json()
    assert all("floor" not in s for s in body["seats"])
    assert client().get("/health").get_json()["features"]["floor"] is False


def test_floor_flag_on(monkeypatch):
    monkeypatch.setenv("FEATURE_FLOOR", "1")
    body = client().get("/seats").get_json()
    assert [s["floor"] for s in body["seats"]] == [1, 1, 2, 2]
    assert client().get("/health").get_json()["features"]["floor"] is True
