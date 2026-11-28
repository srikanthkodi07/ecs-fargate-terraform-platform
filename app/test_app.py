"""Smoke tests for the sample app (run in CI before the image is built)."""
import importlib.util
from pathlib import Path

_spec = importlib.util.spec_from_file_location("ecs_sample_app", Path(__file__).parent / "app.py")
_mod = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(_mod)
app = _mod.app


def test_health():
    client = app.test_client()
    resp = client.get("/health")
    assert resp.status_code == 200
    assert resp.get_json()["status"] == "healthy"


def test_index():
    client = app.test_client()
    resp = client.get("/")
    assert resp.status_code == 200
    assert resp.get_json()["service"] == "ecs-fargate-sample-app"
