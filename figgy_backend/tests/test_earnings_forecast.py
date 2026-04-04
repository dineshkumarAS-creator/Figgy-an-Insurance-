"""Tests for GET /api/worker/earnings_forecast."""

import pytest

from app.models import db_handler, memory_ride_payouts
from app.utils.earnings_forecast import ist_date_str


def test_earnings_forecast_requires_worker_id(client):
    r = client.get("/api/worker/earnings_forecast?date=today")
    assert r.status_code == 400


def test_earnings_forecast_bad_date(client):
    r = client.get("/api/worker/earnings_forecast?worker_id=GS-OVVSRL&date=yesterday")
    assert r.status_code == 400


def test_earnings_forecast_unknown_worker(client):
    r = client.get("/api/worker/earnings_forecast?worker_id=GS-NONE&date=today")
    assert r.status_code == 404


def test_earnings_forecast_shape_and_ledger(client):
    wid = "GS-OVVSRL"
    day = ist_date_str()
    memory_ride_payouts[:] = [r for r in memory_ride_payouts if r.get("worker_id") != wid]
    db_handler.insert_ride_payout(wid, 100, day)
    db_handler.insert_ride_payout(wid, 100, day)
    db_handler.insert_ride_payout(wid, 100, day)

    r = client.get(f"/api/worker/earnings_forecast?worker_id={wid}&date=today")
    assert r.status_code == 200
    data = r.get_json()
    assert data["earned_today_inr"] == 300
    assert data["rides_completed"] == 3
    assert data["currency"] == "INR"
    assert data["poll_interval_sec"] == 300
    assert data["expected_no_disruption_inr"] > 0
    assert data["net_with_protection_inr"] >= data["earned_today_inr"]
    # active_claim_payout_inr may be null or int
    assert "active_claim_payout_inr" in data
