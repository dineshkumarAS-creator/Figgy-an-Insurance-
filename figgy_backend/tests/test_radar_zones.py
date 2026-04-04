"""Tests for GET /api/radar/zones."""

import jwt
import pytest


def _token(worker_id: str) -> str:
    return jwt.encode(
        {"sub": worker_id},
        "test-secret-for-radar",
        algorithm="HS256",
    )


def test_radar_zones_requires_auth(client):
    r = client.get("/api/radar/zones?worker_id=GS-OVVSRL&lat=13.08&lng=80.27")
    assert r.status_code == 401


def test_radar_zones_success_shape(client):
    tok = _token("GS-OVVSRL")
    r = client.get(
        "/api/radar/zones?worker_id=GS-OVVSRL&lat=13.08&lng=80.27",
        headers={"Authorization": f"Bearer {tok}"},
    )
    assert r.status_code == 200
    data = r.get_json()
    assert data["worker_zone"] in ("A", "B", "C", "D")
    assert data["verdict"]["state"] in ("good", "moderate", "high_risk")
    assert "title" in data["verdict"]
    assert "poll_interval_sec" in data
    assert data["poll_interval_sec"] in (30, 60)
    assert isinstance(data["zones"], list)
    assert len(data["zones"]) == 4
    z0 = data["zones"][0]
    for k in (
        "id",
        "name",
        "distance_km",
        "eta_min",
        "status",
        "orders_active",
        "earnings_boost_inr",
        "tags",
        "compass_angle_deg",
        "compass_ring",
        "recommended",
        "deep_link_lat",
        "deep_link_lng",
    ):
        assert k in z0
    assert data["compass_arrow_to_zone"] in ("A", "B", "C", "D")


def test_worker_mismatch(client):
    tok = _token("GS-OTHER")
    r = client.get(
        "/api/radar/zones?worker_id=GS-OVVSRL&lat=13.08&lng=80.27",
        headers={"Authorization": f"Bearer {tok}"},
    )
    assert r.status_code == 403


def test_radar_alerts_requires_worker_id(client):
    r = client.get("/api/radar/alerts?worker_zone=A")
    assert r.status_code == 400
    data = r.get_json()
    assert data["error"] == "worker_id is required"


def test_radar_alerts_success_shape(client):
    r = client.get("/api/radar/alerts?worker_zone=A&worker_id=GS-OVVSRL")
    assert r.status_code == 200
    data = r.get_json()
    assert "alerts" in data
    assert isinstance(data["alerts"], list)
    assert "all_clear" in data
    assert data["all_clear"] in (True, False)
    assert data["poll_interval_sec"] == 60
    if data["all_clear"]:
        assert data["alerts"] == []
    else:
        for alert in data["alerts"]:
            assert alert["id"].startswith("alert_")
            assert alert["severity"] in ("high", "medium", "low", "watch")
            assert alert["type"] in ("RAIN", "AQI", "FLOOD", "CURFEW", "HEAT", "STRIKE", "TRAFFIC")
            assert isinstance(alert["zone_ids_affected"], list)
            assert alert["created_at"].endswith("Z")


def test_haversine_and_bearing_helpers():
    from app.utils.radar import bearing_deg, haversine_km

    d = haversine_km(13.0827, 80.2707, 13.0067, 80.2206)
    assert 8.0 < d < 12.0
    b = bearing_deg(13.0827, 80.2707, 13.0067, 80.2206)
    assert 0 <= b < 360
