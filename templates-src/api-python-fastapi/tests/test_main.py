from fastapi.testclient import TestClient

from main import app

client = TestClient(app)


def test_health():
    r = client.get("/health")
    assert r.status_code == 200
    assert r.json() == {"status": "ok"}


def test_hello():
    r = client.get("/api/hello", params={"name": "KHOEM"})
    assert r.json() == {"message": "Hello, KHOEM!"}
