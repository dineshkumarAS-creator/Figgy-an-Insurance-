"""
Earnings forecast for GET /api/worker/earnings_forecast.

IST calendar day for "today" ride sums and claim filtering.
"""

from __future__ import annotations

from datetime import datetime, timezone
from typing import Any
from zoneinfo import ZoneInfo

from app.models import db_handler

IST = ZoneInfo("Asia/Kolkata")

# Pending / in-flight claim statuses (not yet paid or rejected)
_ACTIVE_CLAIM_STATUSES = frozenset(
    {
        "under_review",
        "verifying",
        "approved",
        "manual_review",
        "payment_failed",
        "escalated",
    }
)

# Day-of-week multipliers (Mon=0 … Sun=6) — Fri/Sat slightly higher demand
_DOW_MULT = [1.0, 1.0, 1.01, 1.02, 1.03, 1.06, 1.04]


def now_ist() -> datetime:
    return datetime.now(IST)


def ist_date_str(dt: datetime | None = None) -> str:
    n = dt or now_ist()
    if n.tzinfo is None:
        n = n.replace(tzinfo=timezone.utc).astimezone(IST)
    else:
        n = n.astimezone(IST)
    return n.strftime("%Y-%m-%d")


def _parse_created_ist_date(created_at: str | None) -> str | None:
    if not created_at or not isinstance(created_at, str):
        return None
    try:
        s = created_at.replace("Z", "+00:00")
        dt = datetime.fromisoformat(s)
        if dt.tzinfo is None:
            dt = dt.replace(tzinfo=timezone.utc)
        return ist_date_str(dt.astimezone(IST))
    except (ValueError, TypeError):
        return None


def rolling_30d_daily_average_inr(worker: dict) -> float:
    hist = worker.get("daily_earnings_history")
    if isinstance(hist, list) and len(hist) > 0:
        tail = [int(x) for x in hist[-30:] if x is not None]
        if tail:
            return sum(tail) / len(tail)
    return float(worker.get("avg_daily_earnings") or 600)


def expected_no_disruption_inr(worker: dict, ist_now: datetime) -> int:
    """
    Predicted full-day gross if conditions stay normal: 30d rolling avg
    adjusted for day-of-week and current-hour regime (peak vs off-peak).
    """
    base = rolling_30d_daily_average_inr(worker)
    wd = ist_now.weekday()
    dow = _DOW_MULT[wd] if 0 <= wd < len(_DOW_MULT) else 1.0
    h = ist_now.hour
    peak = 1.04 if h in (12, 13, 14, 19, 20, 21) else 1.0
    return max(0, int(round(base * dow * peak)))


def _progress_fraction_ist(ist_now: datetime) -> float:
    """Rough fraction of a typical shift elapsed (08:00–23:00 IST)."""
    h = ist_now.hour + ist_now.minute / 60.0
    if h < 8:
        return 0.05
    if h >= 23:
        return 1.0
    return max(0.0, min(1.0, (h - 8.0) / 15.0))


def synthetic_earned_and_rides(worker: dict, ist_now: datetime) -> tuple[int, int]:
    """When no ride ledger rows exist, project plausible intraday totals."""
    avg = rolling_30d_daily_average_inr(worker)
    frac = _progress_fraction_ist(ist_now)
    earned = int(max(0, round(avg * frac * 0.82)))
    rides = max(1, earned // 95) if earned > 0 else 0
    return earned, rides


def sum_today_rides(worker_id: str, ist_day: str) -> tuple[int, int]:
    return db_handler.sum_ride_payouts_ist_day(worker_id, ist_day)


def active_claim_payout_today_inr(worker_id: str, ist_day: str) -> int | None:
    """
    Sum eligible_payout for claims created today (IST) that are still
    pending or approved (not paid/rejected).
    """
    total = 0
    found = False
    for c in db_handler.get_claims_by_worker(worker_id):
        if c.get("status") not in _ACTIVE_CLAIM_STATUSES:
            continue
        if _parse_created_ist_date(c.get("created_at")) != ist_day:
            continue
        found = True
        amt = c.get("eligible_payout")
        if amt is None:
            amt = c.get("payout_amount")
        total += int(amt or 0)
    if not found:
        return None
    return total


def build_forecast_payload(worker_id: str, date_param: str) -> tuple[dict[str, Any], int]:
    if date_param.lower() != "today":
        return {"error": "date must be 'today'"}, 400

    worker = db_handler.get_worker(worker_id)
    if not worker:
        return {"error": "worker not found"}, 404

    ist_now = now_ist()
    day = ist_date_str(ist_now)

    earned_sum, rides_count = sum_today_rides(worker_id, day)
    if rides_count == 0 and earned_sum == 0:
        earned_sum, rides_count = synthetic_earned_and_rides(worker, ist_now)

    active_claim = active_claim_payout_today_inr(worker_id, day)
    expected = expected_no_disruption_inr(worker, ist_now)

    claim_part = int(active_claim) if active_claim is not None else 0
    net = earned_sum + claim_part

    return {
        "earned_today_inr": earned_sum,
        "rides_completed": rides_count,
        "active_claim_payout_inr": active_claim,
        "net_with_protection_inr": net,
        "expected_no_disruption_inr": expected,
        "currency": "INR",
        "poll_interval_sec": 300,
    }, 200
